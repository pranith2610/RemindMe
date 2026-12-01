const crypto = require('crypto');
const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const { createTestDb } = require('./helpers/testDb');
const { invokeApp } = require('./helpers/invokeApp');
const { createApp } = require('../src/app');

describe('Stage 6: Offline Sync, Conflict Resolution & User Isolation', () => {
  it('prevents duplicate records across retries, protects newer server data, and isolates users', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });

    const regA = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/register',
      body: { fullName: 'Sync A', email: 'synca@example.com', password: 'Password123!' },
    });
    const headersA = { Authorization: `Bearer ${regA.body.accessToken}` };

    const regB = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/register',
      body: { fullName: 'Sync B', email: 'syncb@example.com', password: 'Password123!' },
    });
    const headersB = { Authorization: `Bearer ${regB.body.accessToken}` };

    const missionId = crypto.randomUUID();
    const opCreate = crypto.randomUUID();
    const t0 = new Date(Date.now() - 10000).toISOString();
    const tNewer = new Date().toISOString();
    const tOlder = new Date(Date.now() - 60000).toISOString();

    // Device 1 pushes offline mission create
    const first = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/sync',
      headers: headersA,
      body: {
        deviceId: 'dev-1',
        operations: [
          {
            operationId: opCreate,
            entityType: 'mission',
            entityId: missionId,
            action: 'upsert',
            clientUpdatedAt: t0,
            payload: { name: 'Initial Name', reminderIntervalSeconds: 3600 },
          },
        ],
      },
    });
    assert.equal(first.status, 200);
    assert.deepEqual(first.body.appliedOperationIds, [opCreate]);

    // Network interruption retry with same operationId -> deduplicated
    const retry = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/sync',
      headers: headersA,
      body: {
        deviceId: 'dev-1',
        operations: [
          {
            operationId: opCreate,
            entityType: 'mission',
            entityId: missionId,
            action: 'upsert',
            clientUpdatedAt: t0,
            payload: { name: 'Initial Name', reminderIntervalSeconds: 3600 },
          },
        ],
      },
    });
    assert.equal(retry.status, 200);
    assert.deepEqual(retry.body.skippedDuplicateIds, [opCreate]);

    // Newer update from Device 2 wins
    const opUpdate = crypto.randomUUID();
    await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/sync',
      headers: headersA,
      body: {
        deviceId: 'dev-2',
        operations: [
          {
            operationId: opUpdate,
            entityType: 'mission',
            entityId: missionId,
            action: 'upsert',
            clientUpdatedAt: tNewer,
            payload: { name: 'Newer Server Name' },
          },
        ],
      },
    });

    // Older offline update from Device 3 must NOT overwrite newer data
    const opStale = crypto.randomUUID();
    const staleRes = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/sync',
      headers: headersA,
      body: {
        deviceId: 'dev-3',
        operations: [
          {
            operationId: opStale,
            entityType: 'mission',
            entityId: missionId,
            action: 'upsert',
            clientUpdatedAt: tOlder,
            payload: { name: 'Stale Offline Name' },
          },
        ],
      },
    });
    assert.equal(staleRes.body.conflicts.length, 1);
    assert.equal(staleRes.body.conflicts[0].resolution, 'server_wins');

    const getA = await invokeApp(app, {
      method: 'GET',
      url: `/api/v1/missions/${missionId}`,
      headers: headersA,
    });
    assert.equal(getA.body.mission.name, 'Newer Server Name');

    // User B cannot overwrite User A's mission via /sync
    const opCross = crypto.randomUUID();
    await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/sync',
      headers: headersB,
      body: {
        deviceId: 'dev-b',
        operations: [
          {
            operationId: opCross,
            entityType: 'mission',
            entityId: missionId,
            action: 'upsert',
            clientUpdatedAt: new Date(Date.now() + 60000).toISOString(),
            payload: { name: 'Hacked Name' },
          },
        ],
      },
    });

    const verifyA = await invokeApp(app, {
      method: 'GET',
      url: `/api/v1/missions/${missionId}`,
      headers: headersA,
    });
    assert.equal(verifyA.body.mission.name, 'Newer Server Name');

    await pool.end();
  });
});
