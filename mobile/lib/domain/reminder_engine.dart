import 'sleep_mode_calculator.dart';

enum MissionLifecycleStatus { active, paused, completed }

enum TaskLifecycleStatus { pending, completed, skipped }

class ReminderMissionState {
  const ReminderMissionState({
    required this.missionId,
    required this.status,
    required this.reminderInterval,
    required this.retryInterval,
    required this.maxRetries,
    required this.pauseOnConsecutiveNo,
    required this.pauseOnConsecutiveSkip,
    required this.consecutiveNoCount,
    required this.consecutiveSkipCount,
    required this.nextReminderAtUtc,
    required this.remainingCountdownMs,
    required this.completedAtUtc,
    required this.tasks,
  });

  final String missionId;
  final MissionLifecycleStatus status;
  final Duration reminderInterval;
  final Duration retryInterval;
  final int maxRetries;
  final int pauseOnConsecutiveNo;
  final int pauseOnConsecutiveSkip;
  final int consecutiveNoCount;
  final int consecutiveSkipCount;
  final DateTime? nextReminderAtUtc;
  final int? remainingCountdownMs;
  final DateTime? completedAtUtc;
  final List<ReminderTaskState> tasks;

  ReminderTaskState? get currentPendingTask {
    final sorted = [...tasks]..sort((a, b) => a.position.compareTo(b.position));
    for (final t in sorted) {
      if (t.status == TaskLifecycleStatus.pending) return t;
    }
    return null;
  }

  ReminderMissionState copyWith({
    MissionLifecycleStatus? status,
    int? consecutiveNoCount,
    int? consecutiveSkipCount,
    DateTime? nextReminderAtUtc,
    bool clearNextReminder = false,
    int? remainingCountdownMs,
    bool clearRemainingCountdown = false,
    DateTime? completedAtUtc,
    List<ReminderTaskState>? tasks,
  }) {
    return ReminderMissionState(
      missionId: missionId,
      status: status ?? this.status,
      reminderInterval: reminderInterval,
      retryInterval: retryInterval,
      maxRetries: maxRetries,
      pauseOnConsecutiveNo: pauseOnConsecutiveNo,
      pauseOnConsecutiveSkip: pauseOnConsecutiveSkip,
      consecutiveNoCount: consecutiveNoCount ?? this.consecutiveNoCount,
      consecutiveSkipCount: consecutiveSkipCount ?? this.consecutiveSkipCount,
      nextReminderAtUtc:
          clearNextReminder ? null : (nextReminderAtUtc ?? this.nextReminderAtUtc),
      remainingCountdownMs: clearRemainingCountdown
          ? null
          : (remainingCountdownMs ?? this.remainingCountdownMs),
      completedAtUtc: completedAtUtc ?? this.completedAtUtc,
      tasks: tasks ?? this.tasks,
    );
  }
}

class ReminderTaskState {
  const ReminderTaskState({
    required this.id,
    required this.title,
    required this.position,
    required this.status,
    this.completedAtUtc,
    this.skippedAtUtc,
  });

  final String id;
  final String title;
  final int position;
  final TaskLifecycleStatus status;
  final DateTime? completedAtUtc;
  final DateTime? skippedAtUtc;

  ReminderTaskState copyWith({
    TaskLifecycleStatus? status,
    DateTime? completedAtUtc,
    DateTime? skippedAtUtc,
  }) {
    return ReminderTaskState(
      id: id,
      title: title,
      position: position,
      status: status ?? this.status,
      completedAtUtc: completedAtUtc ?? this.completedAtUtc,
      skippedAtUtc: skippedAtUtc ?? this.skippedAtUtc,
    );
  }
}

class ReminderTransitionResult {
  const ReminderTransitionResult({
    required this.mission,
    required this.missionCompletedNow,
    required this.missionPausedNow,
    this.pauseReason,
  });

  final ReminderMissionState mission;
  final bool missionCompletedNow;
  final bool missionPausedNow;
  final String? pauseReason;
}

class ReminderEngine {
  const ReminderEngine({SleepModeCalculator? sleepCalculator})
      : _sleepCalculator = sleepCalculator ?? const SleepModeCalculator();

  final SleepModeCalculator _sleepCalculator;

  /// Handles YES notification action or manual in-app completion.
  ReminderTransitionResult handleTaskCompleted({
    required ReminderMissionState mission,
    required String taskId,
    required DateTime nowUtc,
  }) {
    final updatedTasks = mission.tasks.map((t) {
      if (t.id == taskId) {
        return t.copyWith(
          status: TaskLifecycleStatus.completed,
          completedAtUtc: nowUtc,
        );
      }
      return t;
    }).toList();

    final tempState = mission.copyWith(tasks: updatedTasks);
    final nextPending = tempState.currentPendingTask;

    if (nextPending == null) {
      return ReminderTransitionResult(
        mission: tempState.copyWith(
          status: MissionLifecycleStatus.completed,
          consecutiveNoCount: 0,
          consecutiveSkipCount: 0,
          clearNextReminder: true,
          clearRemainingCountdown: true,
          completedAtUtc: nowUtc,
        ),
        missionCompletedNow: true,
        missionPausedNow: false,
      );
    }

    return ReminderTransitionResult(
      mission: tempState.copyWith(
        consecutiveNoCount: 0,
        consecutiveSkipCount: 0,
        nextReminderAtUtc: nowUtc.add(mission.reminderInterval),
        clearRemainingCountdown: true,
      ),
      missionCompletedNow: false,
      missionPausedNow: false,
    );
  }

