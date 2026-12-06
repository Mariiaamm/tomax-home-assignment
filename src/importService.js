const { parse } = require('csv-parse/sync');
const { sendWelcomeEmail } = require('./mailer');

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const ROLES = ['admin', 'user'];

function summarize(rows) {
  return {
    total: rows.length,
    created: rows.filter((r) => r.status !== 'failed').length,
    skipped: rows.filter((r) => r.status === 'skipped').length,
    failed: rows.filter((r) => r.status === 'failed').length,
  };
}

function setJobStatus(db, jobId, status) {
  db.prepare('UPDATE import_jobs SET status = ? WHERE id = ?').run(status, jobId);
}

function failJob(db, jobId, message) {
  setJobStatus(db, jobId, 'failed');
  return { status: 400, body: { jobId, status: 'failed', error: message } };
}

function parseCsv(content) {
  return parse(content, {
    columns: (header) => header.map((h) => h.trim().toLowerCase()),
    skip_empty_lines: true,
    trim: true,
    bom: true,
  });
}

function validate(email, role) {
  if (!email) return 'Missing email';
  if (!EMAIL_RE.test(email)) return 'Invalid email format';
  if (!ROLES.includes(role)) return `Invalid role: ${role}`;
  return null;
}

function runImport(db, actor, fileName, content) {
  const jobId = Number(
    db.prepare(
      "INSERT INTO import_jobs (tenant_id, created_by, file_name, status) VALUES (?, ?, ?, 'processing')"
    ).run(actor.tenant_id, actor.id, fileName).lastInsertRowid
  );

  let records;
  try {
    records = parseCsv(content);
  } catch (err) {
    return failJob(db, jobId, `Could not parse CSV: ${err.message}`);
  }
  if (records.length === 0) return failJob(db, jobId, 'File has no data rows');
  if (!('email' in records[0])) return failJob(db, jobId, 'Missing required column: email');

  const findUser = db.prepare('SELECT id FROM users WHERE email = ?');
  const insertUser = db.prepare(
    'INSERT INTO users (tenant_id, email, first_name, last_name, role) VALUES (?, ?, ?, ?, ?)'
  );
  const insertRow = db.prepare(
    'INSERT INTO import_rows (job_id, row_num, email, status, error) VALUES (?, ?, ?, ?, ?)'
  );

  const rows = [];
  db.exec('BEGIN');
  try {
    records.forEach((record, index) => {
      const rowNum = index + 1;
      const email = record.email || null;
      const role = (record.role || 'user').toLowerCase();

      let status = 'created';
      let error = validate(email, role);
      if (error) {
        status = 'failed';
      } else if (findUser.get(email)) {
        status = 'skipped';
        error = 'Email already exists';
      } else {
        const userId = Number(
          insertUser.run(actor.tenant_id, email, record.first_name || null, record.last_name || null, role)
            .lastInsertRowid
        );
        sendWelcomeEmail(db, actor.tenant_id, userId, email);
      }

      insertRow.run(jobId, rowNum, email, status, error);
      rows.push({ rowNum, email, status, error });
    });
    setJobStatus(db, jobId, 'completed');
    db.exec('COMMIT');
  } catch (err) {
    db.exec('ROLLBACK');
    setJobStatus(db, jobId, 'failed');
    throw err;
  }

  return { status: 201, body: { jobId, status: 'completed', summary: summarize(rows), rows } };
}

function getImport(db, tenantId, jobId) {
  const job = db
    .prepare('SELECT id, file_name, status, created_by, created_at FROM import_jobs WHERE id = ? AND tenant_id = ?')
    .get(jobId, tenantId);
  if (!job) return null;

  const rows = db
    .prepare('SELECT row_num AS rowNum, email, status, error FROM import_rows WHERE job_id = ? ORDER BY row_num')
    .all(jobId);
  return { ...job, summary: summarize(rows), rows };
}

module.exports = { runImport, getImport };
