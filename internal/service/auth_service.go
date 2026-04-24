package service

import (
	"context"
	"time"

	"transport-auth/internal/auth"
	"transport-auth/internal/model"
	"transport-auth/internal/repository"
)

type AuthService struct {
	repo   *repository.Repository
	tokens *auth.TokenManager
}

func NewAuthService(repo *repository.Repository, tokens *auth.TokenManager) *AuthService {
	return &AuthService{repo: repo, tokens: tokens}
}

func (s *AuthService) LoginUser(ctx context.Context, login, password string) (string, model.User, error) {
	user, err := s.repo.FindUserByLogin(ctx, login)
	if err != nil {
		return "", model.User{}, ErrInvalidCredentials
	}
	if err := auth.ComparePassword(user.PasswordHash, password); err != nil {
		return "", model.User{}, ErrInvalidCredentials
	}

	token, err := s.tokens.Generate(model.Claims{
		Subject:    user.Login,
		Role:       userRole(user),
		EntityType: "user",
		EntityID:   user.ID,
	}, 24*time.Hour)
	if err != nil {
		return "", model.User{}, err
	}

	return token, user, nil
}

func (s *AuthService) LoginTerminal(ctx context.Context, login, password string) (string, model.Terminal, error) {
	terminal, err := s.repo.FindTerminalByLogin(ctx, login)
	if err != nil {
		return "", model.Terminal{}, ErrInvalidCredentials
	}
	if err := auth.ComparePassword(terminal.PasswordHash, password); err != nil {
		return "", model.Terminal{}, ErrInvalidCredentials
	}
	if !terminal.IsActive {
		return "", model.Terminal{}, ErrInvalidCredentials
	}

	token, err := s.tokens.Generate(model.Claims{
		Subject:    terminal.Login,
		Role:       "terminal",
		EntityType: "terminal",
		EntityID:   terminal.ID,
	}, 24*time.Hour)
	if err != nil {
		return "", model.Terminal{}, err
	}

	return token, terminal, nil
}

func userRole(user model.User) string {
	if user.IsAdmin {
		return "admin"
	}
	return "user"
}
