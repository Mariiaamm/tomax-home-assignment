// Stand-in for real authentication: the caller says who they are in the
// X-User-Id header. The user's tenant and role come from the database.

function requireUser(db) {
  const findUser = db.prepare('SELECT id, tenant_id, email, role FROM users WHERE id = ?');

  return (req, res, next) => {
    const id = Number(req.get('X-User-Id'));
    if (!Number.isInteger(id) || id <= 0) {
      return res.status(401).json({ error: 'Missing or invalid X-User-Id header' });
    }
    const user = findUser.get(id);
    if (!user) {
      return res.status(401).json({ error: 'Unknown user' });
    }
    req.user = user;
    next();
  };
}

function requireAdmin(req, res, next) {
  if (req.user.role !== 'admin') {
    return res.status(403).json({ error: 'Only admins can import users' });
  }
  next();
}

module.exports = { requireUser, requireAdmin };
