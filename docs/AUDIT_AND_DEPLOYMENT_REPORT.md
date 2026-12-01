# RemindMe Application Audit, Deployment & Testing Report

## 1. Audit Summary & Honest Status

- **Backend (Node.js + Express + PostgreSQL)**: **Verified** via automated test suite (`14 / 14` tests passing across 6 suites using `pg-mem` in-memory PostgreSQL).
- **Mobile (Flutter + Dart + Riverpod + Drift)**: **Code authored, NOT compiled or executed locally** because `flutter`, `dart`, and `psql` are not installed on `PATH` in this Windows environment. Therefore, the project is **not yet ready to claim full end-to-end device/build completion** until the Flutter checks below are run on a workstation with Flutter SDK and PostgreSQL installed.

### Outstanding Issues Found During Audit

1. **Flutter Source Directory Location**: `mobile/lib` was moved under `mobile/test/lib` in the workspace, whereas `pubspec.yaml` and test imports (`package:remindme/...`) expect `mobile/lib/`. Move `mobile/test/lib` back to `mobile/lib` before running `flutter pub get`.
2. **Drift Code Generation Pending**: `app_database.g.dart` must be generated via `dart run build_runner build --delete-conflicting-outputs`.
3. **Android/iOS Runner Scaffolding Pending**: `flutter create .` has not been run inside `mobile/` to generate Gradle/Xcode build files (`android/build.gradle`, `ios/Runner.xcodeproj`).
4. **Live PostgreSQL & Device Notification Testing Pending**: Backend tests ran against `pg-mem`; live PostgreSQL (`psql`), Android 13/14 exact-alarm/boot-receiver behavior, and Flutter widget/unit tests (`flutter test`) remain unexecuted in this environment.
5. **Email Delivery Adapter**: Registration and password reset generate and hash tokens securely, but SMTP/email provider integration is not wired (tokens are returned in non-production responses only).

---

## 2. Database Migration Files

- [001_initial_schema.sql](file:///c:/Users/Asus/Music/the%20projects/RemindMe/backend/src/db/migrations/001_initial_schema.sql)
- [002_ownership_and_sync_indexes.sql](file:///c:/Users/Asus/Music/the%20projects/RemindMe/backend/src/db/migrations/002_ownership_and_sync_indexes.sql)
- Runner: [migrate.js](file:///c:/Users/Asus/Music/the%20projects/RemindMe/backend/src/db/migrate.js)
- Full Schema Documentation: [database_schema.md](file:///c:/Users/Asus/Music/the%20projects/RemindMe/docs/database_schema.md)

---

## 3. Environment Variable Documentation (`backend/.env`)

Reference template: [.env.example](file:///c:/Users/Asus/Music/the%20projects/RemindMe/backend/.env.example)

| Variable | Required | Default (Dev) | Description |
| --- | --- | --- | --- |
| `PORT` | No | `4000` | HTTP port for Express API |
| `NODE_ENV` | Yes (prod) | `development` | Set to `production` in deployment (enforces required secrets) |
| `DATABASE_URL` | Yes (prod) | `postgres://postgres:postgres@localhost:5432/remindme` | PostgreSQL connection URI |
| `JWT_ACCESS_SECRET` | Yes (prod) | dev fallback | Strong random secret (32+ chars) for signing access JWTs |
| `JWT_REFRESH_SECRET` | Yes (prod) | dev fallback | Strong random secret (32+ chars) for signing refresh JWTs |
| `JWT_ACCESS_TTL` | No | `15m` | Access token lifetime |
| `JWT_REFRESH_TTL` | No | `30d` | Refresh token lifetime |
| `APP_BASE_URL` | No | `http://localhost:4000` | Public API base URL |

---

## 4. Backend Deployment Instructions

1. Provision PostgreSQL 14+ and create the `remindme` database.
2. Copy `backend/.env.example` to `backend/.env` and set `NODE_ENV=production`, `DATABASE_URL`, `JWT_ACCESS_SECRET`, and `JWT_REFRESH_SECRET`.
3. Install dependencies and run migrations:
   ```bash
   cd backend
   npm ci --omit=dev
   npm run migrate
   npm start
   ```
4. Verify health: `GET /api/v1/health` should return `200 OK` with `"database": "connected"`.
5. API Reference: [api_reference.md](file:///c:/Users/Asus/Music/the%20projects/RemindMe/docs/api_reference.md).

---

## 5. Android Permissions & Notification Checklist

Configured in [AndroidManifest.xml](file:///c:/Users/Asus/Music/the%20projects/RemindMe/mobile/android/app/src/main/AndroidManifest.xml) and [notification_service.dart](file:///c:/Users/Asus/Music/the%20projects/RemindMe/mobile/test/lib/services/notification_service.dart):
- `POST_NOTIFICATIONS` (Android 13+ runtime prompt via `requestNotificationsPermission()`)
- `SCHEDULE_EXACT_ALARM` (Android 12/13/14+ prompt via `requestExactAlarmsPermission()`)
- `RECEIVE_BOOT_COMPLETED` + `ScheduledNotificationBootReceiver`
- `WAKE_LOCK` + `ActionBroadcastReceiver`

---

## 6. Testing Report

### Executed Locally (`npm --prefix backend test`)
- **Result**: **14 / 14 passed** across 6 test suites (`pg-mem`):
  - Stage 1: Idempotent migrations, FKs, check constraints, `/health` (3/3)
  - Stage 2: Registration, email verification, login, refresh token rotation, logout, password reset, preferences (3/3)
  - Stage 3: 3-active-mission limit (`pause_oldest` & `delete_mission`), subtasks toggle & 5-subtask cap, sequential completion, 3-skip pause, 3-NO pause, user isolation, `/sync` (4/4)
  - Stage 4: Profile update, dedicated `/missions/:id/settings`, `/history` isolation (1/1)
  - Stage 5: 100-task limit, edit, duplicate, pause, delete, reorder, skip-counter reset on completion, reopen (2/2)
  - Stage 6: Network retry deduplication, `server_wins` stale-client protection, cross-user `/sync` isolation (1/1)

### Pending Execution (Requires Flutter SDK & Android Emulator/Device)
- `flutter test` for [stage5_reminder_engine_test.dart](file:///c:/Users/Asus/Music/the%20projects/RemindMe/mobile/test/stage5_reminder_engine_test.dart) and [widget_12_screens_test.dart](file:///c:/Users/Asus/Music/the%20projects/RemindMe/mobile/test/widget_12_screens_test.dart)
- `flutter build apk --release` (Final application build)
- Manual device verification of background `YES`/`NO` notification actions, Sleep Mode wakeups, and reboot recovery.

---

## 7. User Setup Instructions

1. Restore `mobile/test/lib` to `mobile/lib` on your Flutter workstation.
2. Run:
   ```bash
   cd mobile
   flutter create .
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   flutter test
   flutter build apk --release --dart-define=REMINDME_API_URL=https://your-api-domain/api/v1
   ```
