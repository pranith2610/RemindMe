import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/storage/secure_storage.dart';
import '../../data/local/app_database.dart';
import '../../data/repositories/local_mission_repository.dart';
import '../../domain/reminder_engine.dart';
import '../../services/api_client.dart';
import '../../services/notification_service.dart';
import '../../services/sync_service.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final secureStorageProvider = Provider<SecureSessionStorage>(
  (ref) => SecureSessionStorage(),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(storage: ref.watch(secureStorageProvider)),
);

final localRepoProvider = Provider<LocalMissionRepository>(
  (ref) => LocalMissionRepository(ref.watch(appDatabaseProvider)),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(ref.watch(appDatabaseProvider)),
);

final syncServiceProvider = Provider<SyncService>(
  (ref) => SyncService(
    db: ref.watch(appDatabaseProvider),
    api: ref.watch(apiClientProvider),
    repo: ref.watch(localRepoProvider),
    storage: ref.watch(secureStorageProvider),
  ),
);

final syncStatusProvider = StateProvider<SyncSummary>(
  (ref) => const SyncSummary(state: SyncConnectionState.idle, pendingCount: 0),
);

class AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.fullName,
  });

  final String userId;
  final String email;
  final String fullName;
}

class AuthNotifier extends StateNotifier<AsyncValue<AuthSession?>> {
  AuthNotifier(this._storage, this._api) : super(const AsyncValue.loading()) {
    restoreSession();
  }

  final SecureSessionStorage _storage;
  final ApiClient _api;

  Future<void> restoreSession() async {
    final userId = await _storage.getUserId();
    final email = await _storage.getUserEmail();
    final name = await _storage.getUserName();
    if (userId != null && email != null) {
      state = AsyncValue.data(
        AuthSession(userId: userId, email: email, fullName: name ?? email),
      );
    } else {
      state = const AsyncValue.data(null);
    }
  }

  Future<void> login(String email, String password) async {
    final res = await _api.post('/auth/login', {
      'email': email,
      'password': password,
    }, authenticated: false);
    final user = res['user'] as Map<String, dynamic>;
    await _storage.saveSession(
      accessToken: res['accessToken'] as String,
      refreshToken: res['refreshToken'] as String,
      userId: user['id'] as String,
      email: user['email'] as String,
      fullName: user['fullName'] as String,
    );
    state = AsyncValue.data(
      AuthSession(
        userId: user['id'] as String,
        email: user['email'] as String,
        fullName: user['fullName'] as String,
      ),
    );
  }

  Future<void> register(String fullName, String email, String password) async {
    final res = await _api.post('/auth/register', {
      'fullName': fullName,
      'email': email,
      'password': password,
    }, authenticated: false);
    final user = res['user'] as Map<String, dynamic>;
    await _storage.saveSession(
      accessToken: res['accessToken'] as String,
      refreshToken: res['refreshToken'] as String,
      userId: user['id'] as String,
      email: user['email'] as String,
      fullName: user['fullName'] as String,
    );
    state = AsyncValue.data(
      AuthSession(
        userId: user['id'] as String,
        email: user['email'] as String,
        fullName: user['fullName'] as String,
      ),
    );
  }

