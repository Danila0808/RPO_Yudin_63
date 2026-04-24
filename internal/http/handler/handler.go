package handler

import (
	"errors"
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"

	"transport-auth/internal/http/dto"
	"transport-auth/internal/http/middleware"
	"transport-auth/internal/model"
	"transport-auth/internal/repository"
	"transport-auth/internal/service"
)

type Handler struct {
	repo            *repository.Repository
	authService     *service.AuthService
	userService     *service.UserService
	terminalService *service.TerminalService
}

func New(repo *repository.Repository, authService *service.AuthService, userService *service.UserService, terminalService *service.TerminalService) *Handler {
	return &Handler{
		repo:            repo,
		authService:     authService,
		userService:     userService,
		terminalService: terminalService,
	}
}

func (h *Handler) Health(c *gin.Context) {
	c.JSON(http.StatusOK, dto.HealthResponse{Status: "ok"})
}

func (h *Handler) LoginUser(c *gin.Context) {
	var req dto.LoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	token, user, err := h.authService.LoginUser(c.Request.Context(), req.Login, req.Password)
	if err != nil {
		writeError(c, http.StatusUnauthorized, "invalid_credentials", "invalid login or password")
		return
	}

	role := "user"
	if user.IsAdmin {
		role = "admin"
	}

	c.JSON(http.StatusOK, dto.LoginResponse{
		AccessToken: token,
		TokenType:   "Bearer",
		Role:        role,
		EntityType:  "user",
		EntityID:    user.ID,
	})
}

func (h *Handler) LoginTerminal(c *gin.Context) {
	var req dto.LoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	token, terminal, err := h.authService.LoginTerminal(c.Request.Context(), req.Login, req.Password)
	if err != nil {
		writeError(c, http.StatusUnauthorized, "invalid_credentials", "invalid login or password")
		return
	}

	c.JSON(http.StatusOK, dto.LoginResponse{
		AccessToken: token,
		TokenType:   "Bearer",
		Role:        "terminal",
		EntityType:  "terminal",
		EntityID:    terminal.ID,
	})
}

func (h *Handler) ListUsers(c *gin.Context) {
	claims, _ := middleware.IdentityFromContext(c)
	if claims.Role != "admin" {
		writeError(c, http.StatusForbidden, "forbidden", "only administrators can list users")
		return
	}

	users, err := h.repo.ListUsers(c.Request.Context(), repository.UserFilter{
		Login:  c.Query("login"),
		Limit:  parseInt(c.Query("limit")),
		Offset: parseInt(c.Query("offset")),
	})
	if err != nil {
		writeError(c, http.StatusInternalServerError, "internal_error", err.Error())
		return
	}
	c.JSON(http.StatusOK, users)
}

func (h *Handler) GetUser(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}

	claims, _ := middleware.IdentityFromContext(c)
	if claims.Role != "admin" && claims.EntityID != id {
		writeError(c, http.StatusForbidden, "forbidden", "you can only access your own user record")
		return
	}

	user, err := h.repo.GetUserByID(c.Request.Context(), id)
	if err != nil {
		handleRepoError(c, err)
		return
	}
	c.JSON(http.StatusOK, user)
}

func (h *Handler) CreateUser(c *gin.Context) {
	claims, _ := middleware.IdentityFromContext(c)
	if claims.Role != "admin" {
		writeError(c, http.StatusForbidden, "forbidden", "only administrators can create users")
		return
	}

	var req dto.CreateUserRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	user, err := h.userService.Create(c.Request.Context(), req.Login, req.Name, req.Password, req.IsAdmin)
	if err != nil {
		writeError(c, mapWriteErrorStatus(err), "write_failed", err.Error())
		return
	}
	c.JSON(http.StatusCreated, user)
}

func (h *Handler) UpdateUser(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}

	claims, _ := middleware.IdentityFromContext(c)
	if claims.Role != "admin" && claims.EntityID != id {
		writeError(c, http.StatusForbidden, "forbidden", "you can only edit your own user record")
		return
	}

	var req dto.UpdateUserRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	isAdmin := req.IsAdmin
	if claims.Role != "admin" {
		isAdmin = false
	}

	user, err := h.userService.Update(c.Request.Context(), id, req.Login, req.Name, req.Password, isAdmin)
	if err != nil {
		handleWriteError(c, err)
		return
	}
	c.JSON(http.StatusOK, user)
}

