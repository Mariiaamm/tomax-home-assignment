-- 003: Index for email lookups during import

CREATE INDEX idx_users_email ON users (email);
