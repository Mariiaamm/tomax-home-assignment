-- 003: Index for email lookups during import (MySQL 8)
-- Same as db/migrations/003_index_users_email.sql.

CREATE INDEX idx_users_email ON users (email);
