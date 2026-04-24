package repository

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"strings"
	"time"

	"transport-auth/internal/model"
)

type Repository struct {
	db *sql.DB
}

type UserFilter struct {
	Login  string
	Limit  int
	Offset int
}

type TerminalFilter struct {
	SerialNumber string
	Name         string
	Limit        int
	Offset       int
}

type KeyFilter struct {
	Name    string
	Version string
	Limit   int
	Offset  int
}

type CardFilter struct {
	CardNumber string
	OwnerName  string
	IsBlocked  *bool
	Limit      int
	Offset     int
}

type TransactionFilter struct {
	Status     string
	CardID     *int64
	TerminalID *int64
	Limit      int
	Offset     int
}

type CreateUserParams struct {
	Login        string
	Name         string
	PasswordHash string
	IsAdmin      bool
}

type UpdateUserParams struct {
	Login        string
	Name         string
	PasswordHash string
	IsAdmin      bool
}

type CreateTerminalParams struct {
	SerialNumber string
	Name         string
	Location     string
	Description  string
	Login        string
	PasswordHash string
	IsActive     bool
}

type UpdateTerminalParams = CreateTerminalParams

type CreateKeyParams struct {
	Name        string
	KeyValue    string
	Version     string
	Description string
}

type UpdateKeyParams = CreateKeyParams

type CreateCardParams struct {
	CardNumber string
	Balance    int64
	IsBlocked  bool
	OwnerName  string
	KeyID      int64
	ExpiresAt  *time.Time
}

type UpdateCardParams = CreateCardParams

type CreateTransactionParams struct {
	CardID       *int64
	TerminalID   *int64
	Amount       int64
	Status       string
	ReasonCode   string
	AuthorizedAt *time.Time
}

type UpdateTransactionParams = CreateTransactionParams

var ErrNotFound = errors.New("not found")

func New(db *sql.DB) *Repository {
	return &Repository{db: db}
}

func (r *Repository) FindUserByLogin(ctx context.Context, login string) (model.User, error) {
	row := r.db.QueryRowContext(ctx, `
		SELECT id, login, name, password_hash, is_admin, created_at, updated_at
		FROM users
		WHERE login = ?`, login)
	return scanUser(row)
}

func (r *Repository) GetUserByID(ctx context.Context, id int64) (model.User, error) {
	row := r.db.QueryRowContext(ctx, `
		SELECT id, login, name, password_hash, is_admin, created_at, updated_at
		FROM users
		WHERE id = ?`, id)
	return scanUser(row)
}

func (r *Repository) ListUsers(ctx context.Context, filter UserFilter) ([]model.User, error) {
	query := `
		SELECT id, login, name, password_hash, is_admin, created_at, updated_at
		FROM users
		WHERE 1=1`
	var args []any
	if filter.Login != "" {
		query += " AND login LIKE ?"
		args = append(args, "%"+filter.Login+"%")
	}
	query += " ORDER BY id LIMIT ? OFFSET ?"
	args = append(args, normalizedLimit(filter.Limit), normalizedOffset(filter.Offset))

	rows, err := r.db.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, fmt.Errorf("list users: %w", err)
	}
	defer rows.Close()

	var users []model.User
	for rows.Next() {
		user, err := scanUserFromRows(rows)
		if err != nil {
			return nil, err
		}
		users = append(users, user)
	}

	return users, rows.Err()
}

func (r *Repository) CreateUser(ctx context.Context, params CreateUserParams) (model.User, error) {
	result, err := r.db.ExecContext(ctx, `
		INSERT INTO users (login, name, password_hash, is_admin)
		VALUES (?, ?, ?, ?)`,
		params.Login, params.Name, params.PasswordHash, boolToInt(params.IsAdmin))
	if err != nil {
		return model.User{}, fmt.Errorf("create user: %w", err)
	}
	id, err := result.LastInsertId()
	if err != nil {
		return model.User{}, fmt.Errorf("create user last insert id: %w", err)
	}
	return r.GetUserByID(ctx, id)
}

