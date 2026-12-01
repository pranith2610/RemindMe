const { Pool } = require('pg');
const config = require('../config/env');

function createPool(connectionString = config.databaseUrl) {
  const isLocal =
    connectionString.includes('localhost') ||
    connectionString.includes('127.0.0.1');

  return new Pool({
    connectionString,
    ssl: isLocal ? false : { rejectUnauthorized: false },
  });
}

module.exports = { createPool };