func (h *Handler) DeleteUser(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}

	claims, _ := middleware.IdentityFromContext(c)
	if claims.Role != "admin" && claims.EntityID != id {
		writeError(c, http.StatusForbidden, "forbidden", "you can only delete your own user record")
		return
	}

	if err := h.repo.DeleteUser(c.Request.Context(), id); err != nil {
		handleWriteError(c, err)
		return
	}
	c.Status(http.StatusNoContent)
}

func (h *Handler) ListTerminals(c *gin.Context) {
	terminals, err := h.repo.ListTerminals(c.Request.Context(), repository.TerminalFilter{
		SerialNumber: c.Query("serial_number"),
		Name:         c.Query("name"),
		Limit:        parseInt(c.Query("limit")),
		Offset:       parseInt(c.Query("offset")),
	})
	if err != nil {
		writeError(c, http.StatusInternalServerError, "internal_error", err.Error())
		return
	}
	c.JSON(http.StatusOK, terminals)
}

func (h *Handler) GetTerminal(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}

	terminal, err := h.repo.GetTerminalByID(c.Request.Context(), id)
	if err != nil {
		handleRepoError(c, err)
		return
	}
	c.JSON(http.StatusOK, terminal)
}

func (h *Handler) CreateTerminal(c *gin.Context) {
	var req dto.CreateTerminalRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	terminal, err := h.terminalService.Create(c.Request.Context(), repository.CreateTerminalParams{
		SerialNumber: req.SerialNumber,
		Name:         req.Name,
		Location:     req.Location,
		Description:  req.Description,
		Login:        req.Login,
		IsActive:     boolOrDefault(req.IsActive, true),
	}, req.Password)
	if err != nil {
		handleWriteError(c, err)
		return
	}
	c.JSON(http.StatusCreated, terminal)
}

func (h *Handler) UpdateTerminal(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}

	var req dto.UpdateTerminalRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	current, err := h.repo.GetTerminalByID(c.Request.Context(), id)
	if err != nil {
		handleRepoError(c, err)
		return
	}

	terminal, err := h.terminalService.Update(c.Request.Context(), id, repository.UpdateTerminalParams{
		SerialNumber: req.SerialNumber,
		Name:         req.Name,
		Location:     req.Location,
		Description:  req.Description,
		Login:        req.Login,
		IsActive:     boolOrDefault(req.IsActive, current.IsActive),
	}, req.Password)
	if err != nil {
		handleWriteError(c, err)
		return
	}
	c.JSON(http.StatusOK, terminal)
}

func (h *Handler) DeleteTerminal(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}
	if err := h.repo.DeleteTerminal(c.Request.Context(), id); err != nil {
		handleWriteError(c, err)
		return
	}
	c.Status(http.StatusNoContent)
}

func (h *Handler) ListKeys(c *gin.Context) {
	claims, _ := middleware.IdentityFromContext(c)
	if claims.Role != "admin" {
		writeError(c, http.StatusForbidden, "forbidden", "only administrators can access keys")
		return
	}

	keys, err := h.repo.ListKeys(c.Request.Context(), repository.KeyFilter{
		Name:    c.Query("name"),
		Version: c.Query("version"),
		Limit:   parseInt(c.Query("limit")),
		Offset:  parseInt(c.Query("offset")),
	})
	if err != nil {
		writeError(c, http.StatusInternalServerError, "internal_error", err.Error())
		return
	}
	c.JSON(http.StatusOK, keys)
}

func (h *Handler) GetKey(c *gin.Context) {
	claims, _ := middleware.IdentityFromContext(c)
	if claims.Role != "admin" {
		writeError(c, http.StatusForbidden, "forbidden", "only administrators can access keys")
		return
	}

	id, ok := parseID(c)
	if !ok {
		return
	}

	key, err := h.repo.GetKeyByID(c.Request.Context(), id)
	if err != nil {
		handleRepoError(c, err)
		return
	}
	c.JSON(http.StatusOK, key)
}

func (h *Handler) CreateKey(c *gin.Context) {
	claims, _ := middleware.IdentityFromContext(c)
	if claims.Role != "admin" {
		writeError(c, http.StatusForbidden, "forbidden", "only administrators can modify keys")
		return
	}

	var req dto.CreateKeyRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	key, err := h.repo.CreateKey(c.Request.Context(), repository.CreateKeyParams{
		Name:        req.Name,
		KeyValue:    req.KeyValue,
		Version:     req.Version,
		Description: req.Description,
	})
	if err != nil {
		handleWriteError(c, err)
		return
	}
	c.JSON(http.StatusCreated, key)
}