func (r *Repository) UpdateUser(ctx context.Context, id int64, params UpdateUserParams) (model.User, error) {
	result, err := r.db.ExecContext(ctx, `
		UPDATE users
		SET login = ?, name = ?, password_hash = ?, is_admin = ?, updated_at = CURRENT_TIMESTAMP
		WHERE id = ?`,
		params.Login, params.Name, params.PasswordHash, boolToInt(params.IsAdmin), id)
	if err != nil {
		return model.User{}, fmt.Errorf("update user: %w", err)
	}
	if err := ensureRowsAffected(result); err != nil {
		return model.User{}, err
	}
	return r.GetUserByID(ctx, id)
}

func (r *Repository) DeleteUser(ctx context.Context, id int64) error {
	result, err := r.db.ExecContext(ctx, `DELETE FROM users WHERE id = ?`, id)
	if err != nil {
		return fmt.Errorf("delete user: %w", err)
	}
	return ensureRowsAffected(result)
}

func (r *Repository) FindTerminalByLogin(ctx context.Context, login string) (model.Terminal, error) {
	row := r.db.QueryRowContext(ctx, `
		SELECT id, serial_number, name, location, description, login, password_hash, is_active, created_at, updated_at
		FROM terminals
		WHERE login = ?`, login)
	return scanTerminal(row)
}

func (r *Repository) GetTerminalByID(ctx context.Context, id int64) (model.Terminal, error) {
	row := r.db.QueryRowContext(ctx, `
		SELECT id, serial_number, name, location, description, login, password_hash, is_active, created_at, updated_at
		FROM terminals
		WHERE id = ?`, id)
	return scanTerminal(row)
}

func (r *Repository) GetTerminalBySerial(ctx context.Context, serial string) (model.Terminal, error) {
	row := r.db.QueryRowContext(ctx, `
		SELECT id, serial_number, name, location, description, login, password_hash, is_active, created_at, updated_at
		FROM terminals
		WHERE serial_number = ?`, serial)
	return scanTerminal(row)
}

func (r *Repository) ListTerminals(ctx context.Context, filter TerminalFilter) ([]model.Terminal, error) {
	query := `
		SELECT id, serial_number, name, location, description, login, password_hash, is_active, created_at, updated_at
		FROM terminals
		WHERE 1=1`
	var args []any
	if filter.SerialNumber != "" {
		query += " AND serial_number LIKE ?"
		args = append(args, "%"+filter.SerialNumber+"%")
	}
	if filter.Name != "" {
		query += " AND name LIKE ?"
		args = append(args, "%"+filter.Name+"%")
	}
	query += " ORDER BY id LIMIT ? OFFSET ?"
	args = append(args, normalizedLimit(filter.Limit), normalizedOffset(filter.Offset))

	rows, err := r.db.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, fmt.Errorf("list terminals: %w", err)
	}
	defer rows.Close()

	var terminals []model.Terminal
	for rows.Next() {
		terminal, err := scanTerminalFromRows(rows)
		if err != nil {
			return nil, err
		}
		terminals = append(terminals, terminal)
	}

	return terminals, rows.Err()
}

func (r *Repository) CreateTerminal(ctx context.Context, params CreateTerminalParams) (model.Terminal, error) {
	result, err := r.db.ExecContext(ctx, `
		INSERT INTO terminals (serial_number, name, location, description, login, password_hash, is_active)
		VALUES (?, ?, ?, ?, ?, ?, ?)`,
		params.SerialNumber, params.Name, params.Location, params.Description, params.Login, params.PasswordHash, boolToInt(params.IsActive))
	if err != nil {
		return model.Terminal{}, fmt.Errorf("create terminal: %w", err)
	}
	id, err := result.LastInsertId()
	if err != nil {
		return model.Terminal{}, fmt.Errorf("create terminal last insert id: %w", err)
	}
	return r.GetTerminalByID(ctx, id)
}

func (r *Repository) UpdateTerminal(ctx context.Context, id int64, params UpdateTerminalParams) (model.Terminal, error) {
	result, err := r.db.ExecContext(ctx, `
		UPDATE terminals
		SET serial_number = ?, name = ?, location = ?, description = ?, login = ?, password_hash = ?, is_active = ?, updated_at = CURRENT_TIMESTAMP
		WHERE id = ?`,
		params.SerialNumber, params.Name, params.Location, params.Description, params.Login, params.PasswordHash, boolToInt(params.IsActive), id)
	if err != nil {
		return model.Terminal{}, fmt.Errorf("update terminal: %w", err)
	}
	if err := ensureRowsAffected(result); err != nil {
		return model.Terminal{}, err
	}
	return r.GetTerminalByID(ctx, id)
}

