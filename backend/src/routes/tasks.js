const express = require('express');
const { z } = require('zod');
const { requireAuth } = require('../middleware/auth');
const { validateBody } = require('../middleware/validate');
const {
  MAX_TASKS_PER_MISSION,
  AppError,
  validateSubtaskAllowance,
  completeTaskAndAdvance,
  skipTaskAndAdvance,
  recordNoResponse,
} = require('../services/missionEngine');

const addTaskSchema = z.object({
  id: z.string().uuid().optional(),
  parentTaskId: z.string().uuid().optional().nullable(),
  title: z.string().trim().min(1).max(240),
  notes: z.string().max(2000).optional().nullable(),
});

const editTaskSchema = z.object({
  title: z.string().trim().min(1).max(240).optional(),
  notes: z.string().max(2000).optional().nullable(),
});

const reorderSchema = z.object({
  orderedTaskIds: z.array(z.string().uuid()).min(1),
});

function createTasksRouter(db) {
  const router = express.Router();
  router.use(requireAuth);

  router.post(
    '/missions/:missionId/tasks',
    validateBody(addTaskSchema),
    async (req, res, next) => {
      const { id, parentTaskId, title, notes } = req.validatedBody;
      try {
        const mRes = await db.query(
          `SELECT id FROM missions
           WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL`,
          [req.params.missionId, req.user.id]
        );
        if (mRes.rows.length === 0) {
          return res.status(404).json({ error: 'Mission not found' });
        }

        const countRes = await db.query(
          `SELECT COUNT(*)::int AS cnt, COALESCE(MAX(position), -1)::int AS max_pos
           FROM tasks
           WHERE mission_id = $1 AND user_id = $2 AND deleted_at IS NULL`,
          [req.params.missionId, req.user.id]
        );
        const currentCount = Number(countRes.rows[0]?.cnt || 0);
        if (currentCount >= MAX_TASKS_PER_MISSION) {
          throw new AppError(
            400,
            `Task limit reached: maximum ${MAX_TASKS_PER_MISSION} tasks per mission`
          );
        }

        if (parentTaskId) {
          const parentRes = await db.query(
            `SELECT id FROM tasks
             WHERE id = $1 AND mission_id = $2 AND user_id = $3 AND parent_task_id IS NULL AND deleted_at IS NULL`,
            [parentTaskId, req.params.missionId, req.user.id]
          );
          if (parentRes.rows.length === 0) {
            throw new AppError(404, 'Parent task not found in this mission');
          }
          await validateSubtaskAllowance(db, req.user.id, req.params.missionId, 1);
        }

        const now = new Date();
        const nextPos = Number(countRes.rows[0]?.max_pos ?? -1) + 1;
        const ins = await db.query(
          `INSERT INTO tasks (
            id, mission_id, user_id, parent_task_id, title, notes, position, status, created_at, updated_at
          ) VALUES (COALESCE($1, gen_random_uuid()), $2, $3, $4, $5, $6, $7, 'pending', $8, $8)
          RETURNING *`,
          [
            id || null,
            req.params.missionId,
            req.user.id,
            parentTaskId || null,
            title,
            notes || null,
            nextPos,
            now,
          ]
        );

        const t = ins.rows[0];
        return res.status(201).json({
          task: {
            id: t.id,
            missionId: t.mission_id,
            parentTaskId: t.parent_task_id,
            title: t.title,
            notes: t.notes,
            position: Number(t.position),
            status: t.status,
            createdAt: t.created_at,
            updatedAt: t.updated_at,
          },
        });
      } catch (err) {
        return next(err);
      }
    }
  );

  router.post(
    '/missions/:missionId/tasks/reorder',
    validateBody(reorderSchema),
    async (req, res, next) => {
      const { orderedTaskIds } = req.validatedBody;
      try {
        const mRes = await db.query(
          `SELECT id FROM missions WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL`,
          [req.params.missionId, req.user.id]
        );
        if (mRes.rows.length === 0) {
          return res.status(404).json({ error: 'Mission not found' });
        }

        const now = new Date();
        await db.query('BEGIN');
        try {
          for (let i = 0; i < orderedTaskIds.length; i++) {
            await db.query(
              `UPDATE tasks SET position = $1, updated_at = $2
               WHERE id = $3 AND mission_id = $4 AND user_id = $5 AND deleted_at IS NULL`,
              [i, now, orderedTaskIds[i], req.params.missionId, req.user.id]
            );
          }
          await db.query('COMMIT');
        } catch (err) {
          await db.query('ROLLBACK');
          throw err;
        }
        return res.status(200).json({ reordered: true });
      } catch (err) {
        return next(err);
      }
    }
  );

  router.patch('/tasks/:id', validateBody(editTaskSchema), async (req, res, next) => {
    const { title, notes } = req.validatedBody;
    try {
      const curRes = await db.query(
        `SELECT id, title, notes FROM tasks
         WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL`,
        [req.params.id, req.user.id]
      );
      if (curRes.rows.length === 0) {
        return res.status(404).json({ error: 'Task not found' });
      }
      const cur = curRes.rows[0];
      const updated = await db.query(
        `UPDATE tasks SET title = $1, notes = $2, updated_at = $3
         WHERE id = $4 AND user_id = $5
         RETURNING id, mission_id, parent_task_id, title, notes, position, status, updated_at`,
        [
          title ?? cur.title,
          notes !== undefined ? notes : cur.notes,
          new Date(),
          req.params.id,
          req.user.id,
        ]
      );
      return res.status(200).json({ task: updated.rows[0] });
    } catch (err) {
      return next(err);
    }
  });

  router.delete('/tasks/:id', async (req, res, next) => {
    try {
      const now = new Date();
      const del = await db.query(
        `UPDATE tasks SET deleted_at = $1, updated_at = $1
         WHERE (id = $2 OR parent_task_id = $2) AND user_id = $3 AND deleted_at IS NULL
         RETURNING id`,
        [now, req.params.id, req.user.id]
      );
      if (del.rows.length === 0) {
        return res.status(404).json({ error: 'Task not found' });
      }
      return res.status(200).json({ deleted: true, id: req.params.id });
    } catch (err) {
      return next(err);
    }
  });

  router.post('/tasks/:id/complete', async (req, res, next) => {
    const source = req.body?.source === 'notification_yes' ? 'notification_yes' : 'app';
    try {
      const result = await completeTaskAndAdvance(db, req.user.id, req.params.id, source);
      return res.status(200).json(result);
    } catch (err) {
      return next(err);
    }
  });

  router.post('/tasks/:id/reopen', async (req, res, next) => {
    try {
      const now = new Date();
      const updated = await db.query(
        `UPDATE tasks SET status = 'pending', completed_at = NULL, skipped_at = NULL, updated_at = $1
         WHERE id = $2 AND user_id = $3 AND deleted_at IS NULL
         RETURNING id, mission_id`,
        [now, req.params.id, req.user.id]
      );
      if (updated.rows.length === 0) {
        return res.status(404).json({ error: 'Task not found' });
      }
      const task = updated.rows[0];
      await db.query(
        `UPDATE missions
         SET status = CASE WHEN status = 'completed' THEN 'paused' ELSE status END,
             completed_at = CASE WHEN status = 'completed' THEN NULL ELSE completed_at END,
             updated_at = $1
         WHERE id = $2 AND user_id = $3`,
        [now, task.mission_id, req.user.id]
      );
      await db.query(
        `INSERT INTO task_completion_history (task_id, mission_id, user_id, action, source, occurred_at)
         VALUES ($1, $2, $3, 'reopened', 'app', $4)`,
        [task.id, task.mission_id, req.user.id, now]
      );
      return res.status(200).json({ reopened: true, taskId: task.id });
    } catch (err) {
      return next(err);
    }
  });

  router.post('/tasks/:id/skip', async (req, res, next) => {
    try {
      const result = await skipTaskAndAdvance(db, req.user.id, req.params.id, 'app');
      return res.status(200).json(result);
    } catch (err) {
      return next(err);
    }
  });

  router.post('/tasks/:id/no', async (req, res, next) => {
    try {
      const result = await recordNoResponse(db, req.user.id, req.params.id, 'notification_no');
      return res.status(200).json(result);
    } catch (err) {
      return next(err);
    }
  });

  return router;
}

module.exports = { createTasksRouter };
