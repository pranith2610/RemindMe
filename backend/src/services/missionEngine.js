const MAX_ACTIVE_MISSIONS = 3;
const MAX_TASKS_PER_MISSION = 100;
const MAX_SUBTASKS_PER_MISSION = 5;

class AppError extends Error {
  constructor(status, message, details = undefined) {
    super(message);
    this.status = status;
    this.details = details;
  }
}

async function ensureActiveMissionSlot(db, userId, { overflowAction, replaceMissionId } = {}) {
  const activeRes = await db.query(
    `SELECT id, name, created_at
     FROM missions
     WHERE user_id = $1 AND status = 'active' AND deleted_at IS NULL
     ORDER BY created_at ASC`,
    [userId]
  );

  if (activeRes.rows.length < MAX_ACTIVE_MISSIONS) {
    return { pausedMissionId: null, deletedMissionId: null };
  }

  const oldest = activeRes.rows[0];
  if (overflowAction === 'pause_oldest') {
    await db.query(
      `UPDATE missions
       SET status = 'paused', next_reminder_at = NULL, updated_at = $1
       WHERE id = $2 AND user_id = $3`,
      [new Date(), oldest.id, userId]
    );
    return { pausedMissionId: oldest.id, deletedMissionId: null };
  }

  if (overflowAction === 'delete_mission' && replaceMissionId) {
    const targetRes = await db.query(
      `SELECT id FROM missions
       WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL`,
      [replaceMissionId, userId]
    );
    if (targetRes.rows.length === 0) {
      throw new AppError(404, 'Mission to delete was not found');
    }
    const now = new Date();
    await db.query(
      `UPDATE missions SET deleted_at = $1, next_reminder_at = NULL, updated_at = $1
       WHERE id = $2 AND user_id = $3`,
      [now, replaceMissionId, userId]
    );
    await db.query(
      `UPDATE tasks SET deleted_at = $1, updated_at = $1
       WHERE mission_id = $2 AND user_id = $3 AND deleted_at IS NULL`,
      [now, replaceMissionId, userId]
    );
    return { pausedMissionId: null, deletedMissionId: replaceMissionId };
  }

  throw new AppError(409, 'ACTIVE_MISSION_LIMIT_REACHED', {
    activeCount: activeRes.rows.length,
    maxActiveMissions: MAX_ACTIVE_MISSIONS,
    oldestActiveMission: {
      id: oldest.id,
      name: oldest.name,
      createdAt: oldest.created_at,
    },
  });
}

async function validateSubtaskAllowance(db, userId, missionId, incomingSubtaskCount = 1) {
  const prefRes = await db.query(
    `SELECT subtasks_enabled FROM user_preferences WHERE user_id = $1`,
    [userId]
  );
  const enabled = prefRes.rows[0]?.subtasks_enabled === true;
  if (!enabled) {
    throw new AppError(403, 'Subtasks are disabled in user settings');
  }

  const countRes = await db.query(
    `SELECT COUNT(*)::int AS cnt
     FROM tasks
     WHERE mission_id = $1 AND user_id = $2 AND parent_task_id IS NOT NULL AND deleted_at IS NULL`,
    [missionId, userId]
  );
  const currentCount = Number(countRes.rows[0]?.cnt || 0);
  if (currentCount + incomingSubtaskCount > MAX_SUBTASKS_PER_MISSION) {
    throw new AppError(
      400,
      `Subtask limit exceeded: maximum ${MAX_SUBTASKS_PER_MISSION} subtasks allowed per mission`
    );
  }
}

async function completeTaskAndAdvance(db, userId, taskId, source = 'app') {
  const now = new Date();
  const taskRes = await db.query(
    `SELECT t.id, t.mission_id, t.status, m.status AS mission_status,
            ms.reminder_interval_seconds
     FROM tasks t
     JOIN missions m ON m.id = t.mission_id
     JOIN mission_settings ms ON ms.mission_id = m.id
     WHERE t.id = $1 AND t.user_id = $2 AND t.deleted_at IS NULL AND m.deleted_at IS NULL`,
    [taskId, userId]
  );
  if (taskRes.rows.length === 0) {
    throw new AppError(404, 'Task not found');
  }
  const task = taskRes.rows[0];

  await db.query(
    `UPDATE tasks
     SET status = 'completed', completed_at = $1, updated_at = $1
     WHERE id = $2 AND user_id = $3`,
    [now, taskId, userId]
  );

  await db.query(
    `INSERT INTO task_completion_history (task_id, mission_id, user_id, action, source, occurred_at)
     VALUES ($1, $2, $3, 'completed', $4, $5)`,
    [taskId, task.mission_id, userId, source, now]
  );

  const pendingRes = await db.query(
    `SELECT COUNT(*)::int AS cnt
     FROM tasks
     WHERE mission_id = $1 AND user_id = $2 AND status = 'pending' AND deleted_at IS NULL`,
    [task.mission_id, userId]
  );
  const pendingCount = Number(pendingRes.rows[0]?.cnt || 0);

  if (pendingCount === 0) {
    await db.query(
      `UPDATE missions
       SET status = 'completed',
           completed_at = $1,
           consecutive_no_count = 0,
           consecutive_skip_count = 0,
           next_reminder_at = NULL,
           remaining_countdown_ms = NULL,
           updated_at = $1
       WHERE id = $2 AND user_id = $3`,
      [now, task.mission_id, userId]
    );
    return { missionCompleted: true, nextReminderAt: null };
  }

  const nextReminderAt = new Date(now.getTime() + task.reminder_interval_seconds * 1000);
  await db.query(
    `UPDATE missions
     SET consecutive_no_count = 0,
         consecutive_skip_count = 0,
         next_reminder_at = $1,
         remaining_countdown_ms = NULL,
         updated_at = $2
     WHERE id = $3 AND user_id = $4`,
    [nextReminderAt, now, task.mission_id, userId]
  );
  return { missionCompleted: false, nextReminderAt };
}

