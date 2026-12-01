const config = require('./config/env');
const { createPool } = require('./db/pool');
const { runMigrations } = require('./db/migrate');
const { createApp } = require('./app');

async function start() {
  const pool = createPool();
  await runMigrations(pool);
  const app = createApp({ db: pool });

  app.listen(config.port, () => {
    console.log(`RemindMe API listening on port ${config.port}`);
  });
}

start().catch((err) => {
  console.error('Failed to start RemindMe API:', err);
  process.exit(1);
});
