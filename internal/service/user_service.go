package service

import (
	"context"
	"errors"

	"transport-auth/internal/auth"
	"transport-auth/internal/model"
	"transport-auth/internal/repository"
)

type UserService struct {
	repo *repository.Repository
}

func NewUserService(repo *repository.Repository) *UserService {
	return &UserService{repo: repo}
}

func (s *UserService) EnsureAdmin(ctx context.Context, login, name, password string) error {
	if _, err := s.repo.FindUserByLogin(ctx, login); err == nil {
		return nil
	} else if !errors.Is(err, repository.ErrNotFound) {
		return err
	}

	hash, err := auth.HashPassword(password)
	if err != nil {
		return err
	}

	_, err = s.repo.CreateUser(ctx, repository.CreateUserParams{
		Login:        login,
		Name:         name,
		PasswordHash: hash,
		IsAdmin:      true,
	})
	return err
}

func (s *UserService) Create(ctx context.Context, login, name, password string, isAdmin bool) (model.User, error) {
	hash, err := auth.HashPassword(password)
	if err != nil {
		return model.User{}, err
	}
	return s.repo.CreateUser(ctx, repository.CreateUserParams{
		Login:        login,
		Name:         name,
		PasswordHash: hash,
		IsAdmin:      isAdmin,
	})
}

func (s *UserService) Update(ctx context.Context, id int64, login, name, password string, isAdmin bool) (model.User, error) {
	current, err := s.repo.GetUserByID(ctx, id)
	if err != nil {
		return model.User{}, err
	}

	hash := current.PasswordHash
	if password != "" {
		hash, err = auth.HashPassword(password)
		if err != nil {
			return model.User{}, err
		}
	}

	return s.repo.UpdateUser(ctx, id, repository.UpdateUserParams{
		Login:        login,
		Name:         name,
		PasswordHash: hash,
		IsAdmin:      isAdmin,
	})
}