async function skipTaskAndAdvance(db, userId, taskId, source = 'app') {
  const now = new Date();
  const taskRes = await db.query(
    `SELECT t.id, t.mission_id, m.consecutive_skip_count,
            ms.pause_on_consecutive_skip, ms.reminder_interval_seconds
     FROM tasks t
     JOIN missions m ON m.id = t.mission_id
     JOIN mission_settings ms ON ms.mission_id = m.id
     WHERE t.id = $1 AND t.user_id = $2 AND t.deleted_at IS NULL AND m.deleted_at IS NULL`,
    [taskId, userId]
  );
  if (taskRes.rows.length === 0) {
    throw new AppError(404, 'Task not found');
  }
  const row = taskRes.rows[0];
  const nextSkipCount = Number(row.consecutive_skip_count) + 1;
  const shouldPause = nextSkipCount >= Number(row.pause_on_consecutive_skip || 3);

  await db.query(
    `UPDATE tasks
     SET status = 'skipped', skipped_at = $1, updated_at = $1
     WHERE id = $2 AND user_id = $3`,
    [now, taskId, userId]
  );

  await db.query(
    `INSERT INTO task_completion_history (task_id, mission_id, user_id, action, source, occurred_at)
     VALUES ($1, $2, $3, 'skipped', $4, $5)`,
    [taskId, row.mission_id, userId, source, now]
  );

  const nextStatus = shouldPause ? 'paused' : 'active';
  const nextReminderAt = shouldPause
    ? null
    : new Date(now.getTime() + row.reminder_interval_seconds * 1000);

  await db.query(
    `UPDATE missions
     SET consecutive_skip_count = $1,
         status = $2,
         next_reminder_at = $3,
         updated_at = $4
     WHERE id = $5 AND user_id = $6`,
    [nextSkipCount, nextStatus, nextReminderAt, now, row.mission_id, userId]
  );

  return {
    consecutiveSkipCount: nextSkipCount,
    missionPaused: shouldPause,
    nextReminderAt,
  };
}

async function recordNoResponse(db, userId, taskId, source = 'notification_no') {
  const now = new Date();
  const taskRes = await db.query(
    `SELECT t.id, t.mission_id, m.consecutive_no_count,
            ms.pause_on_consecutive_no, ms.retry_interval_seconds
     FROM tasks t
     JOIN missions m ON m.id = t.mission_id
     JOIN mission_settings ms ON ms.mission_id = m.id
     WHERE t.id = $1 AND t.user_id = $2 AND t.deleted_at IS NULL AND m.deleted_at IS NULL`,
    [taskId, userId]
  );
  if (taskRes.rows.length === 0) {
    throw new AppError(404, 'Task not found');
  }
  const row = taskRes.rows[0];
  const nextNoCount = Number(row.consecutive_no_count) + 1;
  const shouldPause = nextNoCount >= Number(row.pause_on_consecutive_no || 3);

  await db.query(
    `INSERT INTO task_completion_history (task_id, mission_id, user_id, action, source, occurred_at)
     VALUES ($1, $2, $3, 'no_response', $4, $5)`,
    [taskId, row.mission_id, userId, source, now]
  );

  const nextStatus = shouldPause ? 'paused' : 'active';
  const nextReminderAt = shouldPause
    ? null
    : new Date(now.getTime() + row.retry_interval_seconds * 1000);

  await db.query(
    `UPDATE missions
     SET consecutive_no_count = $1,
         status = $2,
         next_reminder_at = $3,
         updated_at = $4
     WHERE id = $5 AND user_id = $6`,
    [nextNoCount, nextStatus, nextReminderAt, now, row.mission_id, userId]
  );

  return {
    consecutiveNoCount: nextNoCount,
    missionPaused: shouldPause,
    nextReminderAt,
  };
}

module.exports = {
  MAX_ACTIVE_MISSIONS,
  MAX_TASKS_PER_MISSION,
  MAX_SUBTASKS_PER_MISSION,
  AppError,
  ensureActiveMissionSlot,
  validateSubtaskAllowance,
  completeTaskAndAdvance,
  skipTaskAndAdvance,
  recordNoResponse,
};
