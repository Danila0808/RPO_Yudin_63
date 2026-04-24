package main

import (
	"context"
	"log"
	"net/http"
	"time"

	apihttp "transport-auth/internal/http"

	"transport-auth/internal/auth"
	"transport-auth/internal/config"
	"transport-auth/internal/db"
	"transport-auth/internal/http/handler"
	"transport-auth/internal/repository"
	"transport-auth/internal/service"
)

func main() {
	cfg := config.Load()

	sqliteDB, err := db.Open(cfg.DBPath)
	if err != nil {
		log.Fatalf("open database: %v", err)
	}
	defer sqliteDB.Close()

	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	if err := db.RunMigrations(ctx, sqliteDB, cfg.MigrationsDir); err != nil {
		log.Fatalf("run migrations: %v", err)
	}

	repo := repository.New(sqliteDB)
	tokens := auth.NewTokenManager(cfg.JWTSecret)
	authService := service.NewAuthService(repo, tokens)
	userService := service.NewUserService(repo)
	terminalService := service.NewTerminalService(repo)

	if err := userService.EnsureAdmin(ctx, cfg.InitialAdminLogin, cfg.InitialAdminName, cfg.InitialAdminPass); err != nil {
		log.Fatalf("ensure bootstrap admin: %v", err)
	}

	router := apihttp.NewRouter(tokens, handler.New(repo, authService, userService, terminalService))

	server := &http.Server{
		Addr:              cfg.Address(),
		Handler:           router,
		ReadHeaderTimeout: 10 * time.Second,
	}

	log.Printf("transport auth API listening on %s", cfg.Address())
	if err := server.ListenAndServe(); err != nil && err != http.ErrServerClosed {
		log.Fatalf("listen and serve: %v", err)
	}
}
