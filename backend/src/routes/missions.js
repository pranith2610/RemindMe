const express = require('express');
const { z } = require('zod');
const { requireAuth } = require('../middleware/auth');
const { validateBody } = require('../middleware/validate');
const {
  MAX_TASKS_PER_MISSION,
  MAX_SUBTASKS_PER_MISSION,
  AppError,
  ensureActiveMissionSlot,
} = require('../services/missionEngine');

const taskInputSchema = z.object({
  id: z.string().uuid().optional(),
  title: z.string().trim().min(1).max(240),
  notes: z.string().max(2000).optional().nullable(),
  subtasks: z
    .array(
      z.object({
        id: z.string().uuid().optional(),
        title: z.string().trim().min(1).max(240),
        notes: z.string().max(2000).optional().nullable(),
      })
    )
    .optional(),
});

const createMissionSchema = z.object({
  id: z.string().uuid().optional(),
  name: z.string().trim().min(1).max(160),
  reminderIntervalSeconds: z.number().int().positive(),
  retryIntervalSeconds: z.number().int().positive().optional(),
  maxRetries: z.number().int().min(1).max(20).optional(),
  pauseOnConsecutiveNo: z.number().int().min(1).max(20).optional(),
  pauseOnConsecutiveSkip: z.number().int().min(1).max(20).optional(),
  deadlineAt: z.string().datetime().optional().nullable(),
  overflowAction: z.enum(['pause_oldest', 'delete_mission']).optional(),
  replaceMissionId: z.string().uuid().optional(),
  tasks: z.array(taskInputSchema).max(MAX_TASKS_PER_MISSION).optional(),
});

const updateMissionSchema = z.object({
  name: z.string().trim().min(1).max(160).optional(),
  deadlineAt: z.string().datetime().optional().nullable(),
  reminderIntervalSeconds: z.number().int().positive().optional(),
  retryIntervalSeconds: z.number().int().positive().optional(),
  maxRetries: z.number().int().min(1).max(20).optional(),
  pauseOnConsecutiveNo: z.number().int().min(1).max(20).optional(),
  pauseOnConsecutiveSkip: z.number().int().min(1).max(20).optional(),
});

const overflowSchema = z
  .object({
    overflowAction: z.enum(['pause_oldest', 'delete_mission']).optional(),
    replaceMissionId: z.string().uuid().optional(),
  })
  .optional()
  .default({});

function formatMission(row) {
  return {
    id: row.id,
    userId: row.user_id,
    name: row.name,
    status: row.status,
    deadlineAt: row.deadline_at,
    consecutiveNoCount: Number(row.consecutive_no_count),
    consecutiveSkipCount: Number(row.consecutive_skip_count),
    nextReminderAt: row.next_reminder_at,
    remainingCountdownMs:
      row.remaining_countdown_ms !== null && row.remaining_countdown_ms !== undefined
        ? Number(row.remaining_countdown_ms)
        : null,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    completedAt: row.completed_at,
    settings: {
      reminderIntervalSeconds: Number(row.reminder_interval_seconds),
      retryIntervalSeconds: Number(row.retry_interval_seconds),
      maxRetries: Number(row.max_retries),
      pauseOnConsecutiveNo: Number(row.pause_on_consecutive_no),
      pauseOnConsecutiveSkip: Number(row.pause_on_consecutive_skip),
    },
  };
}

