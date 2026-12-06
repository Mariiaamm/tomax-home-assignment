const fs = require('node:fs');
const path = require('node:path');
const { DatabaseSync } = require('node:sqlite');

const DEFAULT_DB_PATH = path.join(__dirname, '..', 'db', 'qa_import.db');

function openDb(dbPath = process.env.DB_PATH || DEFAULT_DB_PATH) {
  if (!fs.existsSync(dbPath)) {
    throw new Error(`Database not found at ${dbPath}. Create it first: python db/migrate.py`);
  }
  return new DatabaseSync(dbPath);
}

module.exports = { openDb };