func (r *Repository) DeleteTerminal(ctx context.Context, id int64) error {
	result, err := r.db.ExecContext(ctx, `DELETE FROM terminals WHERE id = ?`, id)
	if err != nil {
		return fmt.Errorf("delete terminal: %w", err)
	}
	return ensureRowsAffected(result)
}

func (r *Repository) GetKeyByID(ctx context.Context, id int64) (model.Key, error) {
	row := r.db.QueryRowContext(ctx, `
		SELECT id, name, key_value, version, description, created_at, updated_at
		FROM keys
		WHERE id = ?`, id)
	return scanKey(row)
}

func (r *Repository) ListKeys(ctx context.Context, filter KeyFilter) ([]model.Key, error) {
	query := `
		SELECT id, name, key_value, version, description, created_at, updated_at
		FROM keys
		WHERE 1=1`
	var args []any
	if filter.Name != "" {
		query += " AND name LIKE ?"
		args = append(args, "%"+filter.Name+"%")
	}
	if filter.Version != "" {
		query += " AND version = ?"
		args = append(args, filter.Version)
	}
	query += " ORDER BY id LIMIT ? OFFSET ?"
	args = append(args, normalizedLimit(filter.Limit), normalizedOffset(filter.Offset))

	rows, err := r.db.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, fmt.Errorf("list keys: %w", err)
	}
	defer rows.Close()

	var keys []model.Key
	for rows.Next() {
		key, err := scanKeyFromRows(rows)
		if err != nil {
			return nil, err
		}
		keys = append(keys, key)
	}

	return keys, rows.Err()
}

func (r *Repository) CreateKey(ctx context.Context, params CreateKeyParams) (model.Key, error) {
	result, err := r.db.ExecContext(ctx, `
		INSERT INTO keys (name, key_value, version, description)
		VALUES (?, ?, ?, ?)`,
		params.Name, params.KeyValue, params.Version, params.Description)
	if err != nil {
		return model.Key{}, fmt.Errorf("create key: %w", err)
	}
	id, err := result.LastInsertId()
	if err != nil {
		return model.Key{}, fmt.Errorf("create key last insert id: %w", err)
	}
	return r.GetKeyByID(ctx, id)
}

func (r *Repository) UpdateKey(ctx context.Context, id int64, params UpdateKeyParams) (model.Key, error) {
	result, err := r.db.ExecContext(ctx, `
		UPDATE keys
		SET name = ?, key_value = ?, version = ?, description = ?, updated_at = CURRENT_TIMESTAMP
		WHERE id = ?`,
		params.Name, params.KeyValue, params.Version, params.Description, id)
	if err != nil {
		return model.Key{}, fmt.Errorf("update key: %w", err)
	}
	if err := ensureRowsAffected(result); err != nil {
		return model.Key{}, err
	}
	return r.GetKeyByID(ctx, id)
}

func (r *Repository) DeleteKey(ctx context.Context, id int64) error {
	result, err := r.db.ExecContext(ctx, `DELETE FROM keys WHERE id = ?`, id)
	if err != nil {
		return fmt.Errorf("delete key: %w", err)
	}
	return ensureRowsAffected(result)
}

func (r *Repository) GetCardByID(ctx context.Context, id int64) (model.Card, error) {
	row := r.db.QueryRowContext(ctx, `
		SELECT id, card_number, balance, is_blocked, owner_name, key_id, expires_at, created_at, updated_at
		FROM cards
		WHERE id = ?`, id)
	return scanCard(row)
}

func (r *Repository) GetCardByNumber(ctx context.Context, number string) (model.Card, error) {
	row := r.db.QueryRowContext(ctx, `
		SELECT id, card_number, balance, is_blocked, owner_name, key_id, expires_at, created_at, updated_at
		FROM cards
		WHERE card_number = ?`, number)
	return scanCard(row)
}

