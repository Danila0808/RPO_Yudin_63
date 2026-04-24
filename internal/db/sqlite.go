package db

import (
	"database/sql"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	_ "github.com/mattn/go-sqlite3"
)

func Open(path string) (*sql.DB, error) {
	dsn := path
	switch {
	case path == ":memory:":
		dsn = "file::memory:?cache=shared&_foreign_keys=on&_busy_timeout=5000"
	case strings.HasPrefix(path, "file:"):
		separator := "?"
		if strings.Contains(path, "?") {
			separator = "&"
		}
		dsn = path + separator + "_foreign_keys=on&_busy_timeout=5000"
	default:
		if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
			return nil, fmt.Errorf("create db dir: %w", err)
		}
		dsn = fmt.Sprintf("%s?_foreign_keys=on&_busy_timeout=5000", path)
	}
	db, err := sql.Open("sqlite3", dsn)
	if err != nil {
		return nil, fmt.Errorf("open sqlite: %w", err)
	}

	db.SetMaxOpenConns(1)
	return db, nil
}
