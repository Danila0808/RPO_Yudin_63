package middleware

import (
	"net/http"
	"strings"

	"github.com/gin-gonic/gin"

	"transport-auth/internal/auth"
	"transport-auth/internal/http/dto"
	"transport-auth/internal/model"
)

const identityContextKey = "identity"

func Authenticate(tokens *auth.TokenManager) gin.HandlerFunc {
	return func(c *gin.Context) {
		header := c.GetHeader("Authorization")
		if !strings.HasPrefix(strings.ToLower(header), "bearer ") {
			c.AbortWithStatusJSON(http.StatusUnauthorized, dto.ErrorResponse{
				Error: dto.ErrorBody{Code: "unauthorized", Message: "missing bearer token"},
			})
			return
		}

		token := strings.TrimSpace(header[len("Bearer "):])
		claims, err := tokens.Parse(token)
		if err != nil {
			c.AbortWithStatusJSON(http.StatusUnauthorized, dto.ErrorResponse{
				Error: dto.ErrorBody{Code: "unauthorized", Message: "invalid token"},
			})
			return
		}

		c.Set(identityContextKey, claims)
		c.Next()
	}
}

func RequireRoles(roles ...string) gin.HandlerFunc {
	return func(c *gin.Context) {
		claims, ok := IdentityFromContext(c)
		if !ok {
			c.AbortWithStatusJSON(http.StatusUnauthorized, dto.ErrorResponse{
				Error: dto.ErrorBody{Code: "unauthorized", Message: "identity missing"},
			})
			return
		}

		for _, role := range roles {
			if claims.Role == role {
				c.Next()
				return
			}
		}

		c.AbortWithStatusJSON(http.StatusForbidden, dto.ErrorResponse{
			Error: dto.ErrorBody{Code: "forbidden", Message: "insufficient permissions"},
		})
	}
}

func IdentityFromContext(c *gin.Context) (model.Claims, bool) {
	raw, ok := c.Get(identityContextKey)
	if !ok {
		return model.Claims{}, false
	}
	claims, ok := raw.(model.Claims)
	return claims, ok
}
