package service

import (
	"context"

	"transport-auth/internal/auth"
	"transport-auth/internal/model"
	"transport-auth/internal/repository"
)

type TerminalService struct {
	repo *repository.Repository
}

func NewTerminalService(repo *repository.Repository) *TerminalService {
	return &TerminalService{repo: repo}
}

func (s *TerminalService) Create(ctx context.Context, params repository.CreateTerminalParams, password string) (model.Terminal, error) {
	hash, err := auth.HashPassword(password)
	if err != nil {
		return model.Terminal{}, err
	}
	params.PasswordHash = hash
	return s.repo.CreateTerminal(ctx, params)
}

func (s *TerminalService) Update(ctx context.Context, id int64, params repository.UpdateTerminalParams, password string) (model.Terminal, error) {
	current, err := s.repo.GetTerminalByID(ctx, id)
	if err != nil {
		return model.Terminal{}, err
	}

	hash := current.PasswordHash
	if password != "" {
		hash, err = auth.HashPassword(password)
		if err != nil {
			return model.Terminal{}, err
		}
	}
	params.PasswordHash = hash
	return s.repo.UpdateTerminal(ctx, id, params)
}

func (s *TerminalService) AuthorizePayment(ctx context.Context, terminalID int64, terminalSerial, cardNumber string, amount int64) (model.AuthorizationResult, error) {
	if amount <= 0 {
		return model.AuthorizationResult{
			Approved:     false,
			Status:       "declined",
			ReasonCode:   "invalid_amount",
			BalanceAfter: 0,
		}, ErrInvalidAmount
	}
	return s.repo.AuthorizePayment(ctx, terminalID, terminalSerial, cardNumber, amount)
}