func (r *Repository) ListCards(ctx context.Context, filter CardFilter) ([]model.Card, error) {
	query := `
		SELECT id, card_number, balance, is_blocked, owner_name, key_id, expires_at, created_at, updated_at
		FROM cards
		WHERE 1=1`
	var args []any
	if filter.CardNumber != "" {
		query += " AND card_number LIKE ?"
		args = append(args, "%"+filter.CardNumber+"%")
	}
	if filter.OwnerName != "" {
		query += " AND owner_name LIKE ?"
		args = append(args, "%"+filter.OwnerName+"%")
	}
	if filter.IsBlocked != nil {
		query += " AND is_blocked = ?"
		args = append(args, boolToInt(*filter.IsBlocked))
	}
	query += " ORDER BY id LIMIT ? OFFSET ?"
	args = append(args, normalizedLimit(filter.Limit), normalizedOffset(filter.Offset))

	rows, err := r.db.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, fmt.Errorf("list cards: %w", err)
	}
	defer rows.Close()

	var cards []model.Card
	for rows.Next() {
		card, err := scanCardFromRows(rows)
		if err != nil {
			return nil, err
		}
		cards = append(cards, card)
	}

	return cards, rows.Err()
}

func (r *Repository) CreateCard(ctx context.Context, params CreateCardParams) (model.Card, error) {
	result, err := r.db.ExecContext(ctx, `
		INSERT INTO cards (card_number, balance, is_blocked, owner_name, key_id, expires_at)
		VALUES (?, ?, ?, ?, ?, ?)`,
		params.CardNumber, params.Balance, boolToInt(params.IsBlocked), params.OwnerName, params.KeyID, nullableTime(params.ExpiresAt))
	if err != nil {
		return model.Card{}, fmt.Errorf("create card: %w", err)
	}
	id, err := result.LastInsertId()
	if err != nil {
		return model.Card{}, fmt.Errorf("create card last insert id: %w", err)
	}
	return r.GetCardByID(ctx, id)
}

func (r *Repository) UpdateCard(ctx context.Context, id int64, params UpdateCardParams) (model.Card, error) {
	result, err := r.db.ExecContext(ctx, `
		UPDATE cards
		SET card_number = ?, balance = ?, is_blocked = ?, owner_name = ?, key_id = ?, expires_at = ?, updated_at = CURRENT_TIMESTAMP
		WHERE id = ?`,
		params.CardNumber, params.Balance, boolToInt(params.IsBlocked), params.OwnerName, params.KeyID, nullableTime(params.ExpiresAt), id)
	if err != nil {
		return model.Card{}, fmt.Errorf("update card: %w", err)
	}
	if err := ensureRowsAffected(result); err != nil {
		return model.Card{}, err
	}
	return r.GetCardByID(ctx, id)
}

func (r *Repository) DeleteCard(ctx context.Context, id int64) error {
	result, err := r.db.ExecContext(ctx, `DELETE FROM cards WHERE id = ?`, id)
	if err != nil {
		return fmt.Errorf("delete card: %w", err)
	}
	return ensureRowsAffected(result)
}

func (r *Repository) GetTransactionByID(ctx context.Context, id int64) (model.Transaction, error) {
	row := r.db.QueryRowContext(ctx, `
		SELECT id, card_id, terminal_id, amount, status, reason_code, authorized_at, created_at
		FROM transactions
		WHERE id = ?`, id)
	return scanTransaction(row)
}

func (r *Repository) ListTransactions(ctx context.Context, filter TransactionFilter) ([]model.Transaction, error) {
	query := `
		SELECT id, card_id, terminal_id, amount, status, reason_code, authorized_at, created_at
		FROM transactions
		WHERE 1=1`
	var args []any
	if filter.Status != "" {
		query += " AND status = ?"
		args = append(args, filter.Status)
	}
	if filter.CardID != nil {
		query += " AND card_id = ?"
		args = append(args, *filter.CardID)
	}
	if filter.TerminalID != nil {
		query += " AND terminal_id = ?"
		args = append(args, *filter.TerminalID)
	}
	query += " ORDER BY id DESC LIMIT ? OFFSET ?"
	args = append(args, normalizedLimit(filter.Limit), normalizedOffset(filter.Offset))

	rows, err := r.db.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, fmt.Errorf("list transactions: %w", err)
	}
	defer rows.Close()

	var transactions []model.Transaction
	for rows.Next() {
		transaction, err := scanTransactionFromRows(rows)
		if err != nil {
			return nil, err
		}
		transactions = append(transactions, transaction)
	}

	return transactions, rows.Err()
}

