const { openDb } = require('./db');
const { createApp } = require('./app');

const port = Number(process.env.PORT) || 3000;

let db;
try {
  db = openDb();
} catch (err) {
  console.error(err.message);
  process.exit(1);
}

createApp(db).listen(port, () => {
  console.log(`Bulk user import running at http://localhost:${port}`);
});
