package docs

import "github.com/swaggo/swag"

const docTemplate = `{
  "swagger": "2.0",
  "info": {
    "title": "Transport Card Authorization API",
    "description": "REST API for transport card authorization, CRUD operations, JWT authentication, and terminal payment approval.",
    "version": "1.0.0"
  },
  "host": "localhost:8888",
  "basePath": "/api/v1",
  "schemes": ["https"],
  "securityDefinitions": {
    "BearerAuth": {
      "type": "apiKey",
      "name": "Authorization",
      "in": "header",
      "description": "Bearer JWT token"
    }
  },
  "paths": {
    "/health": {
      "get": {
        "summary": "Health check",
        "produces": ["application/json"],
        "responses": {
          "200": {
            "description": "OK",
            "schema": { "$ref": "#/definitions/HealthResponse" }
          }
        }
      }
    },
    "/auth/login": {
      "post": {
        "summary": "User login",
        "consumes": ["application/json"],
        "produces": ["application/json"],
        "parameters": [{ "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/LoginRequest" } }],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/LoginResponse" } },
          "401": { "description": "Unauthorized", "schema": { "$ref": "#/definitions/ErrorResponse" } }
        }
      }
    },
    "/terminal/auth/login": {
      "post": {
        "summary": "Terminal login",
        "consumes": ["application/json"],
        "produces": ["application/json"],
        "parameters": [{ "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/LoginRequest" } }],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/LoginResponse" } },
          "401": { "description": "Unauthorized", "schema": { "$ref": "#/definitions/ErrorResponse" } }
        }
      }
    },
    "/users": {
      "get": {
        "summary": "List users",
        "security": [{ "BearerAuth": [] }],
        "parameters": [
          { "in": "query", "name": "login", "type": "string" },
          { "in": "query", "name": "limit", "type": "integer" },
          { "in": "query", "name": "offset", "type": "integer" }
        ],
        "responses": {
          "200": { "description": "OK", "schema": { "type": "array", "items": { "$ref": "#/definitions/User" } } },
          "403": { "description": "Forbidden", "schema": { "$ref": "#/definitions/ErrorResponse" } }
        }
      },
      "post": {
        "summary": "Create user",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/CreateUserRequest" } }],
        "responses": {
          "201": { "description": "Created", "schema": { "$ref": "#/definitions/User" } },
          "400": { "description": "Bad request", "schema": { "$ref": "#/definitions/ErrorResponse" } }
        }
      }
    },
    "/users/{id}": {
      "get": {
        "summary": "Get user",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "path", "name": "id", "required": true, "type": "integer" }],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/User" } },
          "404": { "description": "Not found", "schema": { "$ref": "#/definitions/ErrorResponse" } }
        }
      },
      "put": {
        "summary": "Update user",
        "security": [{ "BearerAuth": [] }],
        "parameters": [
          { "in": "path", "name": "id", "required": true, "type": "integer" },
          { "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/UpdateUserRequest" } }
        ],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/User" } }
        }
      },
      "delete": {
        "summary": "Delete user",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "path", "name": "id", "required": true, "type": "integer" }],
        "responses": {
          "204": { "description": "No content" }
        }
      }
    },
    "/terminals": {
      "get": {
        "summary": "List terminals",
        "security": [{ "BearerAuth": [] }],
        "parameters": [
          { "in": "query", "name": "serial_number", "type": "string" },
          { "in": "query", "name": "name", "type": "string" },
          { "in": "query", "name": "limit", "type": "integer" },
          { "in": "query", "name": "offset", "type": "integer" }
        ],
        "responses": {
          "200": { "description": "OK", "schema": { "type": "array", "items": { "$ref": "#/definitions/Terminal" } } }
        }
      },
      "post": {
        "summary": "Create terminal",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/CreateTerminalRequest" } }],
        "responses": {
          "201": { "description": "Created", "schema": { "$ref": "#/definitions/Terminal" } }
        }
      }
    },
    "/terminals/{id}": {
      "get": {
        "summary": "Get terminal",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "path", "name": "id", "required": true, "type": "integer" }],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/Terminal" } }
        }
      },
      "put": {
        "summary": "Update terminal",
        "security": [{ "BearerAuth": [] }],
        "parameters": [
          { "in": "path", "name": "id", "required": true, "type": "integer" },
          { "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/UpdateTerminalRequest" } }
        ],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/Terminal" } }
        }
      },
      "delete": {
        "summary": "Delete terminal",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "path", "name": "id", "required": true, "type": "integer" }],
        "responses": {
          "204": { "description": "No content" }
        }
      }
    },
    "/keys": {
      "get": {
        "summary": "List keys",
        "security": [{ "BearerAuth": [] }],
        "parameters": [
          { "in": "query", "name": "name", "type": "string" },
          { "in": "query", "name": "version", "type": "string" }
        ],
        "responses": {
          "200": { "description": "OK", "schema": { "type": "array", "items": { "$ref": "#/definitions/Key" } } }
        }
      },
      "post": {
        "summary": "Create key",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/CreateKeyRequest" } }],
        "responses": {
          "201": { "description": "Created", "schema": { "$ref": "#/definitions/Key" } }
        }
      }
    },
    "/keys/{id}": {
      "get": {
        "summary": "Get key",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "path", "name": "id", "required": true, "type": "integer" }],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/Key" } }
        }
      },
      "put": {
        "summary": "Update key",
        "security": [{ "BearerAuth": [] }],
        "parameters": [
          { "in": "path", "name": "id", "required": true, "type": "integer" },
          { "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/UpdateKeyRequest" } }
        ],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/Key" } }
        }
      },
      "delete": {
        "summary": "Delete key",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "path", "name": "id", "required": true, "type": "integer" }],
        "responses": {
          "204": { "description": "No content" }
        }
      }
    },
    "/cards": {
      "get": {
        "summary": "List cards",
        "security": [{ "BearerAuth": [] }],
        "parameters": [
          { "in": "query", "name": "card_number", "type": "string" },
          { "in": "query", "name": "owner_name", "type": "string" },
          { "in": "query", "name": "is_blocked", "type": "boolean" }
        ],
        "responses": {
          "200": { "description": "OK", "schema": { "type": "array", "items": { "$ref": "#/definitions/Card" } } }
        }
      },
      "post": {
        "summary": "Create card",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/CreateCardRequest" } }],
        "responses": {
          "201": { "description": "Created", "schema": { "$ref": "#/definitions/Card" } }
        }
      }
    },
    "/cards/{id}": {
      "get": {
        "summary": "Get card",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "path", "name": "id", "required": true, "type": "integer" }],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/Card" } }
        }
      },
      "put": {
        "summary": "Update card",
        "security": [{ "BearerAuth": [] }],
        "parameters": [
          { "in": "path", "name": "id", "required": true, "type": "integer" },
          { "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/UpdateCardRequest" } }
        ],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/Card" } }
        }
      },
      "delete": {
        "summary": "Delete card",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "path", "name": "id", "required": true, "type": "integer" }],
        "responses": {
          "204": { "description": "No content" }
        }
      }
    },
    "/transactions": {
      "get": {
        "summary": "List transactions",
        "security": [{ "BearerAuth": [] }],
        "parameters": [
          { "in": "query", "name": "status", "type": "string" },
          { "in": "query", "name": "card_id", "type": "integer" },
          { "in": "query", "name": "terminal_id", "type": "integer" }
        ],
        "responses": {
          "200": { "description": "OK", "schema": { "type": "array", "items": { "$ref": "#/definitions/Transaction" } } }
        }
      },
      "post": {
        "summary": "Create transaction",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/CreateTransactionRequest" } }],
        "responses": {
          "201": { "description": "Created", "schema": { "$ref": "#/definitions/Transaction" } }
        }
      }
    },
    "/transactions/{id}": {
      "get": {
        "summary": "Get transaction",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "path", "name": "id", "required": true, "type": "integer" }],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/Transaction" } }
        }
      },
      "put": {
        "summary": "Update transaction",
        "security": [{ "BearerAuth": [] }],
        "parameters": [
          { "in": "path", "name": "id", "required": true, "type": "integer" },
          { "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/UpdateTransactionRequest" } }
        ],
        "responses": {
          "200": { "description": "OK", "schema": { "$ref": "#/definitions/Transaction" } }
        }
      },
      "delete": {
        "summary": "Delete transaction",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "path", "name": "id", "required": true, "type": "integer" }],
        "responses": {
          "204": { "description": "No content" }
        }
      }
    },
    "/terminal/transactions/authorize": {
      "post": {
        "summary": "Authorize payment transaction",
        "security": [{ "BearerAuth": [] }],
        "parameters": [{ "in": "body", "name": "body", "required": true, "schema": { "$ref": "#/definitions/AuthorizationRequest" } }],
        "responses": {
          "200": { "description": "Authorization result", "schema": { "$ref": "#/definitions/AuthorizationResponse" } }
        }
      }
    },
    "/terminal/keys": {
      "get": {
        "summary": "Get terminal keys",
        "security": [{ "BearerAuth": [] }],
        "responses": {
          "200": { "description": "OK", "schema": { "type": "array", "items": { "$ref": "#/definitions/Key" } } }
        }
      }
    }
  },
  "definitions": {
    "HealthResponse": {
      "type": "object",
      "properties": { "status": { "type": "string" } }
    },
    "ErrorResponse": {
      "type": "object",
      "properties": {
        "error": {
          "type": "object",
          "properties": {
            "code": { "type": "string" },
            "message": { "type": "string" }
          }
        }
      }
    },
    "LoginRequest": {
      "type": "object",
      "required": ["login", "password"],
      "properties": {
        "login": { "type": "string" },
        "password": { "type": "string" }
      }
    },
    "LoginResponse": {
      "type": "object",
      "properties": {
        "access_token": { "type": "string" },
        "token_type": { "type": "string" },
        "role": { "type": "string" },
        "entity_type": { "type": "string" },
        "entity_id": { "type": "integer" }
      }
    },
    "User": {
      "type": "object",
      "properties": {
        "id": { "type": "integer" },
        "login": { "type": "string" },
        "name": { "type": "string" },
        "is_admin": { "type": "boolean" },
        "created_at": { "type": "string", "format": "date-time" },
        "updated_at": { "type": "string", "format": "date-time" }
      }
    },
    "CreateUserRequest": {
      "type": "object",
      "required": ["login", "name", "password"],
      "properties": {
        "login": { "type": "string" },
        "name": { "type": "string" },
        "password": { "type": "string" },
        "is_admin": { "type": "boolean" }
      }
    },
    "UpdateUserRequest": {
      "type": "object",
      "required": ["login", "name"],
      "properties": {
        "login": { "type": "string" },
        "name": { "type": "string" },
        "password": { "type": "string" },
        "is_admin": { "type": "boolean" }
      }
    },
    "Terminal": {
      "type": "object",
      "properties": {
        "id": { "type": "integer" },
        "serial_number": { "type": "string" },
        "name": { "type": "string" },
        "location": { "type": "string" },
        "description": { "type": "string" },
        "login": { "type": "string" },
        "is_active": { "type": "boolean" },
        "created_at": { "type": "string", "format": "date-time" },
        "updated_at": { "type": "string", "format": "date-time" }
      }
    },
    "CreateTerminalRequest": {
      "type": "object",
      "required": ["serial_number", "name", "location", "login", "password"],
      "properties": {
        "serial_number": { "type": "string" },
        "name": { "type": "string" },
        "location": { "type": "string" },
        "description": { "type": "string" },
        "login": { "type": "string" },
        "password": { "type": "string" },
        "is_active": { "type": "boolean" }
      }
    },
    "UpdateTerminalRequest": {
      "type": "object",
      "required": ["serial_number", "name", "location", "login"],
      "properties": {
        "serial_number": { "type": "string" },
        "name": { "type": "string" },
        "location": { "type": "string" },
        "description": { "type": "string" },
        "login": { "type": "string" },
        "password": { "type": "string" },
        "is_active": { "type": "boolean" }
      }
    },
    "Key": {
      "type": "object",
      "properties": {
        "id": { "type": "integer" },
        "name": { "type": "string" },
        "key_value": { "type": "string" },
        "version": { "type": "string" },
        "description": { "type": "string" },
        "created_at": { "type": "string", "format": "date-time" },
        "updated_at": { "type": "string", "format": "date-time" }
      }
    },
    "CreateKeyRequest": {
      "type": "object",
      "required": ["name", "key_value", "version"],
      "properties": {
        "name": { "type": "string" },
        "key_value": { "type": "string" },
        "version": { "type": "string" },
        "description": { "type": "string" }
      }
    },
    "UpdateKeyRequest": {
      "type": "object",
      "required": ["name", "key_value", "version"],
      "properties": {
        "name": { "type": "string" },
        "key_value": { "type": "string" },
        "version": { "type": "string" },
        "description": { "type": "string" }
      }
    },
    "Card": {
      "type": "object",
      "properties": {
        "id": { "type": "integer" },
        "card_number": { "type": "string" },
        "balance": { "type": "integer" },
        "is_blocked": { "type": "boolean" },
        "owner_name": { "type": "string" },
        "key_id": { "type": "integer" },
        "expires_at": { "type": "string", "format": "date-time" },
        "created_at": { "type": "string", "format": "date-time" },
        "updated_at": { "type": "string", "format": "date-time" }
      }
    },
    "CreateCardRequest": {
      "type": "object",
      "required": ["card_number", "owner_name", "key_id"],
      "properties": {
        "card_number": { "type": "string" },
        "balance": { "type": "integer" },
        "is_blocked": { "type": "boolean" },
        "owner_name": { "type": "string" },
        "key_id": { "type": "integer" },
        "expires_at": { "type": "string", "format": "date-time" }
      }
    },
    "UpdateCardRequest": {
      "type": "object",
      "required": ["card_number", "owner_name", "key_id"],
      "properties": {
        "card_number": { "type": "string" },
        "balance": { "type": "integer" },
        "is_blocked": { "type": "boolean" },
        "owner_name": { "type": "string" },
        "key_id": { "type": "integer" },
        "expires_at": { "type": "string", "format": "date-time" }
      }
    },
    "Transaction": {
      "type": "object",
      "properties": {
        "id": { "type": "integer" },
        "card_id": { "type": "integer" },
        "terminal_id": { "type": "integer" },
        "amount": { "type": "integer" },
        "status": { "type": "string" },
        "reason_code": { "type": "string" },
        "authorized_at": { "type": "string", "format": "date-time" },
        "created_at": { "type": "string", "format": "date-time" }
      }
    },
    "CreateTransactionRequest": {
      "type": "object",
      "required": ["amount", "status"],
      "properties": {
        "card_id": { "type": "integer" },
        "terminal_id": { "type": "integer" },
        "amount": { "type": "integer" },
        "status": { "type": "string" },
        "reason_code": { "type": "string" },
        "authorized_at": { "type": "string", "format": "date-time" }
      }
    },
    "UpdateTransactionRequest": {
      "type": "object",
      "required": ["amount", "status"],
      "properties": {
        "card_id": { "type": "integer" },
        "terminal_id": { "type": "integer" },
        "amount": { "type": "integer" },
        "status": { "type": "string" },
        "reason_code": { "type": "string" },
        "authorized_at": { "type": "string", "format": "date-time" }
      }
    },
    "AuthorizationRequest": {
      "type": "object",
      "required": ["card_number", "amount", "terminal_serial"],
      "properties": {
        "card_number": { "type": "string" },
        "amount": { "type": "integer" },
        "terminal_serial": { "type": "string" }
      }
    },
    "AuthorizationResponse": {
      "type": "object",
      "properties": {
        "approved": { "type": "boolean" },
        "status": { "type": "string" },
        "reason_code": { "type": "string" },
        "balance_after": { "type": "integer" }
      }
    }
  }
}`

var SwaggerInfo = &swag.Spec{
	Version:          "1.0.0",
	Host:             "localhost:8888",
	BasePath:         "/api/v1",
	Schemes:          []string{"https"},
	Title:            "Transport Card Authorization API",
	Description:      "REST API for transport cards, terminals, users, keys, transactions, JWT auth, and Swagger docs.",
	InfoInstanceName: "swagger",
	SwaggerTemplate:  docTemplate,
	LeftDelim:        "{{",
	RightDelim:       "}}",
}

func init() {
	swag.Register(SwaggerInfo.InstanceName(), SwaggerInfo)
}
