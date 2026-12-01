import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class UserPreferencesTable extends Table {
  @override
  String get tableName => 'user_preferences';

  TextColumn get userId => text()();
  BoolColumn get subtasksEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get sleepModeEnabled => boolean().withDefault(const Constant(false))();
  TextColumn get sleepStartTime => text().withDefault(const Constant('22:30'))();
  TextColumn get sleepEndTime => text().withDefault(const Constant('07:00'))();
  BoolColumn get manualSleepActive => boolean().withDefault(const Constant(false))();
  TextColumn get timezone => text().withDefault(const Constant('UTC'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {userId};
}

class Missions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  DateTimeColumn get deadlineAt => dateTime().nullable()();
  IntColumn get consecutiveNoCount => integer().withDefault(const Constant(0))();
  IntColumn get consecutiveSkipCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextReminderAt => dateTime().nullable()();
  IntColumn get remainingCountdownMs => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class MissionSettingsTable extends Table {
  @override
  String get tableName => 'mission_settings';

  TextColumn get missionId => text()();
  IntColumn get reminderIntervalSeconds => integer()();
  IntColumn get retryIntervalSeconds => integer()();
  IntColumn get maxRetries => integer().withDefault(const Constant(3))();
  IntColumn get pauseOnConsecutiveNo => integer().withDefault(const Constant(3))();
  IntColumn get pauseOnConsecutiveSkip => integer().withDefault(const Constant(3))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {missionId};
}

class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get missionId => text()();
  TextColumn get userId => text()();
  TextColumn get parentTaskId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get notes => text().nullable()();
  IntColumn get position => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get skippedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class TaskCompletionHistory extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text()();
  TextColumn get missionId => text()();
  TextColumn get userId => text()();
  TextColumn get action => text()();
  TextColumn get source => text()();
  DateTimeColumn get occurredAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class NotificationHistory extends Table {
  TextColumn get id => text()();
  TextColumn get missionId => text()();
  TextColumn get taskId => text().nullable()();
  TextColumn get userId => text()();
  TextColumn get notificationType => text()();
  DateTimeColumn get scheduledFor => dateTime()();
  DateTimeColumn get deliveredAt => dateTime().nullable()();
  TextColumn get actionTaken => text().withDefault(const Constant('none'))();
  DateTimeColumn get actedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class PendingSyncOps extends Table {
  TextColumn get operationId => text()();
  TextColumn get userId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get action => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get clientUpdatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {operationId};
}

@DriftDatabase(tables: [
  UserPreferencesTable,
  Missions,
  MissionSettingsTable,
  Tasks,
  TaskCompletionHistory,
  NotificationHistory,
  PendingSyncOps,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'remindme_local.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
