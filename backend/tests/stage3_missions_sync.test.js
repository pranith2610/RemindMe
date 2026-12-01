const crypto = require('crypto');
const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const { createTestDb } = require('./helpers/testDb');
const { invokeApp } = require('./helpers/invokeApp');
const { createApp } = require('../src/app');

async function registerUser(app, email, name = 'Test User') {
  const res = await invokeApp(app, {
    method: 'POST',
    url: '/api/v1/auth/register',
    body: { fullName: name, email, password: 'Password123!' },
  });
  assert.equal(res.status, 201);
  return res.body;
}

describe('Stage 3: Missions, Tasks, Subtasks, User Isolation & Sync API', () => {
  it('enforces 3 active mission limit with pause_oldest and delete_mission overflow actions', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });
    const auth = await registerUser(app, 'limit@example.com');
    const headers = { Authorization: `Bearer ${auth.accessToken}` };

    const createdIds = [];
    for (let i = 1; i <= 3; i++) {
      const res = await invokeApp(app, {
        method: 'POST',
        url: '/api/v1/missions',
        headers,
        body: { name: `Mission ${i}`, reminderIntervalSeconds: 3600 },
      });
      assert.equal(res.status, 201);
      createdIds.push(res.body.mission.id);
    }

    // 4th active mission without overflowAction returns 409 with oldestActiveMission
    const blocked = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/missions',
      headers,
      body: { name: 'Mission 4', reminderIntervalSeconds: 3600 },
    });
    assert.equal(blocked.status, 409);
    assert.equal(blocked.body.error, 'ACTIVE_MISSION_LIMIT_REACHED');
    assert.equal(blocked.body.details.oldestActiveMission.id, createdIds[0]);

    // 4th mission with pause_oldest automatically pauses Mission 1
    const pauseOldest = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/missions',
      headers,
      body: {
        name: 'Mission 4',
        reminderIntervalSeconds: 3600,
        overflowAction: 'pause_oldest',
      },
    });
    assert.equal(pauseOldest.status, 201);
    assert.equal(pauseOldest.body.overflow.pausedMissionId, createdIds[0]);

    const m1 = await invokeApp(app, {
      method: 'GET',
      url: `/api/v1/missions/${createdIds[0]}`,
      headers,
    });
    assert.equal(m1.body.mission.status, 'paused');

    // 5th mission with delete_mission deletes Mission 2
    const delMission = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/missions',
      headers,
      body: {
        name: 'Mission 5',
        reminderIntervalSeconds: 3600,
        overflowAction: 'delete_mission',
        replaceMissionId: createdIds[1],
      },
    });
    assert.equal(delMission.status, 201);
    assert.equal(delMission.body.overflow.deletedMissionId, createdIds[1]);

    await pool.end();
  });

  it('enforces subtasks setting toggle and max 5 subtasks per mission', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });
    const auth = await registerUser(app, 'subtasks@example.com');
    const headers = { Authorization: `Bearer ${auth.accessToken}` };

    // Disabled by default -> 403
    const denied = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/missions',
      headers,
      body: {
        name: 'With Subtasks',
        reminderIntervalSeconds: 1800,
        tasks: [{ title: 'Parent', subtasks: [{ title: 'Sub 1' }] }],
      },
    });
    assert.equal(denied.status, 403);

    // Enable subtasks in preferences
    await invokeApp(app, {
      method: 'PATCH',
      url: '/api/v1/preferences',
      headers,
      body: { subtasksEnabled: true },
    });

    // 6 subtasks across mission -> rejected (max 5)
    const tooMany = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/missions',
      headers,
      body: {
        name: 'Too Many Subtasks',
        reminderIntervalSeconds: 1800,
        tasks: [
          {
            title: 'Parent 1',
            subtasks: [
              { title: 'S1' },
              { title: 'S2' },
              { title: 'S3' },
              { title: 'S4' },
              { title: 'S5' },
              { title: 'S6' },
            ],
          },
        ],
      },
    });
    assert.equal(tooMany.status, 400);

    // 5 subtasks allowed
    const allowed = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/missions',
      headers,
      body: {
        name: 'Valid Subtasks',
        reminderIntervalSeconds: 1800,
        tasks: [
          {
            title: 'Parent 1',
            subtasks: [{ title: 'S1' }, { title: 'S2' }, { title: 'S3' }],
          },
          {
            title: 'Parent 2',
            subtasks: [{ title: 'S4' }, { title: 'S5' }],
          },
        ],
      },
    });
    assert.equal(allowed.status, 201);
    assert.equal(allowed.body.mission.tasks.length, 7);

    await pool.end();
  });

  it('handles sequential task completion, 3 consecutive skips, 3 consecutive NOs, and isolation', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });
    const userA = await registerUser(app, 'usera@example.com', 'User A');
    const userB = await registerUser(app, 'userb@example.com', 'User B');
    const headersA = { Authorization: `Bearer ${userA.accessToken}` };
    const headersB = { Authorization: `Bearer ${userB.accessToken}` };

    const created = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/missions',
      headers: headersA,
      body: {
        name: 'Learn Python',
        reminderIntervalSeconds: 3600,
        retryIntervalSeconds: 600,
        tasks: [
          { title: 'Task 1' },
          { title: 'Task 2' },
          { title: 'Task 3' },
          { title: 'Task 4' },
        ],
      },
    });
    const missionId = created.body.mission.id;
    const tasks = created.body.mission.tasks;

    // User B cannot access User A's mission
    const crossGet = await invokeApp(app, {
      method: 'GET',
      url: `/api/v1/missions/${missionId}`,
      headers: headersB,
    });
    assert.equal(crossGet.status, 404);

    // 3 consecutive skips pause mission, and skipped tasks are never marked completed
    for (let i = 0; i < 3; i++) {
      const skipRes = await invokeApp(app, {
        method: 'POST',
        url: `/api/v1/tasks/${tasks[i].id}/skip`,
        headers: headersA,
      });
      assert.equal(skipRes.status, 200);
      assert.equal(skipRes.body.missionPaused, i === 2);
    }

    const afterSkips = await invokeApp(app, {
      method: 'GET',
      url: `/api/v1/missions/${missionId}`,
      headers: headersA,
    });
    assert.equal(afterSkips.body.mission.status, 'paused');
    assert.equal(afterSkips.body.mission.tasks[0].status, 'skipped');

    // Reactivate mission
    const reactivated = await invokeApp(app, {
      method: 'POST',
      url: `/api/v1/missions/${missionId}/reactivate`,
      headers: headersA,
      body: {},
    });
    assert.equal(reactivated.status, 200);

    // 3 consecutive NOs on Task 4 pause mission
    for (let i = 0; i < 3; i++) {
      const noRes = await invokeApp(app, {
        method: 'POST',
        url: `/api/v1/tasks/${tasks[3].id}/no`,
        headers: headersA,
      });
      assert.equal(noRes.status, 200);
      assert.equal(noRes.body.missionPaused, i === 2);
    }

    // Complete Task 4 -> mission completed (all non-pending tasks finished)
    const comp = await invokeApp(app, {
      method: 'POST',
      url: `/api/v1/tasks/${tasks[3].id}/complete`,
      headers: headersA,
      body: { source: 'notification_yes' },
    });
    assert.equal(comp.status, 200);
    assert.equal(comp.body.missionCompleted, true);

    await pool.end();
  });

  it('syncs offline operations idempotently and resolves conflicts safely', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });
    const auth = await registerUser(app, 'sync@example.com');
    const headers = { Authorization: `Bearer ${auth.accessToken}` };

    const missionId = crypto.randomUUID();
    const taskId = crypto.randomUUID();
    const op1 = crypto.randomUUID();
    const op2 = crypto.randomUUID();
    const ts = new Date().toISOString();

    const sync1 = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/sync',
      headers,
      body: {
        deviceId: 'android-1',
        operations: [
          {
            operationId: op1,
            entityType: 'mission',
            entityId: missionId,
            action: 'upsert',
            clientUpdatedAt: ts,
            payload: { name: 'Offline Mission', reminderIntervalSeconds: 1800 },
          },
          {
            operationId: op2,
            entityType: 'task',
            entityId: taskId,
            action: 'upsert',
            clientUpdatedAt: ts,
            payload: { missionId, title: 'Offline Task', position: 0 },
          },
        ],
      },
    });
    assert.equal(sync1.status, 200);
    assert.deepEqual(sync1.body.appliedOperationIds, [op1, op2]);
    assert.equal(sync1.body.changes.missions.length, 1);
    assert.equal(sync1.body.changes.tasks.length, 1);

    // Replaying the same operationIds does not duplicate
    const syncReplay = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/sync',
      headers,
      body: {
        deviceId: 'android-1',
        lastSyncedAt: sync1.body.syncedAt,
        operations: [
          {
            operationId: op1,
            entityType: 'mission',
            entityId: missionId,
            action: 'upsert',
            clientUpdatedAt: ts,
            payload: { name: 'Offline Mission', reminderIntervalSeconds: 1800 },
          },
        ],
      },
    });
    assert.equal(syncReplay.status, 200);
    assert.deepEqual(syncReplay.body.skippedDuplicateIds, [op1]);
    assert.equal(syncReplay.body.appliedOperationIds.length, 0);

    // Stale client timestamp triggers server_wins conflict
    const staleOp = crypto.randomUUID();
    const staleSync = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/sync',
      headers,
      body: {
        deviceId: 'android-2',
        operations: [
          {
            operationId: staleOp,
            entityType: 'mission',
            entityId: missionId,
            action: 'upsert',
            clientUpdatedAt: new Date(Date.now() - 60000).toISOString(),
            payload: { name: 'Stale Name' },
          },
        ],
      },
    });
    assert.equal(staleSync.status, 200);
    assert.equal(staleSync.body.conflicts.length, 1);
    assert.equal(staleSync.body.conflicts[0].resolution, 'server_wins');

    await pool.end();
  });
});
