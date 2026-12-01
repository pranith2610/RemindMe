const express = require('express');
const { z } = require('zod');
const { requireAuth } = require('../middleware/auth');
const { validateBody } = require('../middleware/validate');

const syncOpSchema = z.object({
  operationId: z.string().uuid(),
  entityType: z.enum(['mission', 'task', 'preferences']),
  entityId: z.string().uuid(),
  action: z.enum(['upsert', 'delete']),
  clientUpdatedAt: z.string().datetime(),
  payload: z.record(z.any()),
});

const syncRequestSchema = z.object({
  deviceId: z.string().trim().min(1).max(128),
  lastSyncedAt: z.string().datetime().optional().nullable(),
  operations: z.array(syncOpSchema).max(500).default([]),
});

function createSyncRouter(db) {
  const router = express.Router();
  router.use(requireAuth);

  router.post('/', validateBody(syncRequestSchema), async (req, res, next) => {
    const { deviceId, lastSyncedAt, operations } = req.validatedBody;
    const now = new Date();
    const appliedOperationIds = [];
    const skippedDuplicateIds = [];
    const conflicts = [];

    try {
      await db.query('BEGIN');
      try {
        for (const op of operations) {
          const dupCheck = await db.query(
            `SELECT operation_id FROM applied_sync_operations WHERE operation_id = $1`,
            [op.operationId]
          );
          if (dupCheck.rows.length > 0) {
            skippedDuplicateIds.push(op.operationId);
            continue;
          }

          const clientTs = new Date(op.clientUpdatedAt);

          if (op.entityType === 'mission') {
            const existing = await db.query(
              `SELECT user_id, updated_at FROM missions WHERE id = $1`,
              [op.entityId]
            );
            if (existing.rows.length > 0 && existing.rows[0].user_id !== req.user.id) {
              continue; // strict user isolation
            }
            if (
              existing.rows.length > 0 &&
              new Date(existing.rows[0].updated_at) > clientTs
            ) {
              conflicts.push({ operationId: op.operationId, entityId: op.entityId, resolution: 'server_wins' });
            } else if (op.action === 'delete') {
              await db.query(
                `UPDATE missions SET deleted_at = $1, next_reminder_at = NULL, updated_at = $1
                 WHERE id = $2 AND user_id = $3`,
                [clientTs, op.entityId, req.user.id]
              );
            } else if (op.action === 'upsert') {
              const p = op.payload;
              if (existing.rows.length === 0) {
                await db.query(
                  `INSERT INTO missions (
                    id, user_id, name, status, deadline_at, consecutive_no_count,
                    consecutive_skip_count, next_reminder_at, created_at, updated_at
                  ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $9)`,
                  [
                    op.entityId,
                    req.user.id,
                    p.name || 'Untitled Mission',
                    p.status || 'active',
                    p.deadlineAt ? new Date(p.deadlineAt) : null,
                    p.consecutiveNoCount || 0,
                    p.consecutiveSkipCount || 0,
                    p.nextReminderAt ? new Date(p.nextReminderAt) : null,
                    clientTs,
                  ]
                );
                await db.query(
                  `INSERT INTO mission_settings (
                    mission_id, reminder_interval_seconds, retry_interval_seconds,
                    max_retries, pause_on_consecutive_no, pause_on_consecutive_skip,
                    created_at, updated_at
                  ) VALUES ($1, $2, $3, $4, $5, $6, $7, $7)`,
                  [
                    op.entityId,
                    p.reminderIntervalSeconds || 3600,
                    p.retryIntervalSeconds || 900,
                    p.maxRetries || 3,
                    p.pauseOnConsecutiveNo || 3,
                    p.pauseOnConsecutiveSkip || 3,
                    clientTs,
                  ]
                );
              } else {
                await db.query(
                  `UPDATE missions
                   SET name = COALESCE($1, name),
                       status = COALESCE($2, status),
                       consecutive_no_count = COALESCE($3, consecutive_no_count),
                       consecutive_skip_count = COALESCE($4, consecutive_skip_count),
                       updated_at = $5
                   WHERE id = $6 AND user_id = $7`,
                  [
                    p.name ?? null,
                    p.status ?? null,
                    p.consecutiveNoCount ?? null,
                    p.consecutiveSkipCount ?? null,
                    clientTs,
                    op.entityId,
                    req.user.id,
                  ]
                );
              }
            }
          } else if (op.entityType === 'task') {
            const existing = await db.query(
              `SELECT user_id, updated_at FROM tasks WHERE id = $1`,
              [op.entityId]
            );
            if (existing.rows.length > 0 && existing.rows[0].user_id !== req.user.id) {
              continue; // strict user isolation
            }
            if (
              existing.rows.length > 0 &&
              new Date(existing.rows[0].updated_at) > clientTs
            ) {
              conflicts.push({ operationId: op.operationId, entityId: op.entityId, resolution: 'server_wins' });
            } else if (op.action === 'delete') {
              await db.query(
                `UPDATE tasks SET deleted_at = $1, updated_at = $1
                 WHERE id = $2 AND user_id = $3`,
                [clientTs, op.entityId, req.user.id]
              );
            } else if (op.action === 'upsert') {
              const p = op.payload;
              if (existing.rows.length === 0) {
                const missionOwner = await db.query(
                  `SELECT id FROM missions WHERE id = $1 AND user_id = $2`,
                  [p.missionId, req.user.id]
                );
                if (missionOwner.rows.length > 0) {
                  await db.query(
                    `INSERT INTO tasks (
                      id, mission_id, user_id, parent_task_id, title, notes, position, status, created_at, updated_at
                    ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $9)`,
                    [
                      op.entityId,
                      p.missionId,
                      req.user.id,
                      p.parentTaskId || null,
                      p.title || 'Untitled Task',
                      p.notes || null,
                      p.position ?? 0,
                      p.status || 'pending',
                      clientTs,
                    ]
                  );
                }
              } else {
                await db.query(
                  `UPDATE tasks
                   SET title = COALESCE($1, title),
                       notes = COALESCE($2, notes),
                       position = COALESCE($3, position),
                       status = COALESCE($4, status),
                       updated_at = $5
                   WHERE id = $6 AND user_id = $7`,
                  [
                    p.title ?? null,
                    p.notes ?? null,
                    p.position ?? null,
                    p.status ?? null,
                    clientTs,
                    op.entityId,
                    req.user.id,
                  ]
                );
              }
            }
          }

          await db.query(
            `INSERT INTO applied_sync_operations (operation_id, user_id, device_id, entity_type, entity_id, applied_at)
             VALUES ($1, $2, $3, $4, $5, $6)`,
            [op.operationId, req.user.id, deviceId, op.entityType, op.entityId, now]
          );
          appliedOperationIds.push(op.operationId);
        }

        const since = lastSyncedAt ? new Date(lastSyncedAt) : new Date(0);
        const missionsChanged = await db.query(
          `SELECT m.*, ms.reminder_interval_seconds, ms.retry_interval_seconds,
                  ms.max_retries, ms.pause_on_consecutive_no, ms.pause_on_consecutive_skip
           FROM missions m
           JOIN mission_settings ms ON ms.mission_id = m.id
           WHERE m.user_id = $1 AND m.updated_at > $2`,
          [req.user.id, since]
        );
        const tasksChanged = await db.query(
          `SELECT * FROM tasks WHERE user_id = $1 AND updated_at > $2`,
          [req.user.id, since]
        );

        const existingDevice = await db.query(
          `SELECT id FROM device_sync_state WHERE user_id = $1 AND device_id = $2`,
          [req.user.id, deviceId]
        );
        if (existingDevice.rows.length === 0) {
          await db.query(
            `INSERT INTO device_sync_state (user_id, device_id, last_synced_at, created_at, updated_at)
             VALUES ($1, $2, $3, $3, $3)`,
            [req.user.id, deviceId, now]
          );
        } else {
          await db.query(
            `UPDATE device_sync_state SET last_synced_at = $1, updated_at = $1
             WHERE user_id = $2 AND device_id = $3`,
            [now, req.user.id, deviceId]
          );
        }

        await db.query('COMMIT');

        return res.status(200).json({
          syncedAt: now.toISOString(),
          appliedOperationIds,
          skippedDuplicateIds,
          conflicts,
          changes: {
            missions: missionsChanged.rows,
            tasks: tasksChanged.rows,
          },
        });
      } catch (err) {
        await db.query('ROLLBACK');
        throw err;
      }
    } catch (err) {
      return next(err);
    }
  });

  return router;
}

module.exports = { createSyncRouter };
