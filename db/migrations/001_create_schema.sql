-- 001: Bulk user import schema (SQLite)

CREATE TABLE tenants (
    id          INTEGER PRIMARY KEY,
    name        TEXT    NOT NULL UNIQUE,
    created_at  TEXT    NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE users (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    tenant_id   INTEGER NOT NULL REFERENCES tenants(id),
    email       TEXT    NOT NULL,
    first_name  TEXT,
    last_name   TEXT,
    role        TEXT    NOT NULL CHECK (role IN ('admin', 'user')),
    created_at  TEXT    NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX idx_users_tenant_email ON users (tenant_id, email);

CREATE TABLE import_jobs (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    tenant_id   INTEGER NOT NULL REFERENCES tenants(id),
    created_by  INTEGER NOT NULL REFERENCES users(id),
    file_name   TEXT    NOT NULL,
    status      TEXT    NOT NULL CHECK (status IN ('pending', 'processing', 'completed', 'failed')),
    created_at  TEXT    NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX idx_import_jobs_tenant ON import_jobs (tenant_id);

CREATE TABLE import_rows (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    job_id      INTEGER NOT NULL REFERENCES import_jobs(id),
    row_num     INTEGER NOT NULL,
    email       TEXT,
    status      TEXT    NOT NULL CHECK (status IN ('created', 'skipped', 'failed')),
    error       TEXT,
    UNIQUE (job_id, row_num)
);

CREATE INDEX idx_import_rows_job ON import_rows (job_id);

CREATE TABLE welcome_emails (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    tenant_id   INTEGER NOT NULL REFERENCES tenants(id),
    user_id     INTEGER REFERENCES users(id),
    to_email    TEXT    NOT NULL,
    sent_at     TEXT    NOT NULL DEFAULT (datetime('now'))
);