func (r *Repository) CreateTransaction(ctx context.Context, params CreateTransactionParams) (model.Transaction, error) {
	result, err := r.db.ExecContext(ctx, `
		INSERT INTO transactions (card_id, terminal_id, amount, status, reason_code, authorized_at)
		VALUES (?, ?, ?, ?, ?, ?)`,
		nullableInt64(params.CardID), nullableInt64(params.TerminalID), params.Amount, params.Status, params.ReasonCode, nullableTime(params.AuthorizedAt))
	if err != nil {
		return model.Transaction{}, fmt.Errorf("create transaction: %w", err)
	}
	id, err := result.LastInsertId()
	if err != nil {
		return model.Transaction{}, fmt.Errorf("create transaction last insert id: %w", err)
	}
	return r.GetTransactionByID(ctx, id)
}

func (r *Repository) UpdateTransaction(ctx context.Context, id int64, params UpdateTransactionParams) (model.Transaction, error) {
	result, err := r.db.ExecContext(ctx, `
		UPDATE transactions
		SET card_id = ?, terminal_id = ?, amount = ?, status = ?, reason_code = ?, authorized_at = ?
		WHERE id = ?`,
		nullableInt64(params.CardID), nullableInt64(params.TerminalID), params.Amount, params.Status, params.ReasonCode, nullableTime(params.AuthorizedAt), id)
	if err != nil {
		return model.Transaction{}, fmt.Errorf("update transaction: %w", err)
	}
	if err := ensureRowsAffected(result); err != nil {
		return model.Transaction{}, err
	}
	return r.GetTransactionByID(ctx, id)
}

func (r *Repository) DeleteTransaction(ctx context.Context, id int64) error {
	result, err := r.db.ExecContext(ctx, `DELETE FROM transactions WHERE id = ?`, id)
	if err != nil {
		return fmt.Errorf("delete transaction: %w", err)
	}
	return ensureRowsAffected(result)
}

func (r *Repository) AuthorizePayment(ctx context.Context, terminalID int64, terminalSerial, cardNumber string, amount int64) (model.AuthorizationResult, error) {
	tx, err := r.db.BeginTx(ctx, nil)
	if err != nil {
		return model.AuthorizationResult{}, fmt.Errorf("begin authorization transaction: %w", err)
	}
	defer func() {
		if err != nil {
			_ = tx.Rollback()
		}
	}()

	terminal, err := scanTerminal(tx.QueryRowContext(ctx, `
		SELECT id, serial_number, name, location, description, login, password_hash, is_active, created_at, updated_at
		FROM terminals WHERE id = ?`, terminalID))
	if err != nil {
		if errors.Is(err, ErrNotFound) {
			return model.AuthorizationResult{Approved: false, Status: "declined", ReasonCode: "terminal_inactive"}, nil
		}
		return model.AuthorizationResult{}, err
	}

	if terminal.SerialNumber != terminalSerial || !terminal.IsActive {
		now := time.Now().UTC()
		if _, execErr := tx.ExecContext(ctx, `
			INSERT INTO transactions (terminal_id, amount, status, reason_code, authorized_at)
			VALUES (?, ?, ?, ?, ?)`,
			terminal.ID, amount, "declined", "terminal_inactive", now.Format(time.RFC3339)); execErr != nil {
			err = fmt.Errorf("log inactive terminal transaction: %w", execErr)
			return model.AuthorizationResult{}, err
		}
		if commitErr := tx.Commit(); commitErr != nil {
			err = fmt.Errorf("commit inactive terminal authorization: %w", commitErr)
			return model.AuthorizationResult{}, err
		}
		err = nil
		return model.AuthorizationResult{Approved: false, Status: "declined", ReasonCode: "terminal_inactive"}, nil
	}

	card, cardErr := scanCard(tx.QueryRowContext(ctx, `
		SELECT id, card_number, balance, is_blocked, owner_name, key_id, expires_at, created_at, updated_at
		FROM cards WHERE card_number = ?`, cardNumber))
	if cardErr != nil {
		if errors.Is(cardErr, ErrNotFound) {
			if commitErr := tx.Commit(); commitErr != nil {
				err = fmt.Errorf("commit card not found authorization: %w", commitErr)
				return model.AuthorizationResult{}, err
			}
			err = nil
			return model.AuthorizationResult{Approved: false, Status: "declined", ReasonCode: "card_not_found"}, nil
		}
		err = cardErr
		return model.AuthorizationResult{}, err
	}

	now := time.Now().UTC()
	result := model.AuthorizationResult{
		Approved:     false,
		Status:       "declined",
		ReasonCode:   "",
		BalanceAfter: card.Balance,
	}

	switch {
	case card.IsBlocked:
		result.ReasonCode = "card_blocked"
	case card.Balance < amount:
		result.ReasonCode = "insufficient_funds"
	default:
		result.Approved = true
		result.Status = "approved"
		result.ReasonCode = "approved"
		result.BalanceAfter = card.Balance - amount

		if _, err = tx.ExecContext(ctx, `
			UPDATE cards
			SET balance = ?, updated_at = CURRENT_TIMESTAMP
			WHERE id = ?`, result.BalanceAfter, card.ID); err != nil {
			err = fmt.Errorf("update card balance: %w", err)
			return model.AuthorizationResult{}, err
		}
	}

	if _, err = tx.ExecContext(ctx, `
		INSERT INTO transactions (card_id, terminal_id, amount, status, reason_code, authorized_at)
		VALUES (?, ?, ?, ?, ?, ?)`,
		card.ID, terminal.ID, amount, result.Status, result.ReasonCode, now.Format(time.RFC3339)); err != nil {
		err = fmt.Errorf("insert authorization transaction: %w", err)
		return model.AuthorizationResult{}, err
	}

	if err = tx.Commit(); err != nil {
		err = fmt.Errorf("commit authorization transaction: %w", err)
		return model.AuthorizationResult{}, err
	}

	return result, nil
}

