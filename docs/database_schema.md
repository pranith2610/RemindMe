# RemindMe PostgreSQL Database Schema

All cloud database access goes exclusively through the Node.js / Express REST API (`backend/`). The Flutter application never holds PostgreSQL credentials or connects directly to PostgreSQL.

## Migration Files

- [001_initial_schema.sql](file:///c:/Users/Asus/Music/the%20projects/RemindMe/backend/src/db/migrations/001_initial_schema.sql) — Core tables, UUID PKs, check constraints, and indexes.
- [002_ownership_and_sync_indexes.sql](file:///c:/Users/Asus/Music/the%20projects/RemindMe/backend/src/db/migrations/002_ownership_and_sync_indexes.sql) — Composite mission-ownership foreign key (`fk_tasks_mission_owner`) and sync delta indexes.
- Migration runner: [migrate.js](file:///c:/Users/Asus/Music/the%20projects/RemindMe/backend/src/db/migrate.js) (`npm --prefix backend run migrate`).

## Entity-Relationship Overview

```mermaid
erDiagram
    users ||--o| user_preferences : "has"
    users ||--o{ refresh_tokens : "sessions"
    users ||--o{ missions : "owns"
    users ||--o{ device_sync_state : "syncs"
    missions ||--|| mission_settings : "configures"
    missions ||--o{ tasks : "contains"
    tasks ||--o{ tasks : "subtasks (parent_task_id)"
    tasks ||--o{ task_completion_history : "logs"
    missions ||--o{ notification_history : "schedules"
```

## Tables & Relationships

1. **`users`**
   - PK: `id` (`UUID`, `gen_random_uuid()`).
   - Unique case-insensitive email index `idx_users_email_unique` (`WHERE deleted_at IS NULL`).
   - Stores `password_hash`, `email_verified`, verification/reset token hashes + expiries, `created_at`, `updated_at`, `deleted_at` (all `TIMESTAMPTZ` in UTC).

2. **`refresh_tokens`**
   - PK: `id` (`UUID`). FK: `user_id -> users(id) ON DELETE CASCADE`.
   - Tracks persistent sessions per `device_id`, `expires_at`, and `revoked_at`.

3. **`user_preferences`**
   - PK/FK: `user_id -> users(id) ON DELETE CASCADE` (1-to-1 with `users`).
   - Stores `subtasks_enabled` (default `FALSE`), `sleep_mode_enabled`, `sleep_start_time`, `sleep_end_time`, `manual_sleep_active`, and `timezone` (for user-local Sleep Mode evaluation).

4. **`missions`**
   - PK: `id` (`UUID`). FK: `user_id -> users(id) ON DELETE CASCADE`.
   - Composite unique constraint `uq_missions_id_user (id, user_id)` used to guarantee task ownership.
   - `status` constrained to `('active', 'paused', 'completed')`.
   - Tracks `deadline_at`, `consecutive_no_count >= 0`, `consecutive_skip_count >= 0`, `next_reminder_at`, `remaining_countdown_ms >= 0`, `completed_at`, `deleted_at`.

5. **`mission_settings`**
   - PK/FK: `mission_id -> missions(id) ON DELETE CASCADE` (1-to-1 with `missions`).
   - Constraints: `reminder_interval_seconds > 0`, `retry_interval_seconds > 0`, `max_retries >= 1`, `pause_on_consecutive_no >= 1`, `pause_on_consecutive_skip >= 1`.

6. **`tasks`**
   - PK: `id` (`UUID`).
   - FKs:
     - `mission_id -> missions(id) ON DELETE CASCADE`
     - `user_id -> users(id) ON DELETE CASCADE`
     - `fk_tasks_mission_owner: (mission_id, user_id) -> missions(id, user_id) ON DELETE CASCADE` (prevents cross-user task attachment at the DB layer)
     - `parent_task_id -> tasks(id) ON DELETE CASCADE` (optional subtasks, up to 5 per mission when enabled)
   - `status` constrained to `('pending', 'completed', 'skipped')`, `position >= 0`.

7. **`task_completion_history`**
   - PK: `id` (`UUID`). FKs: `task_id`, `mission_id`, `user_id`.
   - Immutable audit log of `action` (`completed`, `reopened`, `skipped`, `no_response`) and `source` (`app`, `notification_yes`, `notification_no`, `system`).

8. **`notification_history`**
   - PK: `id` (`UUID`). FKs: `mission_id`, `task_id` (`ON DELETE SET NULL`), `user_id`.
   - Tracks `notification_type` (`reminder`, `retry`, `mission_completed`, `mission_paused`), `scheduled_for`, `delivered_at`, `action_taken` (`yes`, `no`, `dismissed`, `none`).

9. **`device_sync_state`** & **`applied_sync_operations`**
   - `device_sync_state`: `UNIQUE (user_id, device_id)` tracking `last_synced_at` and `last_cursor`.
   - `applied_sync_operations`: `operation_id` (`UUID` PK) guaranteeing idempotent replay of offline mutations without duplicating missions or tasks.

## Application + Database Validation

- **Maximum 100 tasks per mission & 5 subtasks per mission**: Enforced in [missions.js](file:///c:/Users/Asus/Music/the%20projects/RemindMe/backend/src/routes/missions.js) and [tasks.js](file:///c:/Users/Asus/Music/the%20projects/RemindMe/backend/src/routes/tasks.js). For production PostgreSQL deployments that also require a DB-level trigger guard, you can apply:
  ```sql
  CREATE OR REPLACE FUNCTION check_mission_task_limit() RETURNS TRIGGER AS $$
  BEGIN
    IF (SELECT COUNT(*) FROM tasks WHERE mission_id = NEW.mission_id AND deleted_at IS NULL) >= 100 THEN
      RAISE EXCEPTION 'Maximum 100 tasks allowed per mission';
    END IF;
    RETURN NEW;
  END;
  $$ LANGUAGE plpgsql;
  ```
- **User Isolation**: Every API route scopes queries by `req.user.id` from the verified JWT, backed by `fk_tasks_mission_owner` in SQL.
