const express = require('express');
const { requireAuth } = require('../middleware/auth');

function createHistoryRouter(db) {
  const router = express.Router();
  router.use(requireAuth);

  router.get('/history', async (req, res, next) => {
    const limit = Math.min(Math.max(Number(req.query.limit || 50), 1), 200);
    try {
      const rowsRes = await db.query(
        `SELECT h.id, h.task_id, h.mission_id, h.action, h.source, h.occurred_at, h.metadata,
                t.title AS task_title, m.name AS mission_name
         FROM task_completion_history h
         JOIN tasks t ON t.id = h.task_id
         JOIN missions m ON m.id = h.mission_id
         WHERE h.user_id = $1
         ORDER BY h.occurred_at DESC
         LIMIT $2`,
        [req.user.id, limit]
      );
      return res.status(200).json({
        history: rowsRes.rows.map((r) => ({
          id: r.id,
          taskId: r.task_id,
          taskTitle: r.task_title,
          missionId: r.mission_id,
          missionName: r.mission_name,
          action: r.action,
          source: r.source,
          occurredAt: r.occurred_at,
          metadata: r.metadata,
        })),
      });
    } catch (err) {
      return next(err);
    }
  });

  router.get('/missions/:id/history', async (req, res, next) => {
    try {
      const mRes = await db.query(
        `SELECT id FROM missions WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL`,
        [req.params.id, req.user.id]
      );
      if (mRes.rows.length === 0) {
        return res.status(404).json({ error: 'Mission not found' });
      }

      const rowsRes = await db.query(
        `SELECT h.id, h.task_id, h.mission_id, h.action, h.source, h.occurred_at, h.metadata,
                t.title AS task_title
         FROM task_completion_history h
         JOIN tasks t ON t.id = h.task_id
         WHERE h.mission_id = $1 AND h.user_id = $2
         ORDER BY h.occurred_at DESC`,
        [req.params.id, req.user.id]
      );
      return res.status(200).json({
        history: rowsRes.rows.map((r) => ({
          id: r.id,
          taskId: r.task_id,
          taskTitle: r.task_title,
          missionId: r.mission_id,
          action: r.action,
          source: r.source,
          occurredAt: r.occurred_at,
          metadata: r.metadata,
        })),
      });
    } catch (err) {
      return next(err);
    }
  });

  return router;
}

module.exports = { createHistoryRouter };
