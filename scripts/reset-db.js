// Reset the database to the seed data: drop every table, then re-apply
// db/migrations/*.sql in filename order.
//
//   npm run db:reset
//
// The file itself is kept, so this works while the server or sqlite-web
// still has it open. Uses DB_PATH if set, like the server.

const fs = require('node:fs');
const path = require('node:path');
const { DatabaseSync } = require('node:sqlite');

const ROOT = path.join(__dirname, '..');
const MIGRATIONS_DIR = path.join(ROOT, 'db', 'migrations');
const dbPath = process.env.DB_PATH || path.join(ROOT, 'db', 'qa_import.db');

const db = new DatabaseSync(dbPath);

try {
  db.exec('PRAGMA foreign_keys = OFF');

  const tables = db
    .prepare("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'")
    .all()
    .map((t) => t.name);

  db.exec('BEGIN');
  for (const name of tables) db.exec(`DROP TABLE "${name}"`);
  const hasSequence = db.prepare("SELECT 1 FROM sqlite_master WHERE name = 'sqlite_sequence'").get();
  if (hasSequence) db.exec('DELETE FROM sqlite_sequence');
  db.exec('COMMIT');

  db.exec('PRAGMA foreign_keys = ON');
  db.exec(`CREATE TABLE schema_migrations (
             version    TEXT PRIMARY KEY,
             applied_at TEXT NOT NULL DEFAULT (datetime('now'))
           )`);

  const files = fs.readdirSync(MIGRATIONS_DIR).filter((f) => f.endsWith('.sql')).sort();
  for (const file of files) {
    db.exec('BEGIN');
    try {
      db.exec(fs.readFileSync(path.join(MIGRATIONS_DIR, file), 'utf8'));
      db.prepare('INSERT INTO schema_migrations (version) VALUES (?)').run(path.parse(file).name);
      db.exec('COMMIT');
    } catch (err) {
      db.exec('ROLLBACK');
      throw new Error(`Migration ${file} failed: ${err.message}`);
    }
  }

  console.log(`Reset ${dbPath}`);
  console.log(`Applied: ${files.join(', ')}\n`);
  for (const table of ['tenants', 'users', 'import_jobs', 'import_rows', 'welcome_emails']) {
    const { n } = db.prepare(`SELECT COUNT(*) AS n FROM ${table}`).get();
    console.log(`  ${table.padEnd(15)} ${n} rows`);
  }
} catch (err) {
  if (db.isTransaction) db.exec('ROLLBACK');
  console.error(err.message);
  process.exitCode = 1;
} finally {
  db.close();
}
