const crypto = require('crypto');
const { newDb } = require('pg-mem');
const { runMigrations } = require('../../src/db/migrate');

async function createTestDb() {
  const mem = newDb({ autoCreateForeignKeyIndices: true });

  mem.public.registerFunction({
    name: 'gen_random_uuid',
    returns: mem.public.getType('uuid'),
    implementation: () => crypto.randomUUID(),
    impure: true,
  });

  const { Pool } = mem.adapters.createPg();
  const pool = new Pool();
  await runMigrations(pool);
  return { mem, pool };
}

module.exports = { createTestDb };
