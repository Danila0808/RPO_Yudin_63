package config

import (
	"os"
	"strconv"
)

type Config struct {
	AppHost           string
	AppPort           int
	DBPath            string
	MigrationsDir     string
	JWTSecret         string
	TLSCertPath       string
	TLSKeyPath        string
	InitialAdminLogin string
	InitialAdminName  string
	InitialAdminPass  string
}

func Load() Config {
	return Config{
		AppHost:           getEnv("APP_HOST", "127.0.0.1"),
		AppPort:           getEnvAsInt("APP_PORT", 8080),
		DBPath:            getEnv("DB_PATH", "./data/transport_auth.db"),
		MigrationsDir:     getEnv("MIGRATIONS_DIR", "./migrations"),
		JWTSecret:         getEnv("JWT_SECRET", "change-me-super-secret"),
		TLSCertPath:       getEnv("TLS_CERT_PATH", "/etc/nginx/certs/localhost.crt"),
		TLSKeyPath:        getEnv("TLS_KEY_PATH", "/etc/nginx/certs/localhost.key"),
		InitialAdminLogin: getEnv("INITIAL_ADMIN_LOGIN", "admin"),
		InitialAdminName:  getEnv("INITIAL_ADMIN_NAME", "Administrator"),
		InitialAdminPass:  getEnv("INITIAL_ADMIN_PASSWORD", "admin123"),
	}
}

func (c Config) Address() string {
	return c.AppHost + ":" + strconv.Itoa(c.AppPort)
}

func getEnv(key, fallback string) string {
	if value, ok := os.LookupEnv(key); ok && value != "" {
		return value
	}
	return fallback
}

func getEnvAsInt(key string, fallback int) int {
	if value, ok := os.LookupEnv(key); ok && value != "" {
		parsed, err := strconv.Atoi(value)
		if err == nil {
			return parsed
		}
	}
	return fallback
}