  Future<void> logout() async {
    final refresh = await _storage.getRefreshToken();
    if (refresh != null) {
      try {
        await _api.post('/auth/logout', {'refreshToken': refresh}, authenticated: false);
      } catch (_) {}
    }
    await _storage.clearSession();
    state = const AsyncValue.data(null);
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<AuthSession?>>((ref) {
  return AuthNotifier(
    ref.watch(secureStorageProvider),
    ref.watch(apiClientProvider),
  );
});

final preferencesProvider = FutureProvider<UserPreferencesTableData?>((ref) async {
  final session = ref.watch(authProvider).valueOrNull;
  if (session == null) return null;
  return ref.watch(localRepoProvider).getOrCreatePreferences(session.userId);
});

final missionsProvider =
    StateNotifierProvider<MissionsNotifier, AsyncValue<List<MissionAggregate>>>((ref) {
  final session = ref.watch(authProvider).valueOrNull;
  return MissionsNotifier(
    db: ref.watch(appDatabaseProvider),
    repo: ref.watch(localRepoProvider),
    notifications: ref.watch(notificationServiceProvider),
    syncService: ref.watch(syncServiceProvider),
    userId: session?.userId,
  );
});

class MissionsNotifier extends StateNotifier<AsyncValue<List<MissionAggregate>>> {
  MissionsNotifier({
    required AppDatabase db,
    required LocalMissionRepository repo,
    required NotificationService notifications,
    required SyncService syncService,
    required String? userId,
  })  : _db = db,
        _repo = repo,
        _notifications = notifications,
        _syncService = syncService,
        _userId = userId,
        super(const AsyncValue.loading()) {
    refresh();
  }

  final AppDatabase _db;
  final LocalMissionRepository _repo;
  final NotificationService _notifications;
  final SyncService _syncService;
  final String? _userId;
  final Uuid _uuid = const Uuid();
  final ReminderEngine _engine = const ReminderEngine();

  Future<void> refresh() async {
    if (_userId == null) {
      state = const AsyncValue.data([]);
      return;
    }
    final list = await _repo.getMissionsForUser(_userId);
    state = AsyncValue.data(list);
  }

  Future<void> createMission({
    required String name,
    required Duration reminderInterval,
    required Duration retryInterval,
    int maxRetries = 3,
    DateTime? deadlineAt,
    required List<({String title, List<String> subtasks})> tasks,
    bool pauseOldestIfLimitReached = false,
    String? deleteMissionIdIfLimitReached,
  }) async {
    final userId = _userId;
    if (userId == null) return;

    final now = DateTime.now().toUtc();
    final missionId = _uuid.v4();

    await _db.transaction(() async {
      final activeCount = await _repo.getActiveMissionCount(userId);
      if (activeCount >= 3) {
        if (pauseOldestIfLimitReached) {
          final oldest = await _repo.getOldestActiveMission(userId);
          if (oldest != null) {
            await (_db.update(_db.missions)..where((m) => m.id.equals(oldest.id)))
                .write(
              MissionsCompanion(
                status: const Value('paused'),
                nextReminderAt: const Value(null),
                updatedAt: Value(now),
              ),
            );
            await _notifications.cancelMissionReminder(oldest.id);
          }
        } else if (deleteMissionIdIfLimitReached != null) {
          await (_db.update(_db.missions)
                ..where((m) => m.id.equals(deleteMissionIdIfLimitReached)))
              .write(
            MissionsCompanion(
              deletedAt: Value(now),
              nextReminderAt: const Value(null),
              updatedAt: Value(now),
            ),
          );
          await _notifications.cancelMissionReminder(deleteMissionIdIfLimitReached);
        }
      }

      final nextReminder = now.add(reminderInterval);
      await _db.into(_db.missions).insert(
            MissionsCompanion.insert(
              id: missionId,
              userId: userId,
              name: name,
              status: const Value('active'),
              deadlineAt: Value(deadlineAt?.toUtc()),
              nextReminderAt: Value(nextReminder),
              createdAt: now,
              updatedAt: now,
            ),
          );

      await _db.into(_db.missionSettingsTable).insert(
            MissionSettingsTableCompanion.insert(
              missionId: missionId,
              reminderIntervalSeconds: reminderInterval.inSeconds,
              retryIntervalSeconds: retryInterval.inSeconds,
              maxRetries: Value(maxRetries),
              updatedAt: now,
            ),
          );

      await _repo.enqueueSyncOp(
        userId: userId,
        entityType: 'mission',
        entityId: missionId,
        action: 'upsert',
        payload: {
          'name': name,
          'status': 'active',
          'reminderIntervalSeconds': reminderInterval.inSeconds,
          'retryIntervalSeconds': retryInterval.inSeconds,
          'maxRetries': maxRetries,
        },
        clientUpdatedAt: now,
      );

      var pos = 0;
      for (final t in tasks) {
        final taskId = _uuid.v4();
        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: taskId,
                missionId: missionId,
                userId: userId,
                title: t.title,
                position: Value(pos++),
                createdAt: now,
                updatedAt: now,
              ),
            );
        await _repo.enqueueSyncOp(
          userId: userId,
          entityType: 'task',
          entityId: taskId,
          action: 'upsert',
          payload: {
            'missionId': missionId,
            'title': t.title,
            'position': pos - 1,
          },
          clientUpdatedAt: now,
        );

        var subPos = 0;
        for (final subTitle in t.subtasks) {
          final subId = _uuid.v4();
          await _db.into(_db.tasks).insert(
                TasksCompanion.insert(
                  id: subId,
                  missionId: missionId,
                  userId: userId,
                  parentTaskId: Value(taskId),
                  title: subTitle,
                  position: Value(subPos++),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        }
      }
    });

    await refresh();
    await _syncService.syncNow(userId);
  }

  Future<void> completeTask(String missionId, String taskId) async {
    final userId = _userId;
    if (userId == null) return;
    await _notifications.processNotificationAction(
      userId: userId,
      missionId: missionId,
      taskId: taskId,
      actionId: kActionYes,
    );
    await refresh();
    await _syncService.syncNow(userId);
  }

  Future<void> skipTask(MissionAggregate agg, String taskId) async {
    final userId = _userId;
    if (userId == null) return;
    final now = DateTime.now().toUtc();
    final stateModel = ReminderMissionState(
      missionId: agg.mission.id,
      status: MissionLifecycleStatus.values.byName(agg.mission.status),
      reminderInterval: Duration(seconds: agg.settings.reminderIntervalSeconds),
      retryInterval: Duration(seconds: agg.settings.retryIntervalSeconds),
      maxRetries: agg.settings.maxRetries,
      pauseOnConsecutiveNo: agg.settings.pauseOnConsecutiveNo,
      pauseOnConsecutiveSkip: agg.settings.pauseOnConsecutiveSkip,
      consecutiveNoCount: agg.mission.consecutiveNoCount,
      consecutiveSkipCount: agg.mission.consecutiveSkipCount,
      nextReminderAtUtc: agg.mission.nextReminderAt,
      remainingCountdownMs: agg.mission.remainingCountdownMs,
      completedAtUtc: agg.mission.completedAt,
      tasks: agg.topLevelTasks
          .map(
            (t) => ReminderTaskState(
              id: t.id,
              title: t.title,
              position: t.position,
              status: TaskLifecycleStatus.values.byName(t.status),
            ),
          )
          .toList(),
    );

    final res = _engine.handleTaskSkipped(
      mission: stateModel,
      taskId: taskId,
      nowUtc: now,
    );

    await _db.transaction(() async {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          status: const Value('skipped'),
          skippedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
      await (_db.update(_db.missions)..where((m) => m.id.equals(agg.mission.id)))
          .write(
        MissionsCompanion(
          status: Value(res.mission.status.name),
          consecutiveSkipCount: Value(res.mission.consecutiveSkipCount),
          nextReminderAt: Value(res.mission.nextReminderAtUtc),
          updatedAt: Value(now),
        ),
      );
    });
    if (res.missionPausedNow) {
      await _notifications.cancelMissionReminder(agg.mission.id);
    }
    await refresh();
    await _syncService.syncNow(userId);
  }

  Future<void> pauseMission(String missionId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.missions)..where((m) => m.id.equals(missionId))).write(
      MissionsCompanion(
        status: const Value('paused'),
        nextReminderAt: const Value(null),
        updatedAt: Value(now),
      ),
    );
    await _notifications.cancelMissionReminder(missionId);
    await refresh();
  }

