-- +goose Up
INSERT INTO users (login, name, password_hash, is_admin)
SELECT 'admin', 'Administrator', '$2a$10$X6AYOg.o1au8tq3xEKw6OejieMdoZcFP5NBzcIcZU8ScE4zVZqzzi', 1
WHERE NOT EXISTS (SELECT 1 FROM users WHERE login = 'admin');

INSERT INTO users (login, name, password_hash, is_admin)
SELECT 'operator', 'Transport Operator', '$2a$10$pi2KX3iJK4xB.Td38dBH4.R9XgfC/Fd5MQCecrzftUWtr29l9T1qC', 0
WHERE NOT EXISTS (SELECT 1 FROM users WHERE login = 'operator');

INSERT INTO keys (name, key_value, version, description)
SELECT 'Main Key', 'A0A1A2A3A4A5', 'v1', 'Primary demo key'
WHERE NOT EXISTS (SELECT 1 FROM keys WHERE name = 'Main Key' AND version = 'v1');

INSERT INTO keys (name, key_value, version, description)
SELECT 'Backup Key', 'B0B1B2B3B4B5', 'v1', 'Backup demo key'
WHERE NOT EXISTS (SELECT 1 FROM keys WHERE name = 'Backup Key' AND version = 'v1');

INSERT INTO terminals (serial_number, name, location, description, login, password_hash, is_active)
SELECT 'TERM-0001', 'Metro Gate 1', 'Central Station', 'Main gate terminal', 'terminal1', '$2a$10$rYzGLRD3soNEGyDxJyl02eyW.Mzxcc8RRu1QR9IlJ3foqY1fKbfWW', 1
WHERE NOT EXISTS (SELECT 1 FROM terminals WHERE serial_number = 'TERM-0001');

INSERT INTO terminals (serial_number, name, location, description, login, password_hash, is_active)
SELECT 'TERM-0002', 'Metro Gate 2', 'North Station', 'Backup gate terminal', 'terminal2', '$2a$10$rYzGLRD3soNEGyDxJyl02eyW.Mzxcc8RRu1QR9IlJ3foqY1fKbfWW', 1
WHERE NOT EXISTS (SELECT 1 FROM terminals WHERE serial_number = 'TERM-0002');

INSERT INTO cards (card_number, balance, is_blocked, owner_name, key_id, expires_at)
SELECT 'CARD-0001', 5000, 0, 'Ivan Petrov', (SELECT id FROM keys WHERE name = 'Main Key' LIMIT 1), '2030-01-01T00:00:00Z'
WHERE NOT EXISTS (SELECT 1 FROM cards WHERE card_number = 'CARD-0001');

INSERT INTO cards (card_number, balance, is_blocked, owner_name, key_id, expires_at)
SELECT 'CARD-0002', 1200, 0, 'Anna Sidorova', (SELECT id FROM keys WHERE name = 'Backup Key' LIMIT 1), '2030-01-01T00:00:00Z'
WHERE NOT EXISTS (SELECT 1 FROM cards WHERE card_number = 'CARD-0002');

INSERT INTO cards (card_number, balance, is_blocked, owner_name, key_id, expires_at)
SELECT 'CARD-0003', 100, 1, 'Blocked User', (SELECT id FROM keys WHERE name = 'Main Key' LIMIT 1), '2030-01-01T00:00:00Z'
WHERE NOT EXISTS (SELECT 1 FROM cards WHERE card_number = 'CARD-0003');

-- +goose Down
DELETE FROM cards WHERE card_number IN ('CARD-0001', 'CARD-0002', 'CARD-0003');
DELETE FROM terminals WHERE serial_number IN ('TERM-0001', 'TERM-0002');
DELETE FROM keys WHERE (name = 'Main Key' AND version = 'v1') OR (name = 'Backup Key' AND version = 'v1');
DELETE FROM users WHERE login IN ('admin', 'operator');
