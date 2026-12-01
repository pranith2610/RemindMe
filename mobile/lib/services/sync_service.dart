import 'dart:convert';
import 'package:drift/drift.dart';
import '../core/storage/secure_storage.dart';
import '../data/local/app_database.dart';
import '../data/repositories/local_mission_repository.dart';
import 'api_client.dart';
import 'package:uuid/uuid.dart';

enum SyncConnectionState { idle, syncing, synced, offline, error }

class SyncSummary {
  const SyncSummary({
    required this.state,
    required this.pendingCount,
    this.lastSyncedAt,
    this.lastError,
  });

  final SyncConnectionState state;
  final int pendingCount;
  final DateTime? lastSyncedAt;
  final String? lastError;

  String get label {
    switch (state) {
      case SyncConnectionState.syncing:
        return 'Syncing...';
      case SyncConnectionState.synced:
        return pendingCount == 0 ? 'Synced' : '$pendingCount pending';
      case SyncConnectionState.offline:
        return pendingCount == 0 ? 'Offline' : 'Offline ($pendingCount pending)';
      case SyncConnectionState.error:
        return 'Sync error';
      case SyncConnectionState.idle:
        return pendingCount == 0 ? 'Local' : '$pendingCount pending';
    }
  }
}

class SyncService {
  SyncService({
    required AppDatabase db,
    required ApiClient api,
    required LocalMissionRepository repo,
    required SecureSessionStorage storage,
  })  : _db = db,
        _api = api,
        _repo = repo,
        _storage = storage;

  final AppDatabase _db;
  final ApiClient _api;
  final LocalMissionRepository _repo;
  final SecureSessionStorage _storage;

  Future<String> _getOrCreateDeviceId() async {
    final existing = await _storage.getDeviceId();
    if (existing != null && existing.isNotEmpty) return existing;
    final created = const Uuid().v4();
    await _storage.saveDeviceId(created);
    return created;
  }

  Future<SyncSummary> syncNow(String userId, {DateTime? lastSyncedAt}) async {
    final pendingOps = await _repo.getPendingSyncOps(userId);
    try {
      final deviceId = await _getOrCreateDeviceId();
      final response = await _api.post('/sync', {
        'deviceId': deviceId,
        'lastSyncedAt': lastSyncedAt?.toUtc().toIso8601String(),
        'operations': pendingOps
            .map(
              (op) => {
                'operationId': op.operationId,
                'entityType': op.entityType,
                'entityId': op.entityId,
                'action': op.action,
                'clientUpdatedAt': op.clientUpdatedAt.toUtc().toIso8601String(),
                'payload': jsonDecode(op.payloadJson) as Map<String, dynamic>,
              },
            )
            .toList(),
      });

      final applied = (response['appliedOperationIds'] as List<dynamic>? ?? [])
          .cast<String>();
      final skipped = (response['skippedDuplicateIds'] as List<dynamic>? ?? [])
          .cast<String>();
      await _repo.markSyncOpsCompleted([...applied, ...skipped]);

      // Apply server changes using Last-Write-Wins (never overwrite newer local data).
      final changes = response['changes'] as Map<String, dynamic>? ?? {};
      await _applyRemoteChanges(userId, changes);

      final remaining = await _repo.getPendingSyncOps(userId);
      return SyncSummary(
        state: SyncConnectionState.synced,
        pendingCount: remaining.length,
        lastSyncedAt: DateTime.tryParse((response['syncedAt'] as String?) ?? ''),
      );
    } catch (err) {
      final remaining = await _repo.getPendingSyncOps(userId);
      return SyncSummary(
        state: SyncConnectionState.offline,
        pendingCount: remaining.length,
        lastSyncedAt: lastSyncedAt,
        lastError: err.toString(),
      );
    }
  }

  Future<void> _applyRemoteChanges(
    String userId,
    Map<String, dynamic> changes,
  ) async {
    final remoteMissions =
        (changes['missions'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final remoteTasks =
        (changes['tasks'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    await _db.transaction(() async {
      for (final rm in remoteMissions) {
        if (rm['user_id'] != userId) continue; // Strict user isolation
        final missionId = rm['id'] as String;
        final remoteUpdated = DateTime.parse(rm['updated_at'] as String).toUtc();

        final local = await (_db.select(_db.missions)
              ..where((m) => m.id.equals(missionId)))
            .getSingleOrNull();

        if (local != null && !remoteUpdated.isAfter(local.updatedAt.toUtc())) {
          continue; // Never overwrite newer or equal local data
        }

        if (local == null) {
          await _db.into(_db.missions).insert(
                MissionsCompanion.insert(
                  id: missionId,
                  userId: userId,
                  name: rm['name'] as String,
                  status: Value((rm['status'] as String?) ?? 'active'),
                  consecutiveNoCount:
                      Value((rm['consecutive_no_count'] as int?) ?? 0),
                  consecutiveSkipCount:
                      Value((rm['consecutive_skip_count'] as int?) ?? 0),
                  createdAt:
                      DateTime.parse(rm['created_at'] as String).toUtc(),
                  updatedAt: remoteUpdated,
                  deletedAt: Value(
                    rm['deleted_at'] != null
                        ? DateTime.parse(rm['deleted_at'] as String).toUtc()
                        : null,
                  ),
                ),
              );
        } else {
          await (_db.update(_db.missions)..where((m) => m.id.equals(missionId)))
              .write(
            MissionsCompanion(
              name: Value(rm['name'] as String),
              status: Value((rm['status'] as String?) ?? local.status),
              updatedAt: Value(remoteUpdated),
              deletedAt: Value(
                rm['deleted_at'] != null
                    ? DateTime.parse(rm['deleted_at'] as String).toUtc()
                    : null,
              ),
            ),
          );
        }
      }

      for (final rt in remoteTasks) {
        if (rt['user_id'] != userId) continue; // Strict user isolation
        final taskId = rt['id'] as String;
        final remoteUpdated = DateTime.parse(rt['updated_at'] as String).toUtc();

        final local = await (_db.select(_db.tasks)
              ..where((t) => t.id.equals(taskId)))
            .getSingleOrNull();

        if (local != null && !remoteUpdated.isAfter(local.updatedAt.toUtc())) {
          continue; // Never overwrite newer or equal local data
        }

        if (local == null) {
          await _db.into(_db.tasks).insert(
                TasksCompanion.insert(
                  id: taskId,
                  missionId: rt['mission_id'] as String,
                  userId: userId,
                  parentTaskId: Value(rt['parent_task_id'] as String?),
                  title: rt['title'] as String,
                  position: Value((rt['position'] as int?) ?? 0),
                  status: Value((rt['status'] as String?) ?? 'pending'),
                  createdAt:
                      DateTime.parse(rt['created_at'] as String).toUtc(),
                  updatedAt: remoteUpdated,
                  deletedAt: Value(
                    rt['deleted_at'] != null
                        ? DateTime.parse(rt['deleted_at'] as String).toUtc()
                        : null,
                  ),
                ),
              );
        } else {
          await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId)))
              .write(
            TasksCompanion(
              title: Value(rt['title'] as String),
              status: Value((rt['status'] as String?) ?? local.status),
              position: Value((rt['position'] as int?) ?? local.position),
              updatedAt: Value(remoteUpdated),
              deletedAt: Value(
                rt['deleted_at'] != null
                    ? DateTime.parse(rt['deleted_at'] as String).toUtc()
                    : null,
              ),
            ),
          );
        }
      }
    });
  }
}