function createMissionsRouter(db) {
  const router = express.Router();
  router.use(requireAuth);

  router.get('/', async (req, res, next) => {
    const status = req.query.status;
    try {
      const params = [req.user.id];
      let statusFilter = '';
      if (status && ['active', 'paused', 'completed'].includes(status)) {
        statusFilter = ' AND m.status = $2';
        params.push(status);
      }

      const missionsRes = await db.query(
        `SELECT m.*, ms.reminder_interval_seconds, ms.retry_interval_seconds,
                ms.max_retries, ms.pause_on_consecutive_no, ms.pause_on_consecutive_skip
         FROM missions m
         JOIN mission_settings ms ON ms.mission_id = m.id
         WHERE m.user_id = $1 AND m.deleted_at IS NULL${statusFilter}
         ORDER BY m.created_at ASC`,
        params
      );

      const tasksRes = await db.query(
        `SELECT id, mission_id, parent_task_id, title, notes, position, status,
                created_at, updated_at, completed_at, skipped_at
         FROM tasks
         WHERE user_id = $1 AND deleted_at IS NULL
         ORDER BY position ASC, created_at ASC`,
        [req.user.id]
      );

      const tasksByMission = new Map();
      for (const t of tasksRes.rows) {
        if (!tasksByMission.has(t.mission_id)) {
          tasksByMission.set(t.mission_id, []);
        }
        tasksByMission.get(t.mission_id).push({
          id: t.id,
          missionId: t.mission_id,
          parentTaskId: t.parent_task_id,
          title: t.title,
          notes: t.notes,
          position: Number(t.position),
          status: t.status,
          createdAt: t.created_at,
          updatedAt: t.updated_at,
          completedAt: t.completed_at,
          skippedAt: t.skipped_at,
        });
      }

      const missions = missionsRes.rows.map((m) => ({
        ...formatMission(m),
        tasks: tasksByMission.get(m.id) || [],
      }));

      return res.status(200).json({ missions });
    } catch (err) {
      return next(err);
    }
  });

  router.get('/:id', async (req, res, next) => {
    try {
      const mRes = await db.query(
        `SELECT m.*, ms.reminder_interval_seconds, ms.retry_interval_seconds,
                ms.max_retries, ms.pause_on_consecutive_no, ms.pause_on_consecutive_skip
         FROM missions m
         JOIN mission_settings ms ON ms.mission_id = m.id
         WHERE m.id = $1 AND m.user_id = $2 AND m.deleted_at IS NULL`,
        [req.params.id, req.user.id]
      );
      if (mRes.rows.length === 0) {
        return res.status(404).json({ error: 'Mission not found' });
      }

      const tRes = await db.query(
        `SELECT id, mission_id, parent_task_id, title, notes, position, status,
                created_at, updated_at, completed_at, skipped_at
         FROM tasks
         WHERE mission_id = $1 AND user_id = $2 AND deleted_at IS NULL
         ORDER BY position ASC, created_at ASC`,
        [req.params.id, req.user.id]
      );

      return res.status(200).json({
        mission: {
          ...formatMission(mRes.rows[0]),
          tasks: tRes.rows.map((t) => ({
            id: t.id,
            missionId: t.mission_id,
            parentTaskId: t.parent_task_id,
            title: t.title,
            notes: t.notes,
            position: Number(t.position),
            status: t.status,
            createdAt: t.created_at,
            updatedAt: t.updated_at,
            completedAt: t.completed_at,
            skippedAt: t.skipped_at,
          })),
        },
      });
    } catch (err) {
      return next(err);
    }
  });

  router.post('/', validateBody(createMissionSchema), async (req, res, next) => {
    const body = req.validatedBody;
    const tasks = body.tasks || [];
    const totalSubtasks = tasks.reduce(
      (sum, t) => sum + (t.subtasks ? t.subtasks.length : 0),
      0
    );

    try {
      if (tasks.length + totalSubtasks > MAX_TASKS_PER_MISSION) {
        throw new AppError(
          400,
          `A mission can have at most ${MAX_TASKS_PER_MISSION} tasks`
        );
      }

      if (totalSubtasks > 0) {
        const prefRes = await db.query(
          `SELECT subtasks_enabled FROM user_preferences WHERE user_id = $1`,
          [req.user.id]
        );
        if (prefRes.rows[0]?.subtasks_enabled !== true) {
          throw new AppError(403, 'Subtasks are disabled in user settings');
        }
        if (totalSubtasks > MAX_SUBTASKS_PER_MISSION) {
          throw new AppError(
            400,
            `Subtask limit exceeded: maximum ${MAX_SUBTASKS_PER_MISSION} subtasks allowed per mission`
          );
        }
      }

      await db.query('BEGIN');
      let overflowResult;
      let missionRow;
      let settingsRow;
      const insertedTasks = [];

      try {
        overflowResult = await ensureActiveMissionSlot(db, req.user.id, {
          overflowAction: body.overflowAction,
          replaceMissionId: body.replaceMissionId,
        });

        const now = new Date();
        const retryInterval =
          body.retryIntervalSeconds || Math.max(60, Math.floor(body.reminderIntervalSeconds / 5));
        const nextReminderAt = new Date(now.getTime() + body.reminderIntervalSeconds * 1000);

        const mRes = await db.query(
          `INSERT INTO missions (
            id, user_id, name, status, deadline_at, next_reminder_at, created_at, updated_at
          ) VALUES (COALESCE($1, gen_random_uuid()), $2, $3, 'active', $4, $5, $6, $6)
          RETURNING *`,
          [
            body.id || null,
            req.user.id,
            body.name,
            body.deadlineAt ? new Date(body.deadlineAt) : null,
            nextReminderAt,
            now,
          ]
        );
        missionRow = mRes.rows[0];

        const sRes = await db.query(
          `INSERT INTO mission_settings (
            mission_id, reminder_interval_seconds, retry_interval_seconds,
            max_retries, pause_on_consecutive_no, pause_on_consecutive_skip,
            created_at, updated_at
          ) VALUES ($1, $2, $3, $4, $5, $6, $7, $7)
          RETURNING *`,
          [
            missionRow.id,
            body.reminderIntervalSeconds,
            retryInterval,
            body.maxRetries || 3,
            body.pauseOnConsecutiveNo || 3,
            body.pauseOnConsecutiveSkip || 3,
            now,
          ]
        );
        settingsRow = sRes.rows[0];

        let position = 0;
        for (const t of tasks) {
          const tRes = await db.query(
            `INSERT INTO tasks (
              id, mission_id, user_id, parent_task_id, title, notes, position, status, created_at, updated_at
            ) VALUES (COALESCE($1, gen_random_uuid()), $2, $3, NULL, $4, $5, $6, 'pending', $7, $7)
            RETURNING *`,
            [t.id || null, missionRow.id, req.user.id, t.title, t.notes || null, position++, now]
          );
          const parent = tRes.rows[0];
          insertedTasks.push(parent);

          if (t.subtasks && t.subtasks.length > 0) {
            let subPos = 0;
            for (const sub of t.subtasks) {
              const subRes = await db.query(
                `INSERT INTO tasks (
                  id, mission_id, user_id, parent_task_id, title, notes, position, status, created_at, updated_at
                ) VALUES (COALESCE($1, gen_random_uuid()), $2, $3, $4, $5, $6, $7, 'pending', $8, $8)
                RETURNING *`,
                [
                  sub.id || null,
                  missionRow.id,
                  req.user.id,
                  parent.id,
                  sub.title,
                  sub.notes || null,
                  subPos++,
                  now,
                ]
              );
              insertedTasks.push(subRes.rows[0]);
            }
          }
        }

        await db.query('COMMIT');
      } catch (err) {
        await db.query('ROLLBACK');
        throw err;
      }

      return res.status(201).json({
        mission: {
          ...formatMission({ ...missionRow, ...settingsRow }),
          tasks: insertedTasks.map((t) => ({
            id: t.id,
            missionId: t.mission_id,
            parentTaskId: t.parent_task_id,
            title: t.title,
            notes: t.notes,
            position: Number(t.position),
            status: t.status,
            createdAt: t.created_at,
            updatedAt: t.updated_at,
          })),
        },
        overflow: overflowResult,
      });
    } catch (err) {
      return next(err);
    }
  });

  router.patch('/:id', validateBody(updateMissionSchema), async (req, res, next) => {
    const body = req.validatedBody;
    try {
      const mRes = await db.query(
        `SELECT m.*, ms.reminder_interval_seconds, ms.retry_interval_seconds,
                ms.max_retries, ms.pause_on_consecutive_no, ms.pause_on_consecutive_skip
         FROM missions m
         JOIN mission_settings ms ON ms.mission_id = m.id
         WHERE m.id = $1 AND m.user_id = $2 AND m.deleted_at IS NULL`,
        [req.params.id, req.user.id]
      );
      if (mRes.rows.length === 0) {
        return res.status(404).json({ error: 'Mission not found' });
      }
      const cur = mRes.rows[0];
      const now = new Date();

      await db.query('BEGIN');
      try {
        await db.query(
          `UPDATE missions SET name = $1, deadline_at = $2, updated_at = $3
           WHERE id = $4 AND user_id = $5`,
          [
            body.name ?? cur.name,
            body.deadlineAt !== undefined
              ? body.deadlineAt
                ? new Date(body.deadlineAt)
                : null
              : cur.deadline_at,
            now,
            req.params.id,
            req.user.id,
          ]
        );

        await db.query(
          `UPDATE mission_settings
           SET reminder_interval_seconds = $1,
               retry_interval_seconds = $2,
               max_retries = $3,
               pause_on_consecutive_no = $4,
               pause_on_consecutive_skip = $5,
               updated_at = $6
           WHERE mission_id = $7`,
          [
            body.reminderIntervalSeconds ?? cur.reminder_interval_seconds,
            body.retryIntervalSeconds ?? cur.retry_interval_seconds,
            body.maxRetries ?? cur.max_retries,
            body.pauseOnConsecutiveNo ?? cur.pause_on_consecutive_no,
            body.pauseOnConsecutiveSkip ?? cur.pause_on_consecutive_skip,
            now,
            req.params.id,
          ]
        );
        await db.query('COMMIT');
      } catch (err) {
        await db.query('ROLLBACK');
        throw err;
      }

      const updatedRes = await db.query(
        `SELECT m.*, ms.reminder_interval_seconds, ms.retry_interval_seconds,
                ms.max_retries, ms.pause_on_consecutive_no, ms.pause_on_consecutive_skip
         FROM missions m
         JOIN mission_settings ms ON ms.mission_id = m.id
         WHERE m.id = $1 AND m.user_id = $2`,
        [req.params.id, req.user.id]
      );
      return res.status(200).json({ mission: formatMission(updatedRes.rows[0]) });
    } catch (err) {
      return next(err);
    }
  });

  router.post('/:id/pause', async (req, res, next) => {
    try {
      const now = new Date();
      const updated = await db.query(
        `UPDATE missions
         SET status = 'paused', next_reminder_at = NULL, updated_at = $1
         WHERE id = $2 AND user_id = $3 AND deleted_at IS NULL AND status = 'active'
         RETURNING id, status`,
        [now, req.params.id, req.user.id]
      );
      if (updated.rows.length === 0) {
        return res.status(404).json({ error: 'Active mission not found' });
      }
      return res.status(200).json({ mission: updated.rows[0] });
    } catch (err) {
      return next(err);
    }
  });

  router.post('/:id/reactivate', validateBody(overflowSchema), async (req, res, next) => {
    try {
      const mRes = await db.query(
        `SELECT m.id, m.status, ms.reminder_interval_seconds
         FROM missions m
         JOIN mission_settings ms ON ms.mission_id = m.id
         WHERE m.id = $1 AND m.user_id = $2 AND m.deleted_at IS NULL`,
        [req.params.id, req.user.id]
      );
      if (mRes.rows.length === 0) {
        return res.status(404).json({ error: 'Mission not found' });
      }
      if (mRes.rows[0].status === 'completed') {
        return res.status(400).json({ error: 'Completed missions cannot be reactivated directly' });
      }

      await db.query('BEGIN');
      let overflowResult;
      try {
        if (mRes.rows[0].status !== 'active') {
          overflowResult = await ensureActiveMissionSlot(db, req.user.id, req.validatedBody);
        }
        const now = new Date();
        const nextReminderAt = new Date(
          now.getTime() + Number(mRes.rows[0].reminder_interval_seconds) * 1000
        );
        await db.query(
          `UPDATE missions
           SET status = 'active',
               consecutive_no_count = 0,
               consecutive_skip_count = 0,
               next_reminder_at = $1,
               updated_at = $2
           WHERE id = $3 AND user_id = $4`,
          [nextReminderAt, now, req.params.id, req.user.id]
        );
        await db.query('COMMIT');
      } catch (err) {
        await db.query('ROLLBACK');
        throw err;
      }

      return res.status(200).json({
        reactivated: true,
        overflow: overflowResult || { pausedMissionId: null, deletedMissionId: null },
      });
    } catch (err) {
      return next(err);
    }
  });

  router.post('/:id/duplicate', validateBody(overflowSchema), async (req, res, next) => {
    try {
      const mRes = await db.query(
        `SELECT m.*, ms.reminder_interval_seconds, ms.retry_interval_seconds,
                ms.max_retries, ms.pause_on_consecutive_no, ms.pause_on_consecutive_skip
         FROM missions m
         JOIN mission_settings ms ON ms.mission_id = m.id
         WHERE m.id = $1 AND m.user_id = $2 AND m.deleted_at IS NULL`,
        [req.params.id, req.user.id]
      );
      if (mRes.rows.length === 0) {
        return res.status(404).json({ error: 'Mission not found' });
      }
      const src = mRes.rows[0];
      const tasksRes = await db.query(
        `SELECT id, parent_task_id, title, notes, position
         FROM tasks
         WHERE mission_id = $1 AND user_id = $2 AND deleted_at IS NULL
         ORDER BY parent_task_id NULLS FIRST, position ASC`,
        [req.params.id, req.user.id]
      );

      await db.query('BEGIN');
      let overflowResult;
      let newMission;
      try {
        overflowResult = await ensureActiveMissionSlot(db, req.user.id, req.validatedBody);
        const now = new Date();
        const nextReminderAt = new Date(
          now.getTime() + Number(src.reminder_interval_seconds) * 1000
        );
        const insMission = await db.query(
          `INSERT INTO missions (
            user_id, name, status, deadline_at, next_reminder_at, created_at, updated_at
          ) VALUES ($1, $2, 'active', $3, $4, $5, $5)
          RETURNING *`,
          [req.user.id, `${src.name} (Copy)`, src.deadline_at, nextReminderAt, now]
        );
        newMission = insMission.rows[0];

        await db.query(
          `INSERT INTO mission_settings (
            mission_id, reminder_interval_seconds, retry_interval_seconds,
            max_retries, pause_on_consecutive_no, pause_on_consecutive_skip,
            created_at, updated_at
          ) VALUES ($1, $2, $3, $4, $5, $6, $7, $7)`,
          [
            newMission.id,
            src.reminder_interval_seconds,
            src.retry_interval_seconds,
            src.max_retries,
            src.pause_on_consecutive_no,
            src.pause_on_consecutive_skip,
            now,
          ]
        );

        const idMap = new Map();
        for (const t of tasksRes.rows) {
          const newParentId = t.parent_task_id ? idMap.get(t.parent_task_id) || null : null;
          const insTask = await db.query(
            `INSERT INTO tasks (
              mission_id, user_id, parent_task_id, title, notes, position, status, created_at, updated_at
            ) VALUES ($1, $2, $3, $4, $5, $6, 'pending', $7, $7)
            RETURNING id`,
            [newMission.id, req.user.id, newParentId, t.title, t.notes, t.position, now]
          );
          idMap.set(t.id, insTask.rows[0].id);
        }

        await db.query('COMMIT');
      } catch (err) {
        await db.query('ROLLBACK');
        throw err;
      }

      return res.status(201).json({
        missionId: newMission.id,
        overflow: overflowResult,
      });
    } catch (err) {
      return next(err);
    }
  });

  router.delete('/:id', async (req, res, next) => {
    try {
      const now = new Date();
      const del = await db.query(
        `UPDATE missions
         SET deleted_at = $1, next_reminder_at = NULL, updated_at = $1
         WHERE id = $2 AND user_id = $3 AND deleted_at IS NULL
         RETURNING id`,
        [now, req.params.id, req.user.id]
      );
      if (del.rows.length === 0) {
        return res.status(404).json({ error: 'Mission not found' });
      }
      await db.query(
        `UPDATE tasks SET deleted_at = $1, updated_at = $1
         WHERE mission_id = $2 AND user_id = $3 AND deleted_at IS NULL`,
        [now, req.params.id, req.user.id]
      );
      return res.status(200).json({ deleted: true, id: req.params.id });
    } catch (err) {
      return next(err);
    }
  });

  router.get('/:id/settings', async (req, res, next) => {
    try {
      const sRes = await db.query(
        `SELECT ms.mission_id, ms.reminder_interval_seconds, ms.retry_interval_seconds,
                ms.max_retries, ms.pause_on_consecutive_no, ms.pause_on_consecutive_skip, ms.updated_at
         FROM mission_settings ms
         JOIN missions m ON m.id = ms.mission_id
         WHERE ms.mission_id = $1 AND m.user_id = $2 AND m.deleted_at IS NULL`,
        [req.params.id, req.user.id]
      );
      if (sRes.rows.length === 0) {
        return res.status(404).json({ error: 'Mission not found' });
      }
      const s = sRes.rows[0];
      return res.status(200).json({
        settings: {
          missionId: s.mission_id,
          reminderIntervalSeconds: Number(s.reminder_interval_seconds),
          retryIntervalSeconds: Number(s.retry_interval_seconds),
          maxRetries: Number(s.max_retries),
          pauseOnConsecutiveNo: Number(s.pause_on_consecutive_no),
          pauseOnConsecutiveSkip: Number(s.pause_on_consecutive_skip),
          updatedAt: s.updated_at,
        },
      });
    } catch (err) {
      return next(err);
    }
  });

  router.patch('/:id/settings', validateBody(updateMissionSchema), async (req, res, next) => {
    const body = req.validatedBody;
    try {
      const sRes = await db.query(
        `SELECT ms.*
         FROM mission_settings ms
         JOIN missions m ON m.id = ms.mission_id
         WHERE ms.mission_id = $1 AND m.user_id = $2 AND m.deleted_at IS NULL`,
        [req.params.id, req.user.id]
      );
      if (sRes.rows.length === 0) {
        return res.status(404).json({ error: 'Mission not found' });
      }
      const cur = sRes.rows[0];
      const now = new Date();
      const updated = await db.query(
        `UPDATE mission_settings
         SET reminder_interval_seconds = $1,
             retry_interval_seconds = $2,
             max_retries = $3,
             pause_on_consecutive_no = $4,
             pause_on_consecutive_skip = $5,
             updated_at = $6
         WHERE mission_id = $7
         RETURNING *`,
        [
          body.reminderIntervalSeconds ?? cur.reminder_interval_seconds,
          body.retryIntervalSeconds ?? cur.retry_interval_seconds,
          body.maxRetries ?? cur.max_retries,
          body.pauseOnConsecutiveNo ?? cur.pause_on_consecutive_no,
          body.pauseOnConsecutiveSkip ?? cur.pause_on_consecutive_skip,
          now,
          req.params.id,
        ]
      );
      const s = updated.rows[0];
      return res.status(200).json({
        settings: {
          missionId: s.mission_id,
          reminderIntervalSeconds: Number(s.reminder_interval_seconds),
          retryIntervalSeconds: Number(s.retry_interval_seconds),
          maxRetries: Number(s.max_retries),
          pauseOnConsecutiveNo: Number(s.pause_on_consecutive_no),
          pauseOnConsecutiveSkip: Number(s.pause_on_consecutive_skip),
          updatedAt: s.updated_at,
        },
      });
    } catch (err) {
      return next(err);
    }
  });

  return router;
}

module.exports = { createMissionsRouter };