func scanUser(row scanner) (model.User, error) {
	var (
		user                  model.User
		isAdmin               int
		createdAt, updatedAt  string
	)
	err := row.Scan(&user.ID, &user.Login, &user.Name, &user.PasswordHash, &isAdmin, &createdAt, &updatedAt)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return model.User{}, ErrNotFound
		}
		return model.User{}, fmt.Errorf("scan user: %w", err)
	}
	user.IsAdmin = isAdmin == 1
	user.CreatedAt, err = parseSQLiteTime(createdAt)
	if err != nil {
		return model.User{}, err
	}
	user.UpdatedAt, err = parseSQLiteTime(updatedAt)
	if err != nil {
		return model.User{}, err
	}
	return user, nil
}

func scanTerminal(row scanner) (model.Terminal, error) {
	var (
		terminal               model.Terminal
		isActive               int
		createdAt, updatedAt   string
	)
	err := row.Scan(&terminal.ID, &terminal.SerialNumber, &terminal.Name, &terminal.Location, &terminal.Description, &terminal.Login, &terminal.PasswordHash, &isActive, &createdAt, &updatedAt)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return model.Terminal{}, ErrNotFound
		}
		return model.Terminal{}, fmt.Errorf("scan terminal: %w", err)
	}
	terminal.IsActive = isActive == 1
	terminal.CreatedAt, err = parseSQLiteTime(createdAt)
	if err != nil {
		return model.Terminal{}, err
	}
	terminal.UpdatedAt, err = parseSQLiteTime(updatedAt)
	if err != nil {
		return model.Terminal{}, err
	}
	return terminal, nil
}

func scanKey(row scanner) (model.Key, error) {
	var (
		key                    model.Key
		createdAt, updatedAt   string
	)
	err := row.Scan(&key.ID, &key.Name, &key.KeyValue, &key.Version, &key.Description, &createdAt, &updatedAt)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return model.Key{}, ErrNotFound
		}
		return model.Key{}, fmt.Errorf("scan key: %w", err)
	}
	key.CreatedAt, err = parseSQLiteTime(createdAt)
	if err != nil {
		return model.Key{}, err
	}
	key.UpdatedAt, err = parseSQLiteTime(updatedAt)
	if err != nil {
		return model.Key{}, err
	}
	return key, nil
}

