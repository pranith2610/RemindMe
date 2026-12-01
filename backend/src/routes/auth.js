const express = require('express');
const bcrypt = require('bcryptjs');
const { z } = require('zod');
const config = require('../config/env');
const { requireAuth } = require('../middleware/auth');
const { validateBody } = require('../middleware/validate');
const {
  hashToken,
  generateOpaqueToken,
  signAccessToken,
  signRefreshToken,
  verifyRefreshToken,
} = require('../utils/tokens');

const registerSchema = z.object({
  fullName: z.string().trim().min(2).max(120),
  email: z.string().trim().email().max(255),
  password: z.string().min(8).max(128),
  deviceId: z.string().trim().min(1).max(128).optional(),
  timezone: z.string().trim().min(1).max(64).optional(),
});

const loginSchema = z.object({
  email: z.string().trim().email(),
  password: z.string().min(1),
  deviceId: z.string().trim().min(1).max(128).optional(),
});

const refreshSchema = z.object({
  refreshToken: z.string().min(1),
});

const verifyEmailSchema = z.object({
  token: z.string().min(1),
});

const forgotPasswordSchema = z.object({
  email: z.string().trim().email(),
});

const resetPasswordSchema = z.object({
  token: z.string().min(1),
  newPassword: z.string().min(8).max(128),
});

const updateProfileSchema = z.object({
  fullName: z.string().trim().min(2).max(120),
});

