const fs = require('fs');
const path = require('path');
const { createPool } = require('./pool');

const MIGRATIONS_DIR = path.join(__dirname, 'migrations');

async function runMigrations(db) {
  const files = fs
    .readdirSync(MIGRATIONS_DIR)
    .filter((f) => f.endsWith('.sql'))
    .sort();

  const existsRes = await db.query(
    `SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'schema_migrations'`
  );
  if (existsRes.rows.length === 0) {
    await db.query(`
      CREATE TABLE schema_migrations (
        version VARCHAR(64) PRIMARY KEY,
        applied_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
      );
    `);
  }

  const appliedResult = await db.query('SELECT version FROM schema_migrations');
  const applied = new Set(appliedResult.rows.map((r) => r.version));

  const newlyApplied = [];
  for (const file of files) {
    if (applied.has(file)) continue;
    const sql = fs.readFileSync(path.join(MIGRATIONS_DIR, file), 'utf8');
    await db.query('BEGIN');
    try {
      await db.query(sql);
      await db.query('INSERT INTO schema_migrations (version) VALUES ($1)', [file]);
      await db.query('COMMIT');
      newlyApplied.push(file);
    } catch (err) {
      await db.query('ROLLBACK');
      throw err;
    }
  }

  return newlyApplied;
}

if (require.main === module) {
  const pool = createPool();
  runMigrations(pool)
    .then((applied) => {
      console.log('Migrations complete:', applied.length ? applied : 'up to date');
      return pool.end();
    })
    .catch((err) => {
      console.error('Migration failed:', err);
      process.exit(1);
    });
}

module.exports = { runMigrations };
