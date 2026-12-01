const express = require('express');
const helmet = require('helmet');
const cors = require('cors');
const { createHealthRouter } = require('./routes/health');
const { createAuthRouter } = require('./routes/auth');
const { createPreferencesRouter } = require('./routes/preferences');
const { createMissionsRouter } = require('./routes/missions');
const { createTasksRouter } = require('./routes/tasks');
const { createSyncRouter } = require('./routes/sync');
const { createHistoryRouter } = require('./routes/history');

function createApp({ db }) {
  const app = express();

  app.use(helmet());
  app.use(cors());
  app.use(express.json({ limit: '1mb' }));

  app.use('/api/v1', createHealthRouter(db));
  app.use('/api/v1/auth', createAuthRouter(db));
  app.use('/api/v1/preferences', createPreferencesRouter(db));
  app.use('/api/v1/missions', createMissionsRouter(db));
  app.use('/api/v1', createTasksRouter(db));
  app.use('/api/v1/sync', createSyncRouter(db));
  app.use('/api/v1', createHistoryRouter(db));

  app.use((_req, res) => {
    res.status(404).json({ error: 'Not found' });
  });

  app.use((err, _req, res, _next) => {
    const status = err.status || 500;
    const body = {
      error: status >= 500 ? 'Internal server error' : err.message,
    };
    if (status < 500 && err.details) {
      body.details = err.details;
    }
    res.status(status).json(body);
  });

  return app;
}

module.exports = { createApp };
