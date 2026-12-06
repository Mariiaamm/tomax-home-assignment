-- 002: Sample data for local testing (MySQL 8)
-- Same data as db/migrations/002_seed_data.sql.
-- Dates are relative to when the container is first created.

INSERT INTO tenants (id, name, created_at) VALUES
    (1, 'Acme',    NOW() - INTERVAL 60 DAY),
    (2, 'Globex',  NOW() - INTERVAL 60 DAY),
    (3, 'Initech', NOW() - INTERVAL 5 DAY);

INSERT INTO users (id, tenant_id, email, first_name, last_name, role, created_at) VALUES
    -- Acme
    (1,  1, 'admin@acme.test',          'Ada',   'Admin',    'admin', NOW() - INTERVAL 30 DAY),
    (2,  1, 'dana.levi@acme.test',      'Dana',  'Levi',     'user',  NOW() - INTERVAL 20 DAY),
    (3,  1, 'Dana.Levi@acme.test',      'Dana',  'Levi',     'user',  NOW() - INTERVAL 2 DAY),
    (4,  1, 'omer.cohen@acme.test',     'Omer',  'Cohen',    'user',  NOW() - INTERVAL 2 DAY),
    (5,  1, 'olga.ivanova@acme.test',   'Olga',  'Ivanova',  'user',  NOW() - INTERVAL 2 DAY),
    (9,  1, 'avi.mizrahi@acme.test',    'Avi',   'Mizrahi',  'user',  NOW() - INTERVAL 2 DAY),
    (10, 1, 'avi.mizrahi@acme.test',    'Avi',   'Mizrahi',  'user',  NOW() - INTERVAL 2 DAY),
    -- Globex
    (6,  2, 'admin@globex.test',        'Gil',   'Admin',    'admin', NOW() - INTERVAL 25 DAY),
    (7,  2, 'noa.shapiro@partner.test', 'Noa',   'Shapiro',  'user',  NOW() - INTERVAL 15 DAY),
    (8,  2, 'maya.katz@globex.test',    'Maya',  'Katz',     'user',  NOW() - INTERVAL 10 DAY),
    (11, 2, 'yossi.ben@globex.test',    'Yossi', 'Ben-David','user',  NOW() - INTERVAL 3 DAY),
    (12, 2, 'lior.tal@globex.test',     'Lior',  'Tal',      'user',  NOW());
    -- Initech has no users yet.

INSERT INTO import_jobs (id, tenant_id, created_by, file_name, status, created_at) VALUES
    (1, 1, 1, 'acme_march.csv',      'completed',  NOW() - INTERVAL 20 DAY),
    (2, 1, 1, 'acme_new_hires.csv',  'completed',  NOW() - INTERVAL 2 DAY),
    (3, 1, 1, 'empty.csv',           'failed',     NOW() - INTERVAL 1 DAY),
    (4, 2, 6, 'globex_q1.csv',       'completed',  NOW() - INTERVAL 3 DAY),
    (5, 2, 6, 'globex_big.csv',      'processing', NOW());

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
    (1, 2,    'dana.levi@acme.test',      NOW() - INTERVAL 20 DAY),
    (1, 3,    'Dana.Levi@acme.test',      NOW() - INTERVAL 2 DAY),
    (1, 4,    'omer.cohen@acme.test',     NOW() - INTERVAL 2 DAY),
    (1, 5,    'olga.ivanova@acme.test',   NOW() - INTERVAL 2 DAY),
    (1, NULL, 'noa.shapiro@partner.test', NOW() - INTERVAL 2 DAY),
    (1, 9,    'avi.mizrahi@acme.test',    NOW() - INTERVAL 2 DAY),
    (1, 10,   'avi.mizrahi@acme.test',    NOW() - INTERVAL 2 DAY),
    (2, 11,   'yossi.ben@globex.test',    NOW() - INTERVAL 3 DAY),
    (2, 12,   'lior.tal@globex.test',     NOW());