func (h *Handler) UpdateKey(c *gin.Context) {
	claims, _ := middleware.IdentityFromContext(c)
	if claims.Role != "admin" {
		writeError(c, http.StatusForbidden, "forbidden", "only administrators can modify keys")
		return
	}

	id, ok := parseID(c)
	if !ok {
		return
	}

	var req dto.UpdateKeyRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	key, err := h.repo.UpdateKey(c.Request.Context(), id, repository.UpdateKeyParams{
		Name:        req.Name,
		KeyValue:    req.KeyValue,
		Version:     req.Version,
		Description: req.Description,
	})
	if err != nil {
		handleWriteError(c, err)
		return
	}
	c.JSON(http.StatusOK, key)
}

func (h *Handler) DeleteKey(c *gin.Context) {
	claims, _ := middleware.IdentityFromContext(c)
	if claims.Role != "admin" {
		writeError(c, http.StatusForbidden, "forbidden", "only administrators can modify keys")
		return
	}

	id, ok := parseID(c)
	if !ok {
		return
	}
	if err := h.repo.DeleteKey(c.Request.Context(), id); err != nil {
		handleWriteError(c, err)
		return
	}
	c.Status(http.StatusNoContent)
}

func (h *Handler) ListCards(c *gin.Context) {
	var blocked *bool
	if raw := c.Query("is_blocked"); raw != "" {
		value, err := strconv.ParseBool(raw)
		if err != nil {
			writeError(c, http.StatusBadRequest, "validation_error", "is_blocked must be a boolean")
			return
		}
		blocked = &value
	}

	cards, err := h.repo.ListCards(c.Request.Context(), repository.CardFilter{
		CardNumber: c.Query("card_number"),
		OwnerName:  c.Query("owner_name"),
		IsBlocked:  blocked,
		Limit:      parseInt(c.Query("limit")),
		Offset:     parseInt(c.Query("offset")),
	})
	if err != nil {
		writeError(c, http.StatusInternalServerError, "internal_error", err.Error())
		return
	}
	c.JSON(http.StatusOK, cards)
}

func (h *Handler) GetCard(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}

	card, err := h.repo.GetCardByID(c.Request.Context(), id)
	if err != nil {
		handleRepoError(c, err)
		return
	}
	c.JSON(http.StatusOK, card)
}

func (h *Handler) CreateCard(c *gin.Context) {
	var req dto.CreateCardRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	card, err := h.repo.CreateCard(c.Request.Context(), repository.CreateCardParams{
		CardNumber: req.CardNumber,
		Balance:    req.Balance,
		IsBlocked:  req.IsBlocked,
		OwnerName:  req.OwnerName,
		KeyID:      req.KeyID,
		ExpiresAt:  req.ExpiresAt,
	})
	if err != nil {
		handleWriteError(c, err)
		return
	}
	c.JSON(http.StatusCreated, card)
}

func (h *Handler) UpdateCard(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}

	var req dto.UpdateCardRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	card, err := h.repo.UpdateCard(c.Request.Context(), id, repository.UpdateCardParams{
		CardNumber: req.CardNumber,
		Balance:    req.Balance,
		IsBlocked:  req.IsBlocked,
		OwnerName:  req.OwnerName,
		KeyID:      req.KeyID,
		ExpiresAt:  req.ExpiresAt,
	})
	if err != nil {
		handleWriteError(c, err)
		return
	}
	c.JSON(http.StatusOK, card)
}

func (h *Handler) DeleteCard(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}
	if err := h.repo.DeleteCard(c.Request.Context(), id); err != nil {
		handleWriteError(c, err)
		return
	}
	c.Status(http.StatusNoContent)
}

func (h *Handler) ListTransactions(c *gin.Context) {
	filter := repository.TransactionFilter{
		Status: c.Query("status"),
		Limit:  parseInt(c.Query("limit")),
		Offset: parseInt(c.Query("offset")),
	}

	if raw := c.Query("card_id"); raw != "" {
		value, err := strconv.ParseInt(raw, 10, 64)
		if err != nil {
			writeError(c, http.StatusBadRequest, "validation_error", "card_id must be an integer")
			return
		}
		filter.CardID = &value
	}
	if raw := c.Query("terminal_id"); raw != "" {
		value, err := strconv.ParseInt(raw, 10, 64)
		if err != nil {
			writeError(c, http.StatusBadRequest, "validation_error", "terminal_id must be an integer")
			return
		}
		filter.TerminalID = &value
	}

	transactions, err := h.repo.ListTransactions(c.Request.Context(), filter)
	if err != nil {
		writeError(c, http.StatusInternalServerError, "internal_error", err.Error())
		return
	}
	c.JSON(http.StatusOK, transactions)
}

