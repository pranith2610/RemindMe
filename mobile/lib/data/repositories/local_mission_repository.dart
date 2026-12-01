import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../local/app_database.dart';

class MissionAggregate {
  const MissionAggregate({
    required this.mission,
    required this.settings,
    required this.tasks,
  });

  final Mission mission;
  final MissionSettingsTableData settings;
  final List<Task> tasks;

  List<Task> get topLevelTasks =>
      tasks.where((t) => t.parentTaskId == null && t.deletedAt == null).toList()
        ..sort((a, b) => a.position.compareTo(b.position));

  Task? get currentPendingTask {
    for (final t in topLevelTasks) {
      if (t.status == 'pending') return t;
    }
    return null;
  }

  int get completedCount =>
      topLevelTasks.where((t) => t.status == 'completed').length;

  int get totalCount => topLevelTasks.length;

  double get progress => totalCount == 0 ? 0.0 : completedCount / totalCount;
}

class LocalMissionRepository {
  LocalMissionRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<List<MissionAggregate>> getMissionsForUser(String userId) async {
    final missionRows = await (_db.select(_db.missions)
          ..where((m) => m.userId.equals(userId) & m.deletedAt.isNull())
          ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
        .get();

    final result = <MissionAggregate>[];
    for (final m in missionRows) {
      final settings = await (_db.select(_db.missionSettingsTable)
            ..where((s) => s.missionId.equals(m.id)))
          .getSingleOrNull();
      if (settings == null) continue;

      final taskRows = await (_db.select(_db.tasks)
            ..where((t) =>
                t.missionId.equals(m.id) &
                t.userId.equals(userId) &
                t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.position)]))
          .get();

      result.add(MissionAggregate(mission: m, settings: settings, tasks: taskRows));
    }
    return result;
  }

  Future<int> getActiveMissionCount(String userId) async {
    final rows = await (_db.select(_db.missions)
          ..where((m) =>
              m.userId.equals(userId) &
              m.status.equals('active') &
              m.deletedAt.isNull()))
        .get();
    return rows.length;
  }

  Future<Mission?> getOldestActiveMission(String userId) async {
    final rows = await (_db.select(_db.missions)
          ..where((m) =>
              m.userId.equals(userId) &
              m.status.equals('active') &
              m.deletedAt.isNull())
          ..orderBy([(m) => OrderingTerm.asc(m.createdAt)])
          ..limit(1))
        .get();
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> enqueueSyncOp({
    required String userId,
    required String entityType,
    required String entityId,
    required String action,
    required Map<String, dynamic> payload,
    DateTime? clientUpdatedAt,
  }) async {
    final now = (clientUpdatedAt ?? DateTime.now()).toUtc();
    await _db.into(_db.pendingSyncOps).insert(
          PendingSyncOpsCompanion.insert(
            operationId: _uuid.v4(),
            userId: userId,
            entityType: entityType,
            entityId: entityId,
            action: action,
            payloadJson: jsonEncode(payload),
            clientUpdatedAt: now,
            syncStatus: const Value('pending'),
            createdAt: now,
          ),
        );
  }

  Future<List<PendingSyncOp>> getPendingSyncOps(String userId) async {
    return (_db.select(_db.pendingSyncOps)
          ..where(
              (op) => op.userId.equals(userId) & op.syncStatus.equals('pending'))
          ..orderBy([(op) => OrderingTerm.asc(op.createdAt)]))
        .get();
  }

  Future<void> markSyncOpsCompleted(List<String> operationIds) async {
    if (operationIds.isEmpty) return;
    await (_db.update(_db.pendingSyncOps)
          ..where((op) => op.operationId.isIn(operationIds)))
        .write(const PendingSyncOpsCompanion(syncStatus: Value('synced')));
  }

  Future<UserPreferencesTableData> getOrCreatePreferences(String userId) async {
    final existing = await (_db.select(_db.userPreferencesTable)
          ..where((p) => p.userId.equals(userId)))
        .getSingleOrNull();
    if (existing != null) return existing;

    final now = DateTime.now().toUtc();
    final companion = UserPreferencesTableCompanion.insert(
      userId: userId,
      updatedAt: now,
    );
    await _db.into(_db.userPreferencesTable).insert(companion);
    return (_db.select(_db.userPreferencesTable)
          ..where((p) => p.userId.equals(userId)))
        .getSingle();
  }

  Future<void> updatePreferences(
    String userId, {
    bool? subtasksEnabled,
    bool? sleepModeEnabled,
    String? sleepStartTime,
    String? sleepEndTime,
    bool? manualSleepActive,
    String? timezone,
  }) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.userPreferencesTable)
          ..where((p) => p.userId.equals(userId)))
        .write(
      UserPreferencesTableCompanion(
        subtasksEnabled:
            subtasksEnabled != null ? Value(subtasksEnabled) : const Value.absent(),
        sleepModeEnabled:
            sleepModeEnabled != null ? Value(sleepModeEnabled) : const Value.absent(),
        sleepStartTime:
            sleepStartTime != null ? Value(sleepStartTime) : const Value.absent(),
        sleepEndTime:
            sleepEndTime != null ? Value(sleepEndTime) : const Value.absent(),
        manualSleepActive:
            manualSleepActive != null ? Value(manualSleepActive) : const Value.absent(),
        timezone: timezone != null ? Value(timezone) : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
  }
}