func scanCard(row scanner) (model.Card, error) {
	var (
		card                    model.Card
		isBlocked               int
		expiresAt               sql.NullString
		createdAt, updatedAt    string
	)
	err := row.Scan(&card.ID, &card.CardNumber, &card.Balance, &isBlocked, &card.OwnerName, &card.KeyID, &expiresAt, &createdAt, &updatedAt)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return model.Card{}, ErrNotFound
		}
		return model.Card{}, fmt.Errorf("scan card: %w", err)
	}
	card.IsBlocked = isBlocked == 1
	if expiresAt.Valid {
		parsed, parseErr := parseSQLiteTime(expiresAt.String)
		if parseErr != nil {
			return model.Card{}, parseErr
		}
		card.ExpiresAt = &parsed
	}
	card.CreatedAt, err = parseSQLiteTime(createdAt)
	if err != nil {
		return model.Card{}, err
	}
	card.UpdatedAt, err = parseSQLiteTime(updatedAt)
	if err != nil {
		return model.Card{}, err
	}
	return card, nil
}

func scanTransaction(row scanner) (model.Transaction, error) {
	var (
		transaction             model.Transaction
		cardID                  sql.NullInt64
		terminalID              sql.NullInt64
		authorizedAt            sql.NullString
		createdAt               string
	)
	err := row.Scan(&transaction.ID, &cardID, &terminalID, &transaction.Amount, &transaction.Status, &transaction.ReasonCode, &authorizedAt, &createdAt)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return model.Transaction{}, ErrNotFound
		}
		return model.Transaction{}, fmt.Errorf("scan transaction: %w", err)
	}
	if cardID.Valid {
		transaction.CardID = &cardID.Int64
	}
	if terminalID.Valid {
		transaction.TerminalID = &terminalID.Int64
	}
	if authorizedAt.Valid {
		parsed, parseErr := parseSQLiteTime(authorizedAt.String)
		if parseErr != nil {
			return model.Transaction{}, parseErr
		}
		transaction.AuthorizedAt = &parsed
	}
	transaction.CreatedAt, err = parseSQLiteTime(createdAt)
	if err != nil {
		return model.Transaction{}, err
	}
	return transaction, nil
}

type scanner interface {
	Scan(dest ...any) error
}

type rowsScanner interface {
	scanner
}

func scanUserFromRows(rows rowsScanner) (model.User, error) {
	return scanUser(rows)
}

func scanTerminalFromRows(rows rowsScanner) (model.Terminal, error) {
	return scanTerminal(rows)
}

func scanKeyFromRows(rows rowsScanner) (model.Key, error) {
	return scanKey(rows)
}

func scanCardFromRows(rows rowsScanner) (model.Card, error) {
	return scanCard(rows)
}

func scanTransactionFromRows(rows rowsScanner) (model.Transaction, error) {
	return scanTransaction(rows)
}

func parseSQLiteTime(value string) (time.Time, error) {
	value = strings.TrimSpace(value)
	if value == "" {
		return time.Time{}, nil
	}

	layouts := []string{
		time.RFC3339Nano,
		time.RFC3339,
		"2006-01-02 15:04:05",
		"2006-01-02T15:04:05",
	}

	for _, layout := range layouts {
		if parsed, err := time.Parse(layout, value); err == nil {
			return parsed.UTC(), nil
		}
	}

	return time.Time{}, fmt.Errorf("parse sqlite time %q: unsupported format", value)
}

func normalizedLimit(limit int) int {
	switch {
	case limit <= 0:
		return 50
	case limit > 100:
		return 100
	default:
		return limit
	}
}

func normalizedOffset(offset int) int {
	if offset < 0 {
		return 0
	}
	return offset
}

func boolToInt(v bool) int {
	if v {
		return 1
	}
	return 0
}

func ensureRowsAffected(result sql.Result) error {
	rows, err := result.RowsAffected()
	if err != nil {
		return fmt.Errorf("read rows affected: %w", err)
	}
	if rows == 0 {
		return ErrNotFound
	}
	return nil
}

func nullableTime(value *time.Time) any {
	if value == nil {
		return nil
	}
	return value.UTC().Format(time.RFC3339)
}

func nullableInt64(value *int64) any {
	if value == nil {
		return nil
	}
	return *value
}
