const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const { createTestDb } = require('./helpers/testDb');
const { invokeApp } = require('./helpers/invokeApp');
const { createApp } = require('../src/app');

describe('Stage 4: Profile, Dedicated Reminder Settings & Completion History APIs', () => {
  it('updates user profile, manages dedicated reminder settings, and isolates completion history', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });

    const regA = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/register',
      body: {
        fullName: 'User One',
        email: 'one@example.com',
        password: 'Password123!',
      },
    });
    const headersA = { Authorization: `Bearer ${regA.body.accessToken}` };

    const regB = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/register',
      body: {
        fullName: 'User Two',
        email: 'two@example.com',
        password: 'Password123!',
      },
    });
    const headersB = { Authorization: `Bearer ${regB.body.accessToken}` };

    // Update profile
    const patchProfile = await invokeApp(app, {
      method: 'PATCH',
      url: '/api/v1/auth/me',
      headers: headersA,
      body: { fullName: 'User One Updated' },
    });
    assert.equal(patchProfile.status, 200);
    assert.equal(patchProfile.body.user.fullName, 'User One Updated');

    // Create mission & check dedicated settings endpoint
    const missionRes = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/missions',
      headers: headersA,
      body: {
        name: 'Read Book',
        reminderIntervalSeconds: 7200,
        retryIntervalSeconds: 1800,
        tasks: [{ title: 'Chapter 1' }, { title: 'Chapter 2' }],
      },
    });
    const missionId = missionRes.body.mission.id;
    const taskId = missionRes.body.mission.tasks[0].id;

    const getSettings = await invokeApp(app, {
      method: 'GET',
      url: `/api/v1/missions/${missionId}/settings`,
      headers: headersA,
    });
    assert.equal(getSettings.status, 200);
    assert.equal(getSettings.body.settings.reminderIntervalSeconds, 7200);

    const patchSettings = await invokeApp(app, {
      method: 'PATCH',
      url: `/api/v1/missions/${missionId}/settings`,
      headers: headersA,
      body: { reminderIntervalSeconds: 3600, maxRetries: 4 },
    });
    assert.equal(patchSettings.status, 200);
    assert.equal(patchSettings.body.settings.reminderIntervalSeconds, 3600);
    assert.equal(patchSettings.body.settings.maxRetries, 4);

    // Complete task & verify completion history
    await invokeApp(app, {
      method: 'POST',
      url: `/api/v1/tasks/${taskId}/complete`,
      headers: headersA,
      body: { source: 'app' },
    });

    const histA = await invokeApp(app, {
      method: 'GET',
      url: `/api/v1/missions/${missionId}/history`,
      headers: headersA,
    });
    assert.equal(histA.status, 200);
    assert.equal(histA.body.history.length, 1);
    assert.equal(histA.body.history[0].action, 'completed');

    // User B cannot view User A's mission history or settings
    const histB = await invokeApp(app, {
      method: 'GET',
      url: `/api/v1/missions/${missionId}/history`,
      headers: headersB,
    });
    assert.equal(histB.status, 404);

    const settingsB = await invokeApp(app, {
      method: 'GET',
      url: `/api/v1/missions/${missionId}/settings`,
      headers: headersB,
    });
    assert.equal(settingsB.status, 404);

    await pool.end();
  });
});
