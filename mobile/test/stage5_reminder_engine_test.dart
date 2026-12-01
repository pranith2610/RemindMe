import 'package:flutter_test/flutter_test.dart';
import 'package:remindme/domain/reminder_engine.dart';
import 'package:remindme/domain/sleep_mode_calculator.dart';

void main() {
  group('Stage 5: ReminderEngine & SleepModeCalculator', () {
    const engine = ReminderEngine();

    ReminderMissionState buildMission({int noCount = 0, int skipCount = 0}) {
      final now = DateTime.utc(2026, 12, 1, 10, 0);
      return ReminderMissionState(
        missionId: 'm1',
        status: MissionLifecycleStatus.active,
        reminderInterval: const Duration(hours: 5),
        retryInterval: const Duration(hours: 1),
        maxRetries: 3,
        pauseOnConsecutiveNo: 3,
        pauseOnConsecutiveSkip: 3,
        consecutiveNoCount: noCount,
        consecutiveSkipCount: skipCount,
        nextReminderAtUtc: now.add(const Duration(hours: 5)),
        remainingCountdownMs: null,
        completedAtUtc: null,
        tasks: const [
          ReminderTaskState(
            id: 't1',
            title: 'Task 1',
            position: 0,
            status: TaskLifecycleStatus.pending,
          ),
          ReminderTaskState(
            id: 't2',
            title: 'Task 2',
            position: 1,
            status: TaskLifecycleStatus.pending,
          ),
          ReminderTaskState(
            id: 't3',
            title: 'Task 3',
            position: 2,
            status: TaskLifecycleStatus.pending,
          ),
          ReminderTaskState(
            id: 't4',
            title: 'Task 4',
            position: 3,
            status: TaskLifecycleStatus.pending,
          ),
        ],
      );
    }

    test('completing a task resets counters and schedules next reminder', () {
      final now = DateTime.utc(2026, 12, 1, 12, 0);
      final res = engine.handleTaskCompleted(
        mission: buildMission(noCount: 2, skipCount: 2),
        taskId: 't1',
        nowUtc: now,
      );
      expect(res.missionCompletedNow, isFalse);
      expect(res.mission.consecutiveNoCount, 0);
      expect(res.mission.consecutiveSkipCount, 0);
      expect(res.mission.nextReminderAtUtc, now.add(const Duration(hours: 5)));
    });

    test('3 consecutive NO responses pause the mission', () {
      var m = buildMission();
      final now = DateTime.utc(2026, 12, 1, 12, 0);
      m = engine.handleNoResponse(mission: m, nowUtc: now).mission;
      expect(m.status, MissionLifecycleStatus.active);
      expect(m.nextReminderAtUtc, now.add(const Duration(hours: 1)));

      m = engine.handleNoResponse(mission: m, nowUtc: now).mission;
      expect(m.status, MissionLifecycleStatus.active);

      final third = engine.handleNoResponse(mission: m, nowUtc: now);
      expect(third.missionPausedNow, isTrue);
      expect(third.mission.status, MissionLifecycleStatus.paused);
      expect(third.mission.nextReminderAtUtc, isNull);
    });

    test('3 consecutive skips pause mission and never mark skipped as completed', () {
      var m = buildMission();
      final now = DateTime.utc(2026, 12, 1, 12, 0);
      m = engine.handleTaskSkipped(mission: m, taskId: 't1', nowUtc: now).mission;
      m = engine.handleTaskSkipped(mission: m, taskId: 't2', nowUtc: now).mission;
      final third =
          engine.handleTaskSkipped(mission: m, taskId: 't3', nowUtc: now);

      expect(third.missionPausedNow, isTrue);
      expect(third.mission.status, MissionLifecycleStatus.paused);
      expect(third.mission.tasks[0].status, TaskLifecycleStatus.skipped);
    });

    test('sleep mode pauses countdown and resumes remaining duration on wake', () {
      final tStart = DateTime.utc(2026, 12, 1, 22, 0);
      var m = buildMission();
      m = m.copyWith(nextReminderAtUtc: tStart.add(const Duration(hours: 2)));

      const sleepCfg = SleepScheduleConfig(
        sleepModeEnabled: true,
        sleepStartTime: '23:00',
        sleepEndTime: '07:00',
        manualSleepActive: false,
      );

      // At 23:15 local, remaining should be 45 minutes
      final sleepNow = DateTime(2026, 12, 1, 23, 15);
      final paused = engine.applySleepMode(
        mission: m,
        sleepConfig: sleepCfg,
        nowUtc: tStart.add(const Duration(hours: 1, minutes: 15)),
        localNow: sleepNow,
      );
      expect(paused.nextReminderAtUtc, isNull);
      expect(paused.remainingCountdownMs, const Duration(minutes: 45).inMilliseconds);

      // Wake at 07:00 local -> resumes 45 minutes from wake
      final wakeUtc = DateTime.utc(2026, 12, 2, 7, 0);
      final wakeLocal = DateTime(2026, 12, 2, 7, 0);
      final resumed = engine.applySleepMode(
        mission: paused,
        sleepConfig: sleepCfg,
        nowUtc: wakeUtc,
        localNow: wakeLocal,
      );
      expect(resumed.remainingCountdownMs, isNull);
      expect(resumed.nextReminderAtUtc, wakeUtc.add(const Duration(minutes: 45)));
    });

    test('simultaneous mission schedules remain completely independent', () {
      final now = DateTime.utc(2026, 12, 1, 12, 0);
      final missionA = buildMission();
      final missionB = buildMission().copyWith(
        nextReminderAtUtc: now.add(const Duration(hours: 9)),
      );

      final resA = engine.handleTaskCompleted(
        mission: missionA,
        taskId: 't1',
        nowUtc: now,
      );

      expect(resA.mission.nextReminderAtUtc, now.add(const Duration(hours: 5)));
      // Mission B's timer is untouched
      expect(missionB.nextReminderAtUtc, now.add(const Duration(hours: 9)));
      expect(missionB.status, MissionLifecycleStatus.active);
    });

    test('manual sleep mode pauses countdown and does not fire overdue bursts', () {
      final now = DateTime.utc(2026, 12, 1, 14, 0);
      final m = buildMission().copyWith(
        nextReminderAtUtc: now.subtract(const Duration(minutes: 20)), // overdue
      );

      const manualSleep = SleepScheduleConfig(
        sleepModeEnabled: false,
        sleepStartTime: '23:00',
        sleepEndTime: '07:00',
        manualSleepActive: true,
      );

      final paused = engine.applySleepMode(
        mission: m,
        sleepConfig: manualSleep,
        nowUtc: now,
        localNow: DateTime(2026, 12, 1, 14, 0),
      );
      expect(paused.nextReminderAtUtc, isNull);
      expect(paused.remainingCountdownMs, 0);

      // Waking from manual sleep schedules at least 1s in the future (no burst)
      const awake = SleepScheduleConfig(
        sleepModeEnabled: false,
        sleepStartTime: '23:00',
        sleepEndTime: '07:00',
        manualSleepActive: false,
      );
      final wakeTime = now.add(const Duration(hours: 2));
      final resumed = engine.applySleepMode(
        mission: paused,
        sleepConfig: awake,
        nowUtc: wakeTime,
        localNow: DateTime(2026, 12, 1, 16, 0),
      );
      expect(resumed.nextReminderAtUtc!.isAfter(wakeTime), isTrue);
    });

    test('completing the final task marks mission completed and clears timer', () {
      final now = DateTime.utc(2026, 12, 1, 15, 0);
      final almostDone = ReminderMissionState(
        missionId: 'm_done',
        status: MissionLifecycleStatus.active,
        reminderInterval: const Duration(hours: 5),
        retryInterval: const Duration(hours: 1),
        maxRetries: 3,
        pauseOnConsecutiveNo: 3,
        pauseOnConsecutiveSkip: 3,
        consecutiveNoCount: 1,
        consecutiveSkipCount: 0,
        nextReminderAtUtc: now.add(const Duration(hours: 1)),
        remainingCountdownMs: null,
        completedAtUtc: null,
        tasks: const [
          ReminderTaskState(
            id: 'final_t',
            title: 'Last Task',
            position: 0,
            status: TaskLifecycleStatus.pending,
          ),
        ],
      );

      final res = engine.handleTaskCompleted(
        mission: almostDone,
        taskId: 'final_t',
        nowUtc: now,
      );
      expect(res.missionCompletedNow, isTrue);
      expect(res.mission.status, MissionLifecycleStatus.completed);
      expect(res.mission.nextReminderAtUtc, isNull);
      expect(res.mission.completedAtUtc, now);
    });
  });
}
