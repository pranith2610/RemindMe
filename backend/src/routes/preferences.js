const express = require('express');
const { z } = require('zod');
const { requireAuth } = require('../middleware/auth');
const { validateBody } = require('../middleware/validate');

const timePattern = /^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$/;

const updatePreferencesSchema = z.object({
  subtasksEnabled: z.boolean().optional(),
  sleepModeEnabled: z.boolean().optional(),
  sleepStartTime: z.string().regex(timePattern, 'Expected HH:MM or HH:MM:SS').optional(),
  sleepEndTime: z.string().regex(timePattern, 'Expected HH:MM or HH:MM:SS').optional(),
  manualSleepActive: z.boolean().optional(),
  timezone: z.string().trim().min(1).max(64).optional(),
});

function formatPreferences(row) {
  return {
    subtasksEnabled: row.subtasks_enabled,
    sleepModeEnabled: row.sleep_mode_enabled,
    sleepStartTime: row.sleep_start_time,
    sleepEndTime: row.sleep_end_time,
    manualSleepActive: row.manual_sleep_active,
    timezone: row.timezone,
    updatedAt: row.updated_at,
  };
}

function createPreferencesRouter(db) {
  const router = express.Router();
  router.use(requireAuth);

  router.get('/', async (req, res, next) => {
    try {
      const result = await db.query(
        `SELECT subtasks_enabled, sleep_mode_enabled, sleep_start_time, sleep_end_time,
                manual_sleep_active, timezone, updated_at
         FROM user_preferences
         WHERE user_id = $1`,
        [req.user.id]
      );
      if (result.rows.length === 0) {
        return res.status(404).json({ error: 'Preferences not found' });
      }
      return res.status(200).json({ preferences: formatPreferences(result.rows[0]) });
    } catch (err) {
      return next(err);
    }
  });

  router.patch('/', validateBody(updatePreferencesSchema), async (req, res, next) => {
    const body = req.validatedBody;
    try {
      const existing = await db.query(
        `SELECT subtasks_enabled, sleep_mode_enabled, sleep_start_time, sleep_end_time,
                manual_sleep_active, timezone
         FROM user_preferences
         WHERE user_id = $1`,
        [req.user.id]
      );
      if (existing.rows.length === 0) {
        return res.status(404).json({ error: 'Preferences not found' });
      }
      const cur = existing.rows[0];
      const nextVals = {
        subtasksEnabled: body.subtasksEnabled ?? cur.subtasks_enabled,
        sleepModeEnabled: body.sleepModeEnabled ?? cur.sleep_mode_enabled,
        sleepStartTime: body.sleepStartTime ?? cur.sleep_start_time,
        sleepEndTime: body.sleepEndTime ?? cur.sleep_end_time,
        manualSleepActive: body.manualSleepActive ?? cur.manual_sleep_active,
        timezone: body.timezone ?? cur.timezone,
      };

      const updated = await db.query(
        `UPDATE user_preferences
         SET subtasks_enabled = $1,
             sleep_mode_enabled = $2,
             sleep_start_time = $3,
             sleep_end_time = $4,
             manual_sleep_active = $5,
             timezone = $6,
             updated_at = $7
         WHERE user_id = $8
         RETURNING subtasks_enabled, sleep_mode_enabled, sleep_start_time, sleep_end_time,
                   manual_sleep_active, timezone, updated_at`,
        [
          nextVals.subtasksEnabled,
          nextVals.sleepModeEnabled,
          nextVals.sleepStartTime,
          nextVals.sleepEndTime,
          nextVals.manualSleepActive,
          nextVals.timezone,
          new Date(),
          req.user.id,
        ]
      );
      return res.status(200).json({ preferences: formatPreferences(updated.rows[0]) });
    } catch (err) {
      return next(err);
    }
  });

  return router;
}

module.exports = { createPreferencesRouter };
