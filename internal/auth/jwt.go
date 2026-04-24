package auth

import (
	"errors"
	"time"

	"github.com/golang-jwt/jwt/v5"

	"transport-auth/internal/model"
)

type TokenManager struct {
	secret []byte
}

type JWTClaims struct {
	Role       string `json:"role"`
	EntityType string `json:"entity_type"`
	EntityID   int64  `json:"entity_id"`
	jwt.RegisteredClaims
}

func NewTokenManager(secret string) *TokenManager {
	return &TokenManager{secret: []byte(secret)}
}

func (m *TokenManager) Generate(claims model.Claims, ttl time.Duration) (string, error) {
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, JWTClaims{
		Role:       claims.Role,
		EntityType: claims.EntityType,
		EntityID:   claims.EntityID,
		RegisteredClaims: jwt.RegisteredClaims{
			Subject:   claims.Subject,
			ExpiresAt: jwt.NewNumericDate(time.Now().Add(ttl)),
			IssuedAt:  jwt.NewNumericDate(time.Now()),
		},
	})

	return token.SignedString(m.secret)
}

func (m *TokenManager) Parse(tokenString string) (model.Claims, error) {
	token, err := jwt.ParseWithClaims(tokenString, &JWTClaims{}, func(token *jwt.Token) (any, error) {
		if token.Method != jwt.SigningMethodHS256 {
			return nil, errors.New("unexpected signing method")
		}
		return m.secret, nil
	})
	if err != nil {
		return model.Claims{}, err
	}

	claims, ok := token.Claims.(*JWTClaims)
	if !ok || !token.Valid {
		return model.Claims{}, errors.New("invalid token")
	}

	return model.Claims{
		Subject:    claims.Subject,
		Role:       claims.Role,
		EntityType: claims.EntityType,
		EntityID:   claims.EntityID,
	}, nil
}
