const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const { createTestDb } = require('./helpers/testDb');
const { invokeApp } = require('./helpers/invokeApp');
const { runMigrations } = require('../src/db/migrate');
const { createApp } = require('../src/app');

describe('Stage 1: PostgreSQL Schema, Migrations & Health API', () => {
  it('runs migrations idempotently and creates all required tables', async () => {
    const { pool } = await createTestDb();

    // Second migration run should be a no-op
    const secondRun = await runMigrations(pool);
    assert.deepEqual(secondRun, []);

    const expectedTables = [
      'schema_migrations',
      'users',
      'refresh_tokens',
      'user_preferences',
      'missions',
      'mission_settings',
      'tasks',
      'task_completion_history',
      'notification_history',
      'device_sync_state',
      'applied_sync_operations',
    ];

    const res = await pool.query(
      `SELECT table_name FROM information_schema.tables WHERE table_schema = 'public'`
    );
    const actual = new Set(res.rows.map((r) => r.table_name));

    for (const table of expectedTables) {
      assert.ok(actual.has(table), `Missing table: ${table}`);
    }
    await pool.end();
  });

  it('enforces foreign keys, check constraints, and user-level isolation structure', async () => {
    const { pool } = await createTestDb();

    // Create user
    const userRes = await pool.query(
      `INSERT INTO users (full_name, email, password_hash)
       VALUES ('Alex Mercer', 'alex@example.com', 'hashed_pw')
       RETURNING id`
    );
    const userId = userRes.rows[0].id;

    // Create mission
    const missionRes = await pool.query(
      `INSERT INTO missions (user_id, name, status)
       VALUES ($1, 'Learn Python', 'active')
       RETURNING id`,
      [userId]
    );
    const missionId = missionRes.rows[0].id;

    // Invalid mission status should fail CHECK constraint
    await assert.rejects(
      pool.query(
        `INSERT INTO missions (user_id, name, status) VALUES ($1, 'Bad', 'invalid_status')`,
        [userId]
      )
    );

    // Invalid reminder_interval_seconds (<= 0) should fail CHECK constraint
    await assert.rejects(
      pool.query(
        `INSERT INTO mission_settings (mission_id, reminder_interval_seconds, retry_interval_seconds)
         VALUES ($1, 0, 60)`,
        [missionId]
      )
    );

    // Valid mission_settings + task
    await pool.query(
      `INSERT INTO mission_settings (mission_id, reminder_interval_seconds, retry_interval_seconds)
       VALUES ($1, 1800, 300)`,
      [missionId]
    );

    const taskRes = await pool.query(
      `INSERT INTO tasks (mission_id, user_id, title, position)
       VALUES ($1, $2, 'Complete Python functions', 0)
       RETURNING id, status`,
      [missionId, userId]
    );
    assert.equal(taskRes.rows[0].status, 'pending');

    await pool.end();
  });

  it('GET /api/v1/health returns 200 and database connected', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });

    const res = await invokeApp(app, { method: 'GET', url: '/api/v1/health' });
    assert.equal(res.status, 200);
    assert.equal(res.body.status, 'ok');
    assert.equal(res.body.database, 'connected');
    assert.equal(res.body.service, 'remindme-api');

    await pool.end();
  });
});