  /// Handles NO notification action:
  /// Keeps current task active, increments consecutive NO counter,
  /// schedules retry or pauses after 3 consecutive NOs.
  ReminderTransitionResult handleNoResponse({
    required ReminderMissionState mission,
    required DateTime nowUtc,
  }) {
    final nextNo = mission.consecutiveNoCount + 1;
    final threshold = mission.pauseOnConsecutiveNo;

    if (nextNo >= threshold) {
      return ReminderTransitionResult(
        mission: mission.copyWith(
          status: MissionLifecycleStatus.paused,
          consecutiveNoCount: nextNo,
          clearNextReminder: true,
          clearRemainingCountdown: true,
        ),
        missionCompletedNow: false,
        missionPausedNow: true,
        pauseReason: 'Paused after $nextNo consecutive NO responses',
      );
    }

    return ReminderTransitionResult(
      mission: mission.copyWith(
        consecutiveNoCount: nextNo,
        nextReminderAtUtc: nowUtc.add(mission.retryInterval),
        clearRemainingCountdown: true,
      ),
      missionCompletedNow: false,
      missionPausedNow: false,
    );
  }

  /// Handles Skip action:
  /// Marks task as skipped (never completed), increments consecutive skip counter,
  /// moves to next task or pauses on 3rd consecutive skip.
  ReminderTransitionResult handleTaskSkipped({
    required ReminderMissionState mission,
    required String taskId,
    required DateTime nowUtc,
  }) {
    final nextSkip = mission.consecutiveSkipCount + 1;
    final updatedTasks = mission.tasks.map((t) {
      if (t.id == taskId) {
        return t.copyWith(
          status: TaskLifecycleStatus.skipped,
          skippedAtUtc: nowUtc,
        );
      }
      return t;
    }).toList();

    final tempState = mission.copyWith(tasks: updatedTasks);

    if (nextSkip >= mission.pauseOnConsecutiveSkip) {
      return ReminderTransitionResult(
        mission: tempState.copyWith(
          status: MissionLifecycleStatus.paused,
          consecutiveSkipCount: nextSkip,
          clearNextReminder: true,
          clearRemainingCountdown: true,
        ),
        missionCompletedNow: false,
        missionPausedNow: true,
        pauseReason: 'Paused after $nextSkip consecutive skips',
      );
    }

    final nextPending = tempState.currentPendingTask;
    if (nextPending == null) {
      // All remaining tasks were skipped or completed; pause so user can review/reopen.
      return ReminderTransitionResult(
        mission: tempState.copyWith(
          status: MissionLifecycleStatus.paused,
          consecutiveSkipCount: nextSkip,
          clearNextReminder: true,
          clearRemainingCountdown: true,
        ),
        missionCompletedNow: false,
        missionPausedNow: true,
        pauseReason: 'No pending tasks remaining',
      );
    }

    return ReminderTransitionResult(
      mission: tempState.copyWith(
        consecutiveSkipCount: nextSkip,
        nextReminderAtUtc: nowUtc.add(mission.reminderInterval),
        clearRemainingCountdown: true,
      ),
      missionCompletedNow: false,
      missionPausedNow: false,
    );
  }

  /// Applies sleep mode state to an active mission without modifying other missions.
  ReminderMissionState applySleepMode({
    required ReminderMissionState mission,
    required SleepScheduleConfig sleepConfig,
    required DateTime nowUtc,
    required DateTime localNow,
  }) {
    if (mission.status != MissionLifecycleStatus.active) return mission;

    final sleeping = sleepConfig.isSleepActive(localNow);
    if (sleeping) {
      final paused = _sleepCalculator.pauseCountdown(
        nowUtc: nowUtc,
        nextReminderAtUtc: mission.nextReminderAtUtc,
        existingRemainingMs: mission.remainingCountdownMs,
      );
      return mission.copyWith(
        clearNextReminder: paused.nextReminderAtUtc == null,
        remainingCountdownMs: paused.remainingCountdownMs,
      );
    } else if (mission.remainingCountdownMs != null) {
      final resumed = _sleepCalculator.resumeCountdown(
        wakeTimeUtc: nowUtc,
        remainingCountdownMs: mission.remainingCountdownMs,
        fallbackInterval: mission.reminderInterval,
      );
      return mission.copyWith(
        nextReminderAtUtc: resumed.nextReminderAtUtc,
        clearRemainingCountdown: true,
      );
    }
    return mission;
  }
}