func (h *Handler) GetTransaction(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}
	transaction, err := h.repo.GetTransactionByID(c.Request.Context(), id)
	if err != nil {
		handleRepoError(c, err)
		return
	}
	c.JSON(http.StatusOK, transaction)
}

func (h *Handler) CreateTransaction(c *gin.Context) {
	var req dto.CreateTransactionRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	transaction, err := h.repo.CreateTransaction(c.Request.Context(), repository.CreateTransactionParams{
		CardID:       req.CardID,
		TerminalID:   req.TerminalID,
		Amount:       req.Amount,
		Status:       req.Status,
		ReasonCode:   req.ReasonCode,
		AuthorizedAt: req.AuthorizedAt,
	})
	if err != nil {
		handleWriteError(c, err)
		return
	}
	c.JSON(http.StatusCreated, transaction)
}

func (h *Handler) UpdateTransaction(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}

	var req dto.UpdateTransactionRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	transaction, err := h.repo.UpdateTransaction(c.Request.Context(), id, repository.UpdateTransactionParams{
		CardID:       req.CardID,
		TerminalID:   req.TerminalID,
		Amount:       req.Amount,
		Status:       req.Status,
		ReasonCode:   req.ReasonCode,
		AuthorizedAt: req.AuthorizedAt,
	})
	if err != nil {
		handleWriteError(c, err)
		return
	}
	c.JSON(http.StatusOK, transaction)
}

func (h *Handler) DeleteTransaction(c *gin.Context) {
	id, ok := parseID(c)
	if !ok {
		return
	}
	if err := h.repo.DeleteTransaction(c.Request.Context(), id); err != nil {
		handleWriteError(c, err)
		return
	}
	c.Status(http.StatusNoContent)
}

func (h *Handler) AuthorizeTerminalTransaction(c *gin.Context) {
	var req dto.AuthorizationRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		writeValidationError(c, err)
		return
	}

	claims, _ := middleware.IdentityFromContext(c)
	result, err := h.terminalService.AuthorizePayment(c.Request.Context(), claims.EntityID, req.TerminalSerial, req.CardNumber, req.Amount)
	if err != nil && !errors.Is(err, service.ErrInvalidAmount) {
		writeError(c, http.StatusInternalServerError, "internal_error", err.Error())
		return
	}
	c.JSON(http.StatusOK, dto.AuthorizationResponse(result))
}

func (h *Handler) TerminalKeys(c *gin.Context) {
	keys, err := h.repo.ListKeys(c.Request.Context(), repository.KeyFilter{Limit: 100, Offset: 0})
	if err != nil {
		writeError(c, http.StatusInternalServerError, "internal_error", err.Error())
		return
	}
	c.JSON(http.StatusOK, keys)
}

func parseID(c *gin.Context) (int64, bool) {
	id, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		writeError(c, http.StatusBadRequest, "validation_error", "id must be an integer")
		return 0, false
	}
	return id, true
}

func parseInt(value string) int {
	if value == "" {
		return 0
	}
	parsed, err := strconv.Atoi(value)
	if err != nil {
		return 0
	}
	return parsed
}

func boolOrDefault(value *bool, fallback bool) bool {
	if value == nil {
		return fallback
	}
	return *value
}

func handleRepoError(c *gin.Context, err error) {
	if errors.Is(err, repository.ErrNotFound) {
		writeError(c, http.StatusNotFound, "not_found", "resource not found")
		return
	}
	writeError(c, http.StatusInternalServerError, "internal_error", err.Error())
}

func handleWriteError(c *gin.Context, err error) {
	if errors.Is(err, repository.ErrNotFound) {
		writeError(c, http.StatusNotFound, "not_found", "resource not found")
		return
	}
	writeError(c, mapWriteErrorStatus(err), "write_failed", err.Error())
}

func mapWriteErrorStatus(err error) int {
	if errors.Is(err, repository.ErrNotFound) {
		return http.StatusNotFound
	}
	return http.StatusBadRequest
}

func writeValidationError(c *gin.Context, err error) {
	writeError(c, http.StatusBadRequest, "validation_error", err.Error())
}

func writeError(c *gin.Context, status int, code, message string) {
	c.AbortWithStatusJSON(status, dto.ErrorResponse{
		Error: dto.ErrorBody{
			Code:    code,
			Message: message,
		},
	})
}

func RoleFromClaims(claims model.Claims) string {
	return claims.Role
}
