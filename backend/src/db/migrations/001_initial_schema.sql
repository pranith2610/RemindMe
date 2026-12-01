-- RemindMe Initial PostgreSQL Schema
-- All timestamps stored in UTC (TIMESTAMPTZ). User-local time zones are stored in user_preferences.

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(255) NOT NULL,
  password_hash TEXT NOT NULL,
  email_verified BOOLEAN NOT NULL DEFAULT FALSE,
  verification_token_hash TEXT,
  verification_expires_at TIMESTAMPTZ,
  reset_token_hash TEXT,
  reset_expires_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMPTZ
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_email_unique
  ON users (LOWER(email))
  WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS refresh_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL,
  device_id VARCHAR(128),
  expires_at TIMESTAMPTZ NOT NULL,
  revoked_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_refresh_tokens_user_id ON refresh_tokens(user_id);

CREATE TABLE IF NOT EXISTS user_preferences (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  subtasks_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  sleep_mode_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  sleep_start_time TIME NOT NULL DEFAULT '22:30:00',
  sleep_end_time TIME NOT NULL DEFAULT '07:00:00',
  manual_sleep_active BOOLEAN NOT NULL DEFAULT FALSE,
  timezone VARCHAR(64) NOT NULL DEFAULT 'UTC',
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS missions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name VARCHAR(160) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'active'
    CHECK (status IN ('active', 'paused', 'completed')),
  deadline_at TIMESTAMPTZ,
  consecutive_no_count INTEGER NOT NULL DEFAULT 0 CHECK (consecutive_no_count >= 0),
  consecutive_skip_count INTEGER NOT NULL DEFAULT 0 CHECK (consecutive_skip_count >= 0),
  next_reminder_at TIMESTAMPTZ,
  remaining_countdown_ms BIGINT CHECK (remaining_countdown_ms IS NULL OR remaining_countdown_ms >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  completed_at TIMESTAMPTZ,
  deleted_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_missions_user_status
  ON missions(user_id, status)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_missions_user_created
  ON missions(user_id, created_at)
  WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS mission_settings (
  mission_id UUID PRIMARY KEY REFERENCES missions(id) ON DELETE CASCADE,
  reminder_interval_seconds INTEGER NOT NULL CHECK (reminder_interval_seconds > 0),
  retry_interval_seconds INTEGER NOT NULL CHECK (retry_interval_seconds > 0),
  max_retries INTEGER NOT NULL DEFAULT 3 CHECK (max_retries >= 1),
  pause_on_consecutive_no INTEGER NOT NULL DEFAULT 3 CHECK (pause_on_consecutive_no >= 1),
  pause_on_consecutive_skip INTEGER NOT NULL DEFAULT 3 CHECK (pause_on_consecutive_skip >= 1),
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mission_id UUID NOT NULL REFERENCES missions(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  parent_task_id UUID REFERENCES tasks(id) ON DELETE CASCADE,
  title VARCHAR(240) NOT NULL,
  notes TEXT,
  position INTEGER NOT NULL DEFAULT 0 CHECK (position >= 0),
  status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'completed', 'skipped')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  completed_at TIMESTAMPTZ,
  skipped_at TIMESTAMPTZ,
  deleted_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_tasks_mission_position
  ON tasks(mission_id, position)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_tasks_user_id
  ON tasks(user_id)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_tasks_parent_id
  ON tasks(parent_task_id)
  WHERE deleted_at IS NULL AND parent_task_id IS NOT NULL;

CREATE TABLE IF NOT EXISTS task_completion_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
  mission_id UUID NOT NULL REFERENCES missions(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  action VARCHAR(32) NOT NULL
    CHECK (action IN ('completed', 'reopened', 'skipped', 'no_response')),
  source VARCHAR(32) NOT NULL
    CHECK (source IN ('app', 'notification_yes', 'notification_no', 'system')),
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  metadata JSONB
);

CREATE INDEX IF NOT EXISTS idx_task_history_mission_occurred
  ON task_completion_history(mission_id, occurred_at DESC);

CREATE INDEX IF NOT EXISTS idx_task_history_user_id
  ON task_completion_history(user_id);

CREATE TABLE IF NOT EXISTS notification_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mission_id UUID NOT NULL REFERENCES missions(id) ON DELETE CASCADE,
  task_id UUID REFERENCES tasks(id) ON DELETE SET NULL,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  notification_type VARCHAR(32) NOT NULL
    CHECK (notification_type IN ('reminder', 'retry', 'mission_completed', 'mission_paused')),
  scheduled_for TIMESTAMPTZ NOT NULL,
  delivered_at TIMESTAMPTZ,
  action_taken VARCHAR(20) NOT NULL DEFAULT 'none'
    CHECK (action_taken IN ('yes', 'no', 'dismissed', 'none')),
  acted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_notification_history_user_scheduled
  ON notification_history(user_id, scheduled_for DESC);

CREATE TABLE IF NOT EXISTS device_sync_state (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  device_id VARCHAR(128) NOT NULL,
  last_synced_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_cursor BIGINT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (user_id, device_id)
);

CREATE TABLE IF NOT EXISTS applied_sync_operations (
  operation_id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  device_id VARCHAR(128) NOT NULL,
  entity_type VARCHAR(32) NOT NULL,
  entity_id UUID NOT NULL,
  applied_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_applied_sync_ops_user
  ON applied_sync_operations(user_id, applied_at DESC);
