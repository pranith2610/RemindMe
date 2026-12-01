-- Enforce composite mission ownership (tasks.user_id must equal missions.user_id)
-- and add indexes for offline synchronization queries.

ALTER TABLE missions
  ADD CONSTRAINT uq_missions_id_user UNIQUE (id, user_id);

ALTER TABLE tasks
  ADD CONSTRAINT fk_tasks_mission_owner
  FOREIGN KEY (mission_id, user_id)
  REFERENCES missions (id, user_id)
  ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_missions_user_updated
  ON missions (user_id, updated_at);

CREATE INDEX IF NOT EXISTS idx_tasks_user_updated
  ON tasks (user_id, updated_at);

CREATE INDEX IF NOT EXISTS idx_device_sync_user_device
  ON device_sync_state (user_id, device_id);
