-- 002: Sample data for local testing
-- Dates are relative to "now", so "last 7 days" queries always return results.

INSERT INTO tenants (id, name, created_at) VALUES
    (1, 'Acme',    datetime('now', '-60 days')),
    (2, 'Globex',  datetime('now', '-60 days')),
    (3, 'Initech', datetime('now', '-5 days'));

INSERT INTO users (id, tenant_id, email, first_name, last_name, role, created_at) VALUES
    -- Acme
    (1,  1, 'admin@acme.test',          'Ada',   'Admin',    'admin', datetime('now', '-30 days')),
    (2,  1, 'dana.levi@acme.test',      'Dana',  'Levi',     'user',  datetime('now', '-20 days')),
    (3,  1, 'Dana.Levi@acme.test',      'Dana',  'Levi',     'user',  datetime('now', '-2 days')),
    (4,  1, 'omer.cohen@acme.test',     'Omer',  'Cohen',    'user',  datetime('now', '-2 days')),
    (5,  1, 'olga.ivanova@acme.test',   'Olga',  'Ivanova',  'user',  datetime('now', '-2 days')),
    (9,  1, 'avi.mizrahi@acme.test',    'Avi',   'Mizrahi',  'user',  datetime('now', '-2 days')),
    (10, 1, 'avi.mizrahi@acme.test',    'Avi',   'Mizrahi',  'user',  datetime('now', '-2 days')),
    -- Globex
    (6,  2, 'admin@globex.test',        'Gil',   'Admin',    'admin', datetime('now', '-25 days')),
    (7,  2, 'noa.shapiro@partner.test', 'Noa',   'Shapiro',  'user',  datetime('now', '-15 days')),
    (8,  2, 'maya.katz@globex.test',    'Maya',  'Katz',     'user',  datetime('now', '-10 days')),
    (11, 2, 'yossi.ben@globex.test',    'Yossi', 'Ben-David','user',  datetime('now', '-3 days')),
    (12, 2, 'lior.tal@globex.test',     'Lior',  'Tal',      'user',  datetime('now'));
    -- Initech has no users yet.

INSERT INTO import_jobs (id, tenant_id, created_by, file_name, status, created_at) VALUES
    (1, 1, 1, 'acme_march.csv',      'completed',  datetime('now', '-20 days')),
    (2, 1, 1, 'acme_new_hires.csv',  'completed',  datetime('now', '-2 days')),
    (3, 1, 1, 'empty.csv',           'failed',     datetime('now', '-1 days')),
    (4, 2, 6, 'globex_q1.csv',       'completed',  datetime('now', '-3 days')),
    (5, 2, 6, 'globex_big.csv',      'processing', datetime('now'));

INSERT INTO import_rows (job_id, row_num, email, status, error) VALUES
    -- Job 1 (Acme)
    (1, 1, 'dana.levi@acme.test',      'created', NULL),
    -- Job 2 (Acme)
    (2, 1, 'Dana.Levi@acme.test',      'created', NULL),
    (2, 2, 'omer.cohen@acme.test',     'created', NULL),
    (2, 3, 'olga.ivanova@acme.test',   'created', NULL),
    (2, 4, 'noa.shapiro@partner.test', 'skipped', 'Email already exists'),
    (2, 5, 'avi.mizrahi@acme.test',    'created', NULL),
    (2, 6, 'avi.mizrahi@acme.test',    'created', NULL),
    (2, 7, 'not-an-email',             'failed',  'Invalid email format'),
    (2, 8, 'ron.peretz@acme.test',     'failed',  'Invalid role: manager'),
    (2, 9, NULL,                       'failed',  'Missing email'),
    -- Job 3 (Acme): no rows
    -- Job 4 (Globex)
    (4, 1, 'yossi.ben@globex.test',    'created', NULL),
    (4, 2, 'maya.katz@globex.test',    'skipped', 'Email already exists'),
    -- Job 5 (Globex): still running
    (5, 1, 'lior.tal@globex.test',     'created', NULL);

INSERT INTO welcome_emails (tenant_id, user_id, to_email, sent_at) VALUES
    (1, 2,    'dana.levi@acme.test',      datetime('now', '-20 days')),
    (1, 3,    'Dana.Levi@acme.test',      datetime('now', '-2 days')),
    (1, 4,    'omer.cohen@acme.test',     datetime('now', '-2 days')),
    (1, 5,    'olga.ivanova@acme.test',   datetime('now', '-2 days')),
    (1, NULL, 'noa.shapiro@partner.test', datetime('now', '-2 days')),
    (1, 9,    'avi.mizrahi@acme.test',    datetime('now', '-2 days')),
    (1, 10,   'avi.mizrahi@acme.test',    datetime('now', '-2 days')),
    (2, 11,   'yossi.ben@globex.test',    datetime('now', '-3 days')),
    (2, 12,   'lior.tal@globex.test',     datetime('now'));
