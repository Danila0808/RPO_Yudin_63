package apihttp

import (
	"github.com/gin-gonic/gin"
	swaggerFiles "github.com/swaggo/files"
	ginSwagger "github.com/swaggo/gin-swagger"

	_ "transport-auth/docs"
	"transport-auth/internal/auth"
	"transport-auth/internal/http/handler"
	"transport-auth/internal/http/middleware"
)

func NewRouter(tokens *auth.TokenManager, h *handler.Handler) *gin.Engine {
	router := gin.New()
	router.Use(gin.Logger(), gin.Recovery())

	api := router.Group("/api/v1")
	{
		api.GET("/health", h.Health)
		api.POST("/auth/login", h.LoginUser)
		api.POST("/terminal/auth/login", h.LoginTerminal)
		api.GET("/swagger/*any", ginSwagger.WrapHandler(swaggerFiles.Handler, ginSwagger.URL("/api/v1/swagger/doc.json")))
	}

	protected := api.Group("")
	protected.Use(middleware.Authenticate(tokens))
	{
		protected.GET("/users", middleware.RequireRoles("admin", "user"), h.ListUsers)
		protected.GET("/users/:id", middleware.RequireRoles("admin", "user"), h.GetUser)
		protected.POST("/users", middleware.RequireRoles("admin", "user"), h.CreateUser)
		protected.PUT("/users/:id", middleware.RequireRoles("admin", "user"), h.UpdateUser)
		protected.DELETE("/users/:id", middleware.RequireRoles("admin", "user"), h.DeleteUser)

		protected.GET("/terminals", middleware.RequireRoles("admin", "user"), h.ListTerminals)
		protected.GET("/terminals/:id", middleware.RequireRoles("admin", "user"), h.GetTerminal)
		protected.POST("/terminals", middleware.RequireRoles("admin", "user"), h.CreateTerminal)
		protected.PUT("/terminals/:id", middleware.RequireRoles("admin", "user"), h.UpdateTerminal)
		protected.DELETE("/terminals/:id", middleware.RequireRoles("admin", "user"), h.DeleteTerminal)

		protected.GET("/keys", h.ListKeys)
		protected.GET("/keys/:id", h.GetKey)
		protected.POST("/keys", h.CreateKey)
		protected.PUT("/keys/:id", h.UpdateKey)
		protected.DELETE("/keys/:id", h.DeleteKey)

		protected.GET("/cards", middleware.RequireRoles("admin", "user"), h.ListCards)
		protected.GET("/cards/:id", middleware.RequireRoles("admin", "user"), h.GetCard)
		protected.POST("/cards", middleware.RequireRoles("admin", "user"), h.CreateCard)
		protected.PUT("/cards/:id", middleware.RequireRoles("admin", "user"), h.UpdateCard)
		protected.DELETE("/cards/:id", middleware.RequireRoles("admin", "user"), h.DeleteCard)

		protected.GET("/transactions", middleware.RequireRoles("admin", "user"), h.ListTransactions)
		protected.GET("/transactions/:id", middleware.RequireRoles("admin", "user"), h.GetTransaction)
		protected.POST("/transactions", middleware.RequireRoles("admin", "user"), h.CreateTransaction)
		protected.PUT("/transactions/:id", middleware.RequireRoles("admin", "user"), h.UpdateTransaction)
		protected.DELETE("/transactions/:id", middleware.RequireRoles("admin", "user"), h.DeleteTransaction)

		protected.GET("/terminal/keys", middleware.RequireRoles("terminal"), h.TerminalKeys)
		protected.POST("/terminal/transactions/authorize", middleware.RequireRoles("terminal"), h.AuthorizeTerminalTransaction)
	}

	return router
}
