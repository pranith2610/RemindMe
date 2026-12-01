const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const { createTestDb } = require('./helpers/testDb');
const { invokeApp } = require('./helpers/invokeApp');
const { createApp } = require('../src/app');

describe('Stage 2: Authentication, Sessions & User Preferences API', () => {
  it('registers a user, verifies email, logs in, and fetches profile', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });

    const reg = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/register',
      body: {
        fullName: 'Alex Mercer',
        email: 'Alex@Example.com',
        password: 'StrongPassword123!',
        deviceId: 'pixel-9',
        timezone: 'America/New_York',
      },
    });
    assert.equal(reg.status, 201);
    assert.equal(reg.body.user.email, 'alex@example.com');
    assert.equal(reg.body.user.emailVerified, false);
    assert.ok(reg.body.accessToken);
    assert.ok(reg.body.refreshToken);
    assert.ok(reg.body.verificationToken);
    assert.equal(reg.body.user.password_hash, undefined);

    // Duplicate email (case-insensitive) rejected
    const dup = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/register',
      body: {
        fullName: 'Other User',
        email: 'ALEX@example.com',
        password: 'StrongPassword123!',
      },
    });
    assert.equal(dup.status, 409);

    // Verify email
    const verify = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/verify-email',
      body: { token: reg.body.verificationToken },
    });
    assert.equal(verify.status, 200);
    assert.equal(verify.body.emailVerified, true);

    // Wrong password rejected
    const badLogin = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/login',
      body: { email: 'alex@example.com', password: 'WrongPassword' },
    });
    assert.equal(badLogin.status, 401);

    // Valid login
    const login = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/login',
      body: { email: 'alex@example.com', password: 'StrongPassword123!' },
    });
    assert.equal(login.status, 200);
    assert.equal(login.body.user.emailVerified, true);

    // /me requires auth
    const unauth = await invokeApp(app, { method: 'GET', url: '/api/v1/auth/me' });
    assert.equal(unauth.status, 401);

    const me = await invokeApp(app, {
      method: 'GET',
      url: '/api/v1/auth/me',
      headers: { Authorization: `Bearer ${login.body.accessToken}` },
    });
    assert.equal(me.status, 200);
    assert.equal(me.body.user.email, 'alex@example.com');
    assert.equal(me.body.preferences.timezone, 'America/New_York');
    assert.equal(me.body.preferences.subtasks_enabled, false);

    await pool.end();
  });

  it('rotates refresh tokens and revokes sessions on logout and password reset', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });

    const reg = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/register',
      body: {
        fullName: 'Samira Patel',
        email: 'samira@example.com',
        password: 'InitialPassword123!',
      },
    });
    const firstRefresh = reg.body.refreshToken;

    // Refresh rotates token
    const refreshed = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/refresh',
      body: { refreshToken: firstRefresh },
    });
    assert.equal(refreshed.status, 200);
    assert.ok(refreshed.body.refreshToken);
    assert.notEqual(refreshed.body.refreshToken, firstRefresh);

    // Old refresh token is now revoked
    const reuseOld = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/refresh',
      body: { refreshToken: firstRefresh },
    });
    assert.equal(reuseOld.status, 401);

    // Logout revokes current refresh token
    const logout = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/logout',
      body: { refreshToken: refreshed.body.refreshToken },
    });
    assert.equal(logout.status, 200);

    const afterLogout = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/refresh',
      body: { refreshToken: refreshed.body.refreshToken },
    });
    assert.equal(afterLogout.status, 401);

    // Forgot & reset password
    const forgot = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/forgot-password',
      body: { email: 'samira@example.com' },
    });
    assert.equal(forgot.status, 200);
    assert.ok(forgot.body.resetToken);

    const reset = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/reset-password',
      body: {
        token: forgot.body.resetToken,
        newPassword: 'NewSecurePassword456!',
      },
    });
    assert.equal(reset.status, 200);

    const loginNew = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/login',
      body: {
        email: 'samira@example.com',
        password: 'NewSecurePassword456!',
      },
    });
    assert.equal(loginNew.status, 200);

    await pool.end();
  });

  it('reads and updates user preferences including subtasks and sleep mode', async () => {
    const { pool } = await createTestDb();
    const app = createApp({ db: pool });

    const reg = await invokeApp(app, {
      method: 'POST',
      url: '/api/v1/auth/register',
      body: {
        fullName: 'Jordan Lee',
        email: 'jordan@example.com',
        password: 'Password1234!',
      },
    });
    const authHeader = { Authorization: `Bearer ${reg.body.accessToken}` };

    const patch = await invokeApp(app, {
      method: 'PATCH',
      url: '/api/v1/preferences',
      headers: authHeader,
      body: {
        subtasksEnabled: true,
        sleepModeEnabled: true,
        sleepStartTime: '23:00',
        sleepEndTime: '07:00',
        manualSleepActive: true,
        timezone: 'Asia/Karachi',
      },
    });
    assert.equal(patch.status, 200);
    assert.equal(patch.body.preferences.subtasksEnabled, true);
    assert.equal(patch.body.preferences.sleepModeEnabled, true);
    assert.equal(patch.body.preferences.manualSleepActive, true);
    assert.equal(patch.body.preferences.timezone, 'Asia/Karachi');

    const get = await invokeApp(app, {
      method: 'GET',
      url: '/api/v1/preferences',
      headers: authHeader,
    });
    assert.equal(get.status, 200);
    assert.equal(get.body.preferences.subtasksEnabled, true);

    await pool.end();
  });
});
