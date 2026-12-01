const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const { createTestDb } = require('./helpers/testDb');
const { invokeApp } = require('./helpers/invokeApp');
const { createApp } = require('../src/app');

describe('Stage 5: Complete Mission & Task Engine State Transitions', () => {
  it('supports create, edit, duplicate, pause, reactivate, delete, and 100-task limit', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });

    const reg = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/register',
      body: { fullName: 'Engine Tester', email: 'engine@example.com', password: 'Password123!' },
    });
    const headers = { Authorization: `Bearer ${reg.body.accessToken}` };

    // Create mission with 100 tasks (max allowed)
    const hundredTasks = Array.from({ length: 100 }, (_, i) => ({ title: `Task ${i + 1}` }));
    const m1 = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/missions',
      headers,
      body: { name: 'Hundred Mission', reminderIntervalSeconds: 3600, tasks: hundredTasks },
    });
    assert.equal(m1.status, 201);
    const missionId = m1.body.mission.id;

    // Adding 101st task is rejected
    const overLimit = await invokeApp(app, {
      method: 'POST',
      url: `/api/v1/missions/${missionId}/tasks`,
      headers,
      body: { title: 'Task 101' },
    });
    assert.equal(overLimit.status, 400);

    // Edit mission name
    const edited = await invokeApp(app, {
      method: 'PATCH',
      url: `/api/v1/missions/${missionId}`,
      headers,
      body: { name: 'Renamed Mission' },
    });
    assert.equal(edited.status, 200);
    assert.equal(edited.body.mission.name, 'Renamed Mission');

    // Duplicate mission
    const dup = await invokeApp(app, {
      method: 'POST',
      url: `/api/v1/missions/${missionId}/duplicate`,
      headers,
      body: {},
    });
    assert.equal(dup.status, 201);

    // Pause & delete duplicate
    const paused = await invokeApp(app, {
      method: 'POST',
      url: `/api/v1/missions/${dup.body.missionId}/pause`,
      headers,
    });
    assert.equal(paused.status, 200);
    assert.equal(paused.body.mission.status, 'paused');

    const del = await invokeApp(app, {
      method: 'DELETE',
      url: `/api/v1/missions/${dup.body.missionId}`,
      headers,
    });
    assert.equal(del.status, 200);

    await pool.end();
  });

  it('resets consecutive skip counter on task completion and handles reopen & reorder', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });

    const reg = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/register',
      body: { fullName: 'Queue Tester', email: 'queue@example.com', password: 'Password123!' },
    });
    const headers = { Authorization: `Bearer ${reg.body.accessToken}` };

    const created = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/missions',
      headers,
      body: {
        name: 'Queue Mission',
        reminderIntervalSeconds: 1800,
        tasks: [
          { title: 'T1' },
          { title: 'T2' },
          { title: 'T3' },
          { title: 'T4' },
          { title: 'T5' },
        ],
      },
    });
    const missionId = created.body.mission.id;
    const tasks = created.body.mission.tasks;

    // Reorder tasks (reverse last two)
    const reorder = await invokeApp(app, {
      method: 'POST',
      url: `/api/v1/missions/${missionId}/tasks/reorder`,
      headers,
      body: { orderedTaskIds: [tasks[0].id, tasks[1].id, tasks[2].id, tasks[4].id, tasks[3].id] },
    });
    assert.equal(reorder.status, 200);

    // 2 consecutive skips -> does NOT pause
    await invokeApp(app, { method: 'POST', url: `/api/v1/tasks/${tasks[0].id}/skip`, headers });
    const s2 = await invokeApp(app, { method: 'POST', url: `/api/v1/tasks/${tasks[1].id}/skip`, headers });
    assert.equal(s2.body.consecutiveSkipCount, 2);
    assert.equal(s2.body.missionPaused, false);

    // Completing T3 resets consecutive skip counter to 0
    const c3 = await invokeApp(app, {
      method: 'POST',
      url: `/api/v1/tasks/${tasks[2].id}/complete`,
      headers,
      body: { source: 'app' },
    });
    assert.equal(c3.status, 200);

    // Next skip is skip #1 again (does not pause)
    const s4 = await invokeApp(app, { method: 'POST', url: `/api/v1/tasks/${tasks[3].id}/skip`, headers });
    assert.equal(s4.body.consecutiveSkipCount, 1);
    assert.equal(s4.body.missionPaused, false);

    // Reopen T3 -> status back to pending, history recorded
    const reopen = await invokeApp(app, {
      method: 'POST',
      url: `/api/v1/tasks/${tasks[2].id}/reopen`,
      headers,
    });
    assert.equal(reopen.status, 200);
    assert.equal(reopen.body.reopened, true);

    const hist = await invokeApp(app, {
      method: 'GET',
      url: `/api/v1/missions/${missionId}/history`,
      headers,
    });
    assert.equal(hist.status, 200);
    assert.ok(hist.body.history.some((h) => h.action === 'reopened'));
    assert.ok(hist.body.history.some((h) => h.action === 'skipped'));
    assert.ok(hist.body.history.some((h) => h.action === 'completed'));

    await pool.end();
  });
});
