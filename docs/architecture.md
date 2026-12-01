# RemindMe Architecture Overview

## System Components

1. **Mobile App (`mobile/`)** — Flutter + Dart + Riverpod + Drift (SQLite) + `flutter_local_notifications`
   - Local-first: all mission/task reads and writes commit immediately to local SQLite.
   - Offline queue: `pending_sync_ops` records mutations with idempotent `operation_id` UUIDs.
   - Independent per-mission reminder engine + Sleep Mode scheduler.
   - Secure credential storage (`flutter_secure_storage`) for JWT access/refresh tokens.

2. **Backend API (`backend/`)** — Node.js + Express.js + PostgreSQL
   - Never exposes database credentials to the mobile app.
   - Enforces user-level isolation (`user_id` from verified JWT) on every operation.
   - Normalized PostgreSQL schema with UTC timestamps and soft deletes where appropriate.

## Confirmed Product Rules

- **Active Mission Limit**: Up to 3 active missions simultaneously, each with its own independent reminder schedule. Creating/activating a 4th mission prompts the user to either delete an existing mission or automatically pause the oldest (1st created) active mission.
- **Subtasks**: Controlled by an `Enable Subtasks` toggle in Settings. When enabled, up to 5 subtasks are allowed across an entire mission.
- **Sequential Queue & Skip/NO Rules**: 3 consecutive `NO` responses or 3 consecutive `Skip` actions automatically pause the mission until manually reactivated. Completing a task resets consecutive counters.
