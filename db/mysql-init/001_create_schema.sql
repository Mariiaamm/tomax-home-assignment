-- 001: Bulk user import schema (MySQL 8)
-- Runs automatically the first time the qa-import-mysql container starts.
-- email uses a case-sensitive collation so 'Dana@x' and 'dana@x' are different
-- values, the same as in the SQLite version.

CREATE TABLE tenants (
    id          INT          NOT NULL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE users (
    id          INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
    tenant_id   INT          NOT NULL,
    email       VARCHAR(255) COLLATE utf8mb4_bin NOT NULL,
    first_name  VARCHAR(100),
    last_name   VARCHAR(100),
    role        VARCHAR(20)  NOT NULL,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_users_role CHECK (role IN ('admin', 'user')),
    CONSTRAINT fk_users_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id),
    INDEX idx_users_tenant_email (tenant_id, email)
);

CREATE TABLE import_jobs (
    id          INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
    tenant_id   INT          NOT NULL,
    created_by  INT          NOT NULL,
    file_name   VARCHAR(255) NOT NULL,
    status      VARCHAR(20)  NOT NULL,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_import_jobs_status CHECK (status IN ('pending', 'processing', 'completed', 'failed')),
    CONSTRAINT fk_import_jobs_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id),
    CONSTRAINT fk_import_jobs_user   FOREIGN KEY (created_by) REFERENCES users (id),
    INDEX idx_import_jobs_tenant (tenant_id)
);

CREATE TABLE import_rows (
    id          INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
    job_id      INT          NOT NULL,
    row_num     INT          NOT NULL,
    email       VARCHAR(255) COLLATE utf8mb4_bin,
    status      VARCHAR(20)  NOT NULL,
    error       VARCHAR(500),
    CONSTRAINT chk_import_rows_status CHECK (status IN ('created', 'skipped', 'failed')),
    CONSTRAINT fk_import_rows_job FOREIGN KEY (job_id) REFERENCES import_jobs (id),
    CONSTRAINT uq_import_rows_job_row UNIQUE (job_id, row_num),
    INDEX idx_import_rows_job (job_id)
);

CREATE TABLE welcome_emails (
    id          INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
    tenant_id   INT          NOT NULL,
    user_id     INT,
    to_email    VARCHAR(255) COLLATE utf8mb4_bin NOT NULL,
    sent_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_welcome_emails_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id),
    CONSTRAINT fk_welcome_emails_user   FOREIGN KEY (user_id) REFERENCES users (id)
);