function sanitizeUser(row) {
  return {
    id: row.id,
    fullName: row.full_name,
    email: row.email,
    emailVerified: row.email_verified,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

async function issueSessionTokens(db, user, deviceId = null) {
  const expiresAt = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000);
  const insertRes = await db.query(
    `INSERT INTO refresh_tokens (user_id, token_hash, device_id, expires_at)
     VALUES ($1, $2, $3, $4)
     RETURNING id`,
    [user.id, 'pending', deviceId, expiresAt]
  );
  const tokenId = insertRes.rows[0].id;
  const refreshToken = signRefreshToken(user, tokenId);
  await db.query(`UPDATE refresh_tokens SET token_hash = $1 WHERE id = $2`, [
    hashToken(refreshToken),
    tokenId,
  ]);
  const accessToken = signAccessToken(user);
  return { accessToken, refreshToken };
}

function createAuthRouter(db) {
  const router = express.Router();

  router.post('/register', validateBody(registerSchema), async (req, res, next) => {
    const { fullName, email, password, deviceId, timezone } = req.validatedBody;
    const normalizedEmail = email.toLowerCase();
    try {
      const existing = await db.query(
        `SELECT id FROM users WHERE LOWER(email) = LOWER($1) AND deleted_at IS NULL`,
        [normalizedEmail]
      );
      if (existing.rows.length > 0) {
        return res.status(409).json({ error: 'Email is already registered' });
      }

      const passwordHash = await bcrypt.hash(password, 10);
      const rawVerificationToken = generateOpaqueToken();
      const verificationTokenHash = hashToken(rawVerificationToken);
      const verificationExpiresAt = new Date(Date.now() + 24 * 60 * 60 * 1000);

      await db.query('BEGIN');
      let userRow;
      try {
        const userRes = await db.query(
          `INSERT INTO users (
            full_name, email, password_hash, email_verified,
            verification_token_hash, verification_expires_at
          ) VALUES ($1, $2, $3, FALSE, $4, $5)
          RETURNING id, full_name, email, email_verified, created_at, updated_at`,
          [
            fullName,
            normalizedEmail,
            passwordHash,
            verificationTokenHash,
            verificationExpiresAt,
          ]
        );
        userRow = userRes.rows[0];

        await db.query(
          `INSERT INTO user_preferences (user_id, timezone) VALUES ($1, $2)`,
          [userRow.id, timezone || 'UTC']
        );
        await db.query('COMMIT');
      } catch (err) {
        await db.query('ROLLBACK');
        throw err;
      }

      const tokens = await issueSessionTokens(db, userRow, deviceId || null);
      const response = {
        user: sanitizeUser(userRow),
        ...tokens,
      };
      if (config.nodeEnv !== 'production') {
        response.verificationToken = rawVerificationToken;
      }
      return res.status(201).json(response);
    } catch (err) {
      return next(err);
    }
  });

  router.post('/login', validateBody(loginSchema), async (req, res, next) => {
    const { email, password, deviceId } = req.validatedBody;
    try {
      const userRes = await db.query(
        `SELECT id, full_name, email, password_hash, email_verified, created_at, updated_at
         FROM users
         WHERE LOWER(email) = LOWER($1) AND deleted_at IS NULL`,
        [email]
      );
      if (userRes.rows.length === 0) {
        return res.status(401).json({ error: 'Invalid email or password' });
      }

      const userRow = userRes.rows[0];
      const matches = await bcrypt.compare(password, userRow.password_hash);
      if (!matches) {
        return res.status(401).json({ error: 'Invalid email or password' });
      }

      const tokens = await issueSessionTokens(db, userRow, deviceId || null);
      return res.status(200).json({
        user: sanitizeUser(userRow),
        ...tokens,
      });
    } catch (err) {
      return next(err);
    }
  });

  router.post('/refresh', validateBody(refreshSchema), async (req, res, next) => {
    const { refreshToken } = req.validatedBody;
    try {
      let payload;
      try {
        payload = verifyRefreshToken(refreshToken);
      } catch {
        return res.status(401).json({ error: 'Invalid or expired refresh token' });
      }

      const tokenHash = hashToken(refreshToken);
      const tokenRes = await db.query(
        `SELECT id, user_id, device_id, expires_at, revoked_at
         FROM refresh_tokens
         WHERE id = $1 AND token_hash = $2`,
        [payload.jti, tokenHash]
      );

      if (tokenRes.rows.length === 0) {
        return res.status(401).json({ error: 'Refresh token not recognized' });
      }

      const stored = tokenRes.rows[0];
      if (stored.revoked_at || new Date(stored.expires_at) <= new Date()) {
        return res.status(401).json({ error: 'Refresh token revoked or expired' });
      }

      const userRes = await db.query(
        `SELECT id, full_name, email, email_verified, created_at, updated_at
         FROM users
         WHERE id = $1 AND deleted_at IS NULL`,
        [stored.user_id]
      );
      if (userRes.rows.length === 0) {
        return res.status(401).json({ error: 'User no longer active' });
      }

      await db.query(`UPDATE refresh_tokens SET revoked_at = $1 WHERE id = $2`, [
        new Date(),
        stored.id,
      ]);

      const tokens = await issueSessionTokens(db, userRes.rows[0], stored.device_id);
      return res.status(200).json({
        user: sanitizeUser(userRes.rows[0]),
        ...tokens,
      });
    } catch (err) {
      return next(err);
    }
  });

  router.post('/logout', validateBody(refreshSchema), async (req, res, next) => {
    const { refreshToken } = req.validatedBody;
    try {
      const tokenHash = hashToken(refreshToken);
      await db.query(
        `UPDATE refresh_tokens SET revoked_at = $1 WHERE token_hash = $2 AND revoked_at IS NULL`,
        [new Date(), tokenHash]
      );
      return res.status(200).json({ message: 'Logged out successfully' });
    } catch (err) {
      return next(err);
    }
  });

  router.post('/verify-email', validateBody(verifyEmailSchema), async (req, res, next) => {
    const { token } = req.validatedBody;
    try {
      const tokenHash = hashToken(token);
      const userRes = await db.query(
        `SELECT id, verification_expires_at
         FROM users
         WHERE verification_token_hash = $1 AND deleted_at IS NULL`,
        [tokenHash]
      );
      if (userRes.rows.length === 0) {
        return res.status(400).json({ error: 'Invalid verification token' });
      }

      const user = userRes.rows[0];
      if (new Date(user.verification_expires_at) <= new Date()) {
        return res.status(400).json({ error: 'Verification token expired' });
      }

      await db.query(
        `UPDATE users
         SET email_verified = TRUE,
             verification_token_hash = NULL,
             verification_expires_at = NULL,
             updated_at = $1
         WHERE id = $2`,
        [new Date(), user.id]
      );
      return res.status(200).json({ emailVerified: true });
    } catch (err) {
      return next(err);
    }
  });

  router.post(
    '/forgot-password',
    validateBody(forgotPasswordSchema),
    async (req, res, next) => {
      const { email } = req.validatedBody;
      try {
        const userRes = await db.query(
          `SELECT id FROM users WHERE LOWER(email) = LOWER($1) AND deleted_at IS NULL`,
          [email]
        );
        const response = {
          message: 'If an account exists for that email, a reset link has been generated.',
        };
        if (userRes.rows.length > 0) {
          const rawResetToken = generateOpaqueToken();
          const resetHash = hashToken(rawResetToken);
          const expiresAt = new Date(Date.now() + 60 * 60 * 1000);
          await db.query(
            `UPDATE users
             SET reset_token_hash = $1, reset_expires_at = $2, updated_at = $3
             WHERE id = $4`,
            [resetHash, expiresAt, new Date(), userRes.rows[0].id]
          );
          if (config.nodeEnv !== 'production') {
            response.resetToken = rawResetToken;
          }
        }
        return res.status(200).json(response);
      } catch (err) {
        return next(err);
      }
    }
  );

  router.post(
    '/reset-password',
    validateBody(resetPasswordSchema),
    async (req, res, next) => {
      const { token, newPassword } = req.validatedBody;
      try {
        const tokenHash = hashToken(token);
        const userRes = await db.query(
          `SELECT id, reset_expires_at
           FROM users
           WHERE reset_token_hash = $1 AND deleted_at IS NULL`,
          [tokenHash]
        );
        if (userRes.rows.length === 0) {
          return res.status(400).json({ error: 'Invalid password reset token' });
        }

        const user = userRes.rows[0];
        if (new Date(user.reset_expires_at) <= new Date()) {
          return res.status(400).json({ error: 'Password reset token expired' });
        }

        const passwordHash = await bcrypt.hash(newPassword, 10);
        const now = new Date();
        await db.query('BEGIN');
        try {
          await db.query(
            `UPDATE users
             SET password_hash = $1,
                 reset_token_hash = NULL,
                 reset_expires_at = NULL,
                 updated_at = $2
             WHERE id = $3`,
            [passwordHash, now, user.id]
          );
          await db.query(
            `UPDATE refresh_tokens SET revoked_at = $1 WHERE user_id = $2 AND revoked_at IS NULL`,
            [now, user.id]
          );
          await db.query('COMMIT');
        } catch (err) {
          await db.query('ROLLBACK');
          throw err;
        }

        return res.status(200).json({ message: 'Password reset successful' });
      } catch (err) {
        return next(err);
      }
    }
  );

  router.get('/me', requireAuth, async (req, res, next) => {
    try {
      const userRes = await db.query(
        `SELECT id, full_name, email, email_verified, created_at, updated_at
         FROM users
         WHERE id = $1 AND deleted_at IS NULL`,
        [req.user.id]
      );
      if (userRes.rows.length === 0) {
        return res.status(404).json({ error: 'User not found' });
      }
      const prefRes = await db.query(
        `SELECT subtasks_enabled, sleep_mode_enabled, sleep_start_time, sleep_end_time,
                manual_sleep_active, timezone, updated_at
         FROM user_preferences
         WHERE user_id = $1`,
        [req.user.id]
      );
      return res.status(200).json({
        user: sanitizeUser(userRes.rows[0]),
        preferences: prefRes.rows[0] || null,
      });
    } catch (err) {
      return next(err);
    }
  });

  router.patch('/me', requireAuth, validateBody(updateProfileSchema), async (req, res, next) => {
    const { fullName } = req.validatedBody;
    try {
      const updated = await db.query(
        `UPDATE users
         SET full_name = $1, updated_at = $2
         WHERE id = $3 AND deleted_at IS NULL
         RETURNING id, full_name, email, email_verified, created_at, updated_at`,
        [fullName, new Date(), req.user.id]
      );
      if (updated.rows.length === 0) {
        return res.status(404).json({ error: 'User not found' });
      }
      return res.status(200).json({ user: sanitizeUser(updated.rows[0]) });
    } catch (err) {
      return next(err);
    }
  });

  router.post('/resend-verification', requireAuth, async (req, res, next) => {
    try {
      const userRes = await db.query(
        `SELECT id, email_verified FROM users WHERE id = $1 AND deleted_at IS NULL`,
        [req.user.id]
      );
      if (userRes.rows.length === 0) {
        return res.status(404).json({ error: 'User not found' });
      }
      if (userRes.rows[0].email_verified) {
        return res.status(200).json({ emailVerified: true });
      }
      const rawToken = generateOpaqueToken();
      await db.query(
        `UPDATE users
         SET verification_token_hash = $1, verification_expires_at = $2, updated_at = $3
         WHERE id = $4`,
        [hashToken(rawToken), new Date(Date.now() + 24 * 60 * 60 * 1000), new Date(), req.user.id]
      );
      const response = { message: 'Verification token regenerated' };
      if (config.nodeEnv !== 'production') {
        response.verificationToken = rawToken;
      }
      return res.status(200).json(response);
    } catch (err) {
      return next(err);
    }
  });

  return router;
}

module.exports = { createAuthRouter };
