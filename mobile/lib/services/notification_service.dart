import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:uuid/uuid.dart';
import '../data/local/app_database.dart';
import '../domain/reminder_engine.dart';
import '../domain/sleep_mode_calculator.dart';

const String kActionYes = 'REMINDME_ACTION_YES';
const String kActionNo = 'REMINDME_ACTION_NO';
const String kChannelId = 'remindme_mission_reminders';
const String kChannelName = 'Mission Reminders';

@pragma('vm:entry-point')
Future<void> remindMeBackgroundNotificationHandler(
  NotificationResponse response,
) async {
  if (response.payload == null || response.payload!.isEmpty) return;
  final data = jsonDecode(response.payload!) as Map<String, dynamic>;
  final actionId = response.actionId;

  // Dismissing a notification must never mark a task completed.
  if (actionId != kActionYes && actionId != kActionNo) {
    return;
  }

  final db = AppDatabase();
  try {
    await NotificationService(db).processNotificationAction(
      userId: data['userId'] as String,
      missionId: data['missionId'] as String,
      taskId: data['taskId'] as String,
      actionId: actionId!,
    );
  } finally {
    await db.close();
  }
}

class NotificationService {
  NotificationService(
    this._db, {
    FlutterLocalNotificationsPlugin? plugin,
    ReminderEngine? engine,
    Uuid? uuid,
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _engine = engine ?? const ReminderEngine(),
        _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final FlutterLocalNotificationsPlugin _plugin;
  final ReminderEngine _engine;
  final Uuid _uuid;

  Future<void> initialize({
    void Function(NotificationResponse)? onForegroundResponse,
  }) async {
    tz_data.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (resp) async {
        if (resp.actionId == kActionYes || resp.actionId == kActionNo) {
          await remindMeBackgroundNotificationHandler(resp);
        }
        onForegroundResponse?.call(resp);
      },
      onDidReceiveBackgroundNotificationResponse:
          remindMeBackgroundNotificationHandler,
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  int _notificationIdForMission(String missionId) {
    return missionId.hashCode & 0x7fffffff;
  }

  Future<void> scheduleMissionReminder({
    required String userId,
    required Mission mission,
    required Task currentTask,
    required UserPreferencesTableData preferences,
  }) async {
    if (mission.status != 'active' || mission.nextReminderAt == null) {
      await cancelMissionReminder(mission.id);
      return;
    }

    final sleepConfig = SleepScheduleConfig(
      sleepModeEnabled: preferences.sleepModeEnabled,
      sleepStartTime: preferences.sleepStartTime,
      sleepEndTime: preferences.sleepEndTime,
      manualSleepActive: preferences.manualSleepActive,
    );

    final nowUtc = DateTime.now().toUtc();
    final localNow = DateTime.now();
    if (sleepConfig.isSleepActive(localNow)) {
      // Do not send notifications during sleep mode.
      await cancelMissionReminder(mission.id);
      return;
    }

    final scheduledUtc = mission.nextReminderAt!.toUtc();
    final target = scheduledUtc.isAfter(nowUtc)
        ? tz.TZDateTime.from(scheduledUtc, tz.UTC)
        : tz.TZDateTime.from(nowUtc.add(const Duration(seconds: 5)), tz.UTC);

    final payload = jsonEncode({
      'userId': userId,
      'missionId': mission.id,
      'taskId': currentTask.id,
    });

    final androidDetails = AndroidNotificationDetails(
      kChannelId,
      kChannelName,
      channelDescription: 'Actionable task reminders for active RemindMe missions',
      importance: Importance.high,
      priority: Priority.high,
      actions: const <AndroidNotificationAction>[
        AndroidNotificationAction(
          kActionYes,
          'YES',
          showsUserInterface: false,
          cancelNotification: true,
        ),
        AndroidNotificationAction(
          kActionNo,
          'NO',
          showsUserInterface: false,
          cancelNotification: true,
        ),
      ],
    );

    // Cancel any prior pending notification for this mission to prevent duplicates.
    await cancelMissionReminder(mission.id);

    await _plugin.zonedSchedule(
      _notificationIdForMission(mission.id),
      'RemindMe • ${mission.name}',
      'Did you complete this task?\nCurrent task: ${currentTask.title}',
      target,
      NotificationDetails(android: androidDetails),
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    await _db.into(_db.notificationHistory).insert(
          NotificationHistoryCompanion.insert(
            id: _uuid.v4(),
            missionId: mission.id,
            taskId: Value(currentTask.id),
            userId: userId,
            notificationType:
                mission.consecutiveNoCount > 0 ? 'retry' : 'reminder',
            scheduledFor: scheduledUtc,
            createdAt: nowUtc,
          ),
        );
  }

  Future<void> showMissionCompletedNotification({
    required String missionId,
    required String missionName,
  }) async {
    await cancelMissionReminder(missionId);
    await _plugin.show(
      _notificationIdForMission(missionId) + 1,
      'RemindMe • Mission Completed!',
      'You completed all tasks in "$missionName".',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          kChannelId,
          kChannelName,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
    );
  }

  Future<void> cancelMissionReminder(String missionId) async {
    await _plugin.cancel(_notificationIdForMission(missionId));
  }

  /// Recovers and reschedules all active mission reminders for [userId] after
  /// app restart, device reboot, or timezone change, respecting Sleep Mode.
  Future<void> recoverActiveReminders(String userId) async {
    final prefs = await (_db.select(_db.userPreferencesTable)
          ..where((p) => p.userId.equals(userId)))
        .getSingleOrNull();
    if (prefs == null) return;

    final sleepConfig = SleepScheduleConfig(
      sleepModeEnabled: prefs.sleepModeEnabled,
      sleepStartTime: prefs.sleepStartTime,
      sleepEndTime: prefs.sleepEndTime,
      manualSleepActive: prefs.manualSleepActive,
    );

    final activeMissions = await (_db.select(_db.missions)
          ..where((m) =>
              m.userId.equals(userId) &
              m.status.equals('active') &
              m.deletedAt.isNull()))
        .get();

    final nowUtc = DateTime.now().toUtc();
    final localNow = DateTime.now();

    for (final m in activeMissions) {
      final settings = await (_db.select(_db.missionSettingsTable)
            ..where((s) => s.missionId.equals(m.id)))
          .getSingleOrNull();
      if (settings == null) continue;

      final pendingTasks = await (_db.select(_db.tasks)
            ..where((t) =>
                t.missionId.equals(m.id) &
                t.userId.equals(userId) &
                t.parentTaskId.isNull() &
                t.status.equals('pending') &
                t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.position)])
            ..limit(1))
          .get();
      if (pendingTasks.isEmpty) continue;

      final model = ReminderMissionState(
        missionId: m.id,
        status: MissionLifecycleStatus.active,
        reminderInterval: Duration(seconds: settings.reminderIntervalSeconds),
        retryInterval: Duration(seconds: settings.retryIntervalSeconds),
        maxRetries: settings.maxRetries,
        pauseOnConsecutiveNo: settings.pauseOnConsecutiveNo,
        pauseOnConsecutiveSkip: settings.pauseOnConsecutiveSkip,
        consecutiveNoCount: m.consecutiveNoCount,
        consecutiveSkipCount: m.consecutiveSkipCount,
        nextReminderAtUtc: m.nextReminderAt,
        remainingCountdownMs: m.remainingCountdownMs,
        completedAtUtc: m.completedAt,
        tasks: const [],
      );

      final updated = _engine.applySleepMode(
        mission: model,
        sleepConfig: sleepConfig,
        nowUtc: nowUtc,
        localNow: localNow,
      );

      await (_db.update(_db.missions)..where((row) => row.id.equals(m.id)))
          .write(
        MissionsCompanion(
          nextReminderAt: Value(updated.nextReminderAtUtc),
          remainingCountdownMs: Value(updated.remainingCountdownMs),
          updatedAt: Value(nowUtc),
        ),
      );

      if (updated.nextReminderAtUtc != null) {
        final refreshed = await (_db.select(_db.missions)
              ..where((row) => row.id.equals(m.id)))
            .getSingle();
        await scheduleMissionReminder(
          userId: userId,
          mission: refreshed,
          currentTask: pendingTasks.first,
          preferences: prefs,
        );
      } else {
        await cancelMissionReminder(m.id);
      }
    }
  }

  /// Executes YES or NO action from background or foreground notification tap,
  /// updates SQLite state, records sync ops, and schedules the next reminder.
  Future<void> processNotificationAction({
    required String userId,
    required String missionId,
    required String taskId,
    required String actionId,
  }) async {
    // Dismissing or tapping without YES/NO must never mark a task completed.
    if (actionId != kActionYes && actionId != kActionNo) {
      return;
    }
    final missionRow = await (_db.select(_db.missions)
          ..where((m) =>
              m.id.equals(missionId) &
              m.userId.equals(userId) &
              m.deletedAt.isNull()))
        .getSingleOrNull();
    if (missionRow == null) return;

    final settingsRow = await (_db.select(_db.missionSettingsTable)
          ..where((s) => s.missionId.equals(missionId)))
        .getSingleOrNull();
    if (settingsRow == null) return;

    final taskRows = await (_db.select(_db.tasks)
          ..where((t) =>
              t.missionId.equals(missionId) &
              t.userId.equals(userId) &
              t.parentTaskId.isNull() &
              t.deletedAt.isNull()))
        .get();

    final state = ReminderMissionState(
      missionId: missionRow.id,
      status: MissionLifecycleStatus.values.byName(missionRow.status),
      reminderInterval: Duration(seconds: settingsRow.reminderIntervalSeconds),
      retryInterval: Duration(seconds: settingsRow.retryIntervalSeconds),
      maxRetries: settingsRow.maxRetries,
      pauseOnConsecutiveNo: settingsRow.pauseOnConsecutiveNo,
      pauseOnConsecutiveSkip: settingsRow.pauseOnConsecutiveSkip,
      consecutiveNoCount: missionRow.consecutiveNoCount,
      consecutiveSkipCount: missionRow.consecutiveSkipCount,
      nextReminderAtUtc: missionRow.nextReminderAt,
      remainingCountdownMs: missionRow.remainingCountdownMs,
      completedAtUtc: missionRow.completedAt,
      tasks: taskRows
          .map(
            (t) => ReminderTaskState(
              id: t.id,
              title: t.title,
              position: t.position,
              status: TaskLifecycleStatus.values.byName(t.status),
              completedAtUtc: t.completedAt,
              skippedAtUtc: t.skippedAt,
            ),
          )
          .toList(),
    );

    final nowUtc = DateTime.now().toUtc();
    final transition = actionId == kActionYes
        ? _engine.handleTaskCompleted(
            mission: state,
            taskId: taskId,
            nowUtc: nowUtc,
          )
        : _engine.handleNoResponse(mission: state, nowUtc: nowUtc);

    await _db.transaction(() async {
      await (_db.update(_db.missions)..where((m) => m.id.equals(missionId))).write(
        MissionsCompanion(
          status: Value(transition.mission.status.name),
          consecutiveNoCount: Value(transition.mission.consecutiveNoCount),
          consecutiveSkipCount: Value(transition.mission.consecutiveSkipCount),
          nextReminderAt: Value(transition.mission.nextReminderAtUtc),
          remainingCountdownMs: Value(transition.mission.remainingCountdownMs),
          completedAt: Value(transition.mission.completedAtUtc),
          updatedAt: Value(nowUtc),
        ),
      );

      if (actionId == kActionYes) {
        await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
          TasksCompanion(
            status: const Value('completed'),
            completedAt: Value(nowUtc),
            updatedAt: Value(nowUtc),
          ),
        );
      }

      await _db.into(_db.taskCompletionHistory).insert(
            TaskCompletionHistoryCompanion.insert(
              id: _uuid.v4(),
              taskId: taskId,
              missionId: missionId,
              userId: userId,
              action: actionId == kActionYes ? 'completed' : 'no_response',
              source:
                  actionId == kActionYes ? 'notification_yes' : 'notification_no',
              occurredAt: nowUtc,
            ),
          );

      await _db.into(_db.pendingSyncOps).insert(
            PendingSyncOpsCompanion.insert(
              operationId: _uuid.v4(),
              userId: userId,
              entityType: 'mission',
              entityId: missionId,
              action: 'upsert',
              payloadJson: jsonEncode({
                'status': transition.mission.status.name,
                'consecutiveNoCount': transition.mission.consecutiveNoCount,
                'consecutiveSkipCount': transition.mission.consecutiveSkipCount,
              }),
              clientUpdatedAt: nowUtc,
              createdAt: nowUtc,
            ),
          );
    });

    if (transition.missionCompletedNow) {
      await showMissionCompletedNotification(
        missionId: missionId,
        missionName: missionRow.name,
      );
    } else if (transition.missionPausedNow) {
      await cancelMissionReminder(missionId);
    } else {
      final updatedMission = await (_db.select(_db.missions)
            ..where((m) => m.id.equals(missionId)))
          .getSingle();
      final prefs = await (_db.select(_db.userPreferencesTable)
            ..where((p) => p.userId.equals(userId)))
          .getSingleOrNull();
      final nextTask = transition.mission.currentPendingTask;
      if (nextTask != null && prefs != null) {
        final nextTaskRow = await (_db.select(_db.tasks)
              ..where((t) => t.id.equals(nextTask.id)))
            .getSingle();
        await scheduleMissionReminder(
          userId: userId,
          mission: updatedMission,
          currentTask: nextTaskRow,
          preferences: prefs,
        );
      }
    }
    debugPrint('Processed notification action $actionId for mission $missionId');
  }
}
