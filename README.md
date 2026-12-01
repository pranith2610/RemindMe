# RemindMe

A simple, mission-based task reminder application with local-first SQLite (Drift) storage, actionable local notifications, Sleep Mode, and a Node.js + Express + PostgreSQL cloud sync backend.

## Project Structure

- `backend/` — Node.js + Express.js REST API and PostgreSQL migrations
- `mobile/` — Flutter + Dart + Riverpod + Drift mobile application
- `docs/` — Architecture notes

## Running the Backend

1. Configure `backend/.env` from `backend/.env.example`.
2. Run PostgreSQL migrations:
   ```bash
   cd backend
   npm install
   npm run migrate
   npm start
   ```
3. Run the backend test suite (uses `pg-mem` in-memory PostgreSQL):
   ```bash
   npm --prefix backend test
   ```

## Running the Flutter Mobile App

1. Ensure Flutter SDK (>= 3.4) is installed and on `PATH`.
2. Generate Drift database bindings and run tests:
   ```bash
   cd mobile
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   flutter test
   flutter run --dart-define=REMINDME_API_URL=http://10.0.2.2:4000/api/v1
   ```
