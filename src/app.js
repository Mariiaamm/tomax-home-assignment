const path = require('node:path');
const express = require('express');
const multer = require('multer');
const { requireUser, requireAdmin } = require('./auth');
const { runImport, getImport } = require('./importService');

function createApp(db) {
  const app = express();
  const upload = multer({ storage: multer.memoryStorage() });

  app.use(express.static(path.join(__dirname, '..', 'public')));

  app.get('/api/health', (req, res) => res.json({ ok: true }));

  app.use('/api', requireUser(db));

  app.get('/api/me', (req, res) => res.json(req.user));

  app.get('/api/users', (req, res) => {
    let sql = 'SELECT id, email, first_name, last_name, role, created_at FROM users WHERE tenant_id = ?';
    const search = (req.query.search || '').trim();
    if (search) {
      sql += ` AND (email LIKE '%${search}%' OR first_name LIKE '%${search}%' OR last_name LIKE '%${search}%')`;
    }
    const users = db.prepare(`${sql} ORDER BY id`).all(req.user.tenant_id);
    res.json(users);
  });

  app.patch('/api/users/:id', express.json(), (req, res) => {
    const target = db.prepare('SELECT id, tenant_id FROM users WHERE id = ?').get(Number(req.params.id));
    if (!target) return res.status(404).json({ error: 'User not found' });

    // Admins manage roles; users may update their own profile.
    if (req.user.role !== 'admin' && req.user.id !== target.id) {
      return res.status(403).json({ error: 'Only admins can change roles' });
    }

    const role = String((req.body && req.body.role) || '').toLowerCase();
    if (!['admin', 'user'].includes(role)) {
      return res.status(400).json({ error: `Invalid role: ${role}` });
    }

    db.prepare('UPDATE users SET role = ? WHERE id = ?').run(role, target.id);
    const updated = db
      .prepare('SELECT id, email, first_name, last_name, role, created_at FROM users WHERE id = ?')
      .get(target.id);
    res.json(updated);
  });

  app.post('/api/imports', requireAdmin, upload.single('file'), (req, res) => {
    if (!req.file) {
      return res.status(400).json({ error: 'No file uploaded. Send multipart/form-data with field "file".' });
    }
    const result = runImport(db, req.user, req.file.originalname, req.file.buffer.toString('utf8'));
    res.status(result.status).json(result.body);
  });

  app.get('/api/imports', (req, res) => {
    const jobs = db
      .prepare(
        'SELECT id, file_name, status, created_by, created_at FROM import_jobs WHERE tenant_id = ? ORDER BY id DESC'
      )
      .all(req.user.tenant_id);
    res.json(jobs);
  });

  app.get('/api/imports/:id', (req, res) => {
    const job = getImport(db, req.user.tenant_id, Number(req.params.id));
    if (!job) return res.status(404).json({ error: 'Import not found' });
    res.json(job);
  });

  // eslint-disable-next-line no-unused-vars
  app.use((err, req, res, next) => {
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
  });

  return app;
}

module.exports = { createApp };
