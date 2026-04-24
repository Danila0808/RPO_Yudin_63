package model

import "time"

type User struct {
	ID           int64     `json:"id"`
	Login        string    `json:"login"`
	Name         string    `json:"name"`
	PasswordHash string    `json:"-"`
	IsAdmin      bool      `json:"is_admin"`
	CreatedAt    time.Time `json:"created_at"`
	UpdatedAt    time.Time `json:"updated_at"`
}

type Terminal struct {
	ID           int64     `json:"id"`
	SerialNumber string    `json:"serial_number"`
	Name         string    `json:"name"`
	Location     string    `json:"location"`
	Description  string    `json:"description"`
	Login        string    `json:"login"`
	PasswordHash string    `json:"-"`
	IsActive     bool      `json:"is_active"`
	CreatedAt    time.Time `json:"created_at"`
	UpdatedAt    time.Time `json:"updated_at"`
}

type Key struct {
	ID          int64     `json:"id"`
	Name        string    `json:"name"`
	KeyValue    string    `json:"key_value"`
	Version     string    `json:"version"`
	Description string    `json:"description"`
	CreatedAt   time.Time `json:"created_at"`
	UpdatedAt   time.Time `json:"updated_at"`
}

type Card struct {
	ID         int64      `json:"id"`
	CardNumber string     `json:"card_number"`
	Balance    int64      `json:"balance"`
	IsBlocked  bool       `json:"is_blocked"`
	OwnerName  string     `json:"owner_name"`
	KeyID      int64      `json:"key_id"`
	ExpiresAt  *time.Time `json:"expires_at,omitempty"`
	CreatedAt  time.Time  `json:"created_at"`
	UpdatedAt  time.Time  `json:"updated_at"`
}

type Transaction struct {
	ID           int64      `json:"id"`
	CardID       *int64     `json:"card_id,omitempty"`
	TerminalID   *int64     `json:"terminal_id,omitempty"`
	Amount       int64      `json:"amount"`
	Status       string     `json:"status"`
	ReasonCode   string     `json:"reason_code"`
	AuthorizedAt *time.Time `json:"authorized_at,omitempty"`
	CreatedAt    time.Time  `json:"created_at"`
}

type Claims struct {
	Subject    string `json:"sub"`
	Role       string `json:"role"`
	EntityType string `json:"entity_type"`
	EntityID   int64  `json:"entity_id"`
}

type AuthorizationResult struct {
	Approved     bool   `json:"approved"`
	Status       string `json:"status"`
	ReasonCode   string `json:"reason_code"`
	BalanceAfter int64  `json:"balance_after"`
}