  Future<void> reactivateMission(String missionId, Duration interval) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.missions)..where((m) => m.id.equals(missionId))).write(
      MissionsCompanion(
        status: const Value('active'),
        consecutiveNoCount: const Value(0),
        consecutiveSkipCount: const Value(0),
        nextReminderAt: Value(now.add(interval)),
        updatedAt: Value(now),
      ),
    );
    await refresh();
  }

  Future<void> deleteMission(String missionId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.missions)..where((m) => m.id.equals(missionId))).write(
      MissionsCompanion(
        deletedAt: Value(now),
        nextReminderAt: const Value(null),
        updatedAt: Value(now),
      ),
    );
    await _notifications.cancelMissionReminder(missionId);
    await refresh();
  }

  Future<void> updateMissionSettings({
    required String missionId,
    required Duration reminderInterval,
    required Duration retryInterval,
    required int maxRetries,
  }) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.missionSettingsTable)
          ..where((s) => s.missionId.equals(missionId)))
        .write(
      MissionSettingsTableCompanion(
        reminderIntervalSeconds: Value(reminderInterval.inSeconds),
        retryIntervalSeconds: Value(retryInterval.inSeconds),
        maxRetries: Value(maxRetries),
        updatedAt: Value(now),
      ),
    );
    await (_db.update(_db.missions)..where((m) => m.id.equals(missionId)))
        .write(
      MissionsCompanion(
        nextReminderAt: Value(now.add(reminderInterval)),
        updatedAt: Value(now),
      ),
    );
    await refresh();
  }

  Future<void> addTaskToMission(String missionId, String title) async {
    final userId = _userId;
    if (userId == null || title.trim().isEmpty) return;
    final existing = await (_db.select(_db.tasks)
          ..where((t) =>
              t.missionId.equals(missionId) &
              t.parentTaskId.isNull() &
              t.deletedAt.isNull()))
        .get();
    if (existing.length >= 100) return;

    final now = DateTime.now().toUtc();
    final taskId = _uuid.v4();
    await _db.into(_db.tasks).insert(
          TasksCompanion.insert(
            id: taskId,
            missionId: missionId,
            userId: userId,
            title: title.trim(),
            position: Value(existing.length),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await refresh();
  }

  Future<void> editTaskTitle(String taskId, String title) async {
    if (title.trim().isEmpty) return;
    await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
      TasksCompanion(
        title: Value(title.trim()),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
    await refresh();
  }

  Future<void> reopenTask(String taskId) async {
    await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
      TasksCompanion(
        status: const Value('pending'),
        completedAt: const Value(null),
        skippedAt: const Value(null),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
    await refresh();
  }

  Future<void> deleteTask(String taskId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.tasks)
          ..where((t) => t.id.equals(taskId) | t.parentTaskId.equals(taskId)))
        .write(
      TasksCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    await refresh();
  }

  Future<void> reorderTasks(List<String> orderedTaskIds) async {
    final userId = _userId;
    if (userId == null) return;
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      for (var i = 0; i < orderedTaskIds.length; i++) {
        await (_db.update(_db.tasks)
              ..where((t) => t.id.equals(orderedTaskIds[i])))
            .write(
          TasksCompanion(
            position: Value(i),
            updatedAt: Value(now),
          ),
        );
        await _repo.enqueueSyncOp(
          userId: userId,
          entityType: 'task',
          entityId: orderedTaskIds[i],
          action: 'upsert',
          payload: {'position': i},
          clientUpdatedAt: now,
        );
      }
    });
    await refresh();
    await _syncService.syncNow(userId);
  }

  Future<void> editMission(String missionId, {required String name}) async {
    final userId = _userId;
    if (userId == null || name.trim().isEmpty) return;
    final now = DateTime.now().toUtc();
    await (_db.update(_db.missions)..where((m) => m.id.equals(missionId)))
        .write(MissionsCompanion(name: Value(name.trim()), updatedAt: Value(now)));
    await _repo.enqueueSyncOp(
      userId: userId,
      entityType: 'mission',
      entityId: missionId,
      action: 'upsert',
      payload: {'name': name.trim()},
      clientUpdatedAt: now,
    );
    await refresh();
    await _syncService.syncNow(userId);
  }

  Future<void> duplicateMission(
    MissionAggregate source, {
    bool pauseOldestIfLimitReached = false,
    String? deleteMissionIdIfLimitReached,
  }) async {
    await createMission(
      name: '${source.mission.name} (Copy)',
      reminderInterval:
          Duration(seconds: source.settings.reminderIntervalSeconds),
      retryInterval: Duration(seconds: source.settings.retryIntervalSeconds),
      maxRetries: source.settings.maxRetries,
      deadlineAt: source.mission.deadlineAt,
      tasks: source.topLevelTasks
          .map((t) => (title: t.title, subtasks: const <String>[]))
          .toList(),
      pauseOldestIfLimitReached: pauseOldestIfLimitReached,
      deleteMissionIdIfLimitReached: deleteMissionIdIfLimitReached,
    );
  }
}
