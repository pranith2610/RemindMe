const express = require('express');

function createHealthRouter(db) {
  const router = express.Router();

  router.get('/health', async (_req, res, next) => {
    try {
      await db.query('SELECT 1 AS ok');
      res.status(200).json({
        status: 'ok',
        service: 'remindme-api',
        database: 'connected',
        timestamp: new Date().toISOString(),
      });
    } catch (err) {
      next(err);
    }
  });

  return router;
}

module.exports = { createHealthRouter };
