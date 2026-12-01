# RemindMe REST API Reference

Base URL: `/api/v1`

All authenticated routes require `Authorization: Bearer <accessToken>` and enforce strict user-level isolation (`req.user.id`).

## Health
- `GET /health` — Verifies API and PostgreSQL connectivity.

## Authentication & User Profile
- `POST /auth/register` — Register (`fullName`, `email`, `password`, optional `deviceId`, `timezone`). Returns `201` with `user`, `accessToken`, `refreshToken`.
- `POST /auth/login` — Login (`email`, `password`, optional `deviceId`). Returns `200` with `user`, `accessToken`, `refreshToken`.
- `POST /auth/refresh` — Rotate `refreshToken` and issue new `accessToken` + `refreshToken`.
- `POST /auth/logout` — Revoke `refreshToken`.
- `POST /auth/verify-email` — Verify email with `token`.
- `POST /auth/resend-verification` *(auth)* — Regenerate email verification token.
- `POST /auth/forgot-password` — Generate password reset token for `email`.
- `POST /auth/reset-password` — Reset password with `token` and `newPassword`, revoking active refresh tokens.
- `GET /auth/me` *(auth)* — Return current user profile and `user_preferences`.
- `PATCH /auth/me` *(auth)* — Update user profile (`fullName`).

## User Preferences
- `GET /preferences` *(auth)* — Fetch `subtasksEnabled`, `sleepModeEnabled`, `sleepStartTime`, `sleepEndTime`, `manualSleepActive`, `timezone`.
- `PATCH /preferences` *(auth)* — Update any preference field.

## Missions & Reminder Settings
- `GET /missions` *(auth)* — List user missions (`?status=active|paused|completed`) with settings and tasks.
- `GET /missions/:id` *(auth)* — Get mission details, settings, and tasks.
- `POST /missions` *(auth)* — Create active mission (enforces max 3 active missions with `409 ACTIVE_MISSION_LIMIT_REACHED` or `overflowAction: 'pause_oldest' | 'delete_mission'`; max 100 tasks; max 5 subtasks when `subtasksEnabled` is true).
- `PATCH /missions/:id` *(auth)* — Edit mission name, deadline, or settings.
- `GET /missions/:id/settings` *(auth)* — Fetch per-mission reminder settings.
- `PATCH /missions/:id/settings` *(auth)* — Update `reminderIntervalSeconds`, `retryIntervalSeconds`, `maxRetries`, `pauseOnConsecutiveNo`, `pauseOnConsecutiveSkip`.
- `POST /missions/:id/pause` *(auth)* — Pause an active mission.
- `POST /missions/:id/reactivate` *(auth)* — Reactivate a paused mission (enforces 3-active-mission limit).
- `POST /missions/:id/duplicate` *(auth)* — Duplicate a mission and its tasks.
- `DELETE /missions/:id` *(auth)* — Soft-delete a mission and its tasks.

## Tasks
- `POST /missions/:missionId/tasks` *(auth)* — Add task or subtask (`parentTaskId`) to a mission.
- `POST /missions/:missionId/tasks/reorder` *(auth)* — Reorder tasks (`orderedTaskIds`).
- `PATCH /tasks/:id` *(auth)* — Edit task `title` / `notes`.
- `DELETE /tasks/:id` *(auth)* — Soft-delete task (and its subtasks).
- `POST /tasks/:id/complete` *(auth)* — Complete task (`source: 'app' | 'notification_yes'`), reset consecutive counters, advance or complete mission.
- `POST /tasks/:id/reopen` *(auth)* — Reopen task to `pending`.
- `POST /tasks/:id/skip` *(auth)* — Skip task (pauses mission after 3 consecutive skips).
- `POST /tasks/:id/no` *(auth)* — Record `NO` notification response (schedules retry or pauses after 3 consecutive NOs).

## Completion History
- `GET /history` *(auth)* — List task completion/skip/reopen/no_response history for the authenticated user.
- `GET /missions/:id/history` *(auth)* — List completion history for a specific mission owned by the authenticated user.

## Offline Synchronization
- `POST /sync` *(auth)* — Idempotently apply `operations` (deduplicated via `applied_sync_operations`), resolve conflicts (`server_wins` when server `updated_at > clientUpdatedAt`), and return server changes since `lastSyncedAt`.
