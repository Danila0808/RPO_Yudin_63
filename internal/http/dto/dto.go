package dto

import (
	"time"

	"transport-auth/internal/model"
)

type ErrorResponse struct {
	Error ErrorBody `json:"error"`
}

type ErrorBody struct {
	Code    string `json:"code"`
	Message string `json:"message"`
}

type LoginRequest struct {
	Login    string `json:"login" binding:"required"`
	Password string `json:"password" binding:"required"`
}

type LoginResponse struct {
	AccessToken string `json:"access_token"`
	TokenType   string `json:"token_type"`
	Role        string `json:"role"`
	EntityType  string `json:"entity_type"`
	EntityID    int64  `json:"entity_id"`
}

type CreateUserRequest struct {
	Login    string `json:"login" binding:"required"`
	Name     string `json:"name" binding:"required"`
	Password string `json:"password" binding:"required"`
	IsAdmin  bool   `json:"is_admin"`
}

type UpdateUserRequest struct {
	Login    string `json:"login" binding:"required"`
	Name     string `json:"name" binding:"required"`
	Password string `json:"password"`
	IsAdmin  bool   `json:"is_admin"`
}

type CreateTerminalRequest struct {
	SerialNumber string `json:"serial_number" binding:"required"`
	Name         string `json:"name" binding:"required"`
	Location     string `json:"location" binding:"required"`
	Description  string `json:"description"`
	Login        string `json:"login" binding:"required"`
	Password     string `json:"password" binding:"required"`
	IsActive     *bool  `json:"is_active"`
}

type UpdateTerminalRequest struct {
	SerialNumber string `json:"serial_number" binding:"required"`
	Name         string `json:"name" binding:"required"`
	Location     string `json:"location" binding:"required"`
	Description  string `json:"description"`
	Login        string `json:"login" binding:"required"`
	Password     string `json:"password"`
	IsActive     *bool  `json:"is_active"`
}

type CreateKeyRequest struct {
	Name        string `json:"name" binding:"required"`
	KeyValue    string `json:"key_value" binding:"required"`
	Version     string `json:"version" binding:"required"`
	Description string `json:"description"`
}

type UpdateKeyRequest = CreateKeyRequest

type CreateCardRequest struct {
	CardNumber string     `json:"card_number" binding:"required"`
	Balance    int64      `json:"balance"`
	IsBlocked  bool       `json:"is_blocked"`
	OwnerName  string     `json:"owner_name" binding:"required"`
	KeyID      int64      `json:"key_id" binding:"required"`
	ExpiresAt  *time.Time `json:"expires_at"`
}

type UpdateCardRequest = CreateCardRequest

type CreateTransactionRequest struct {
	CardID       *int64     `json:"card_id"`
	TerminalID   *int64     `json:"terminal_id"`
	Amount       int64      `json:"amount" binding:"required"`
	Status       string     `json:"status" binding:"required"`
	ReasonCode   string     `json:"reason_code"`
	AuthorizedAt *time.Time `json:"authorized_at"`
}

type UpdateTransactionRequest = CreateTransactionRequest

type AuthorizationRequest struct {
	CardNumber     string `json:"card_number" binding:"required"`
	Amount         int64  `json:"amount" binding:"required"`
	TerminalSerial string `json:"terminal_serial" binding:"required"`
}

type AuthorizationResponse struct {
	Approved     bool   `json:"approved"`
	Status       string `json:"status"`
	ReasonCode   string `json:"reason_code"`
	BalanceAfter int64  `json:"balance_after"`
}

type HealthResponse struct {
	Status string `json:"status"`
}

type UserResponse = model.User
type TerminalResponse = model.Terminal
type KeyResponse = model.Key
type CardResponse = model.Card
type TransactionResponse = model.Transaction
