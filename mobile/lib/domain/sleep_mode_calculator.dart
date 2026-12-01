class SleepScheduleConfig {
  const SleepScheduleConfig({
    required this.sleepModeEnabled,
    required this.sleepStartTime,
    required this.sleepEndTime,
    required this.manualSleepActive,
  });

  final bool sleepModeEnabled;
  final String sleepStartTime; // "HH:MM" or "HH:MM:SS"
  final String sleepEndTime; // "HH:MM" or "HH:MM:SS"
  final bool manualSleepActive;

  static int parseMinutesOfDay(String hhmm) {
    final parts = hhmm.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return hour * 60 + minute;
  }

  /// Evaluates whether sleep mode is active at [localNow].
  bool isSleepActive(DateTime localNow) {
    if (manualSleepActive) return true;
    if (!sleepModeEnabled) return false;

    final currentMin = localNow.hour * 60 + localNow.minute;
    final startMin = parseMinutesOfDay(sleepStartTime);
    final endMin = parseMinutesOfDay(sleepEndTime);

    if (startMin == endMin) return false;
    if (startMin < endMin) {
      // Same-day window, e.g. 13:00 -> 15:00
      return currentMin >= startMin && currentMin < endMin;
    } else {
      // Overnight window, e.g. 22:30 -> 07:00
      return currentMin >= startMin || currentMin < endMin;
    }
  }

  /// Returns the next local wake-up DateTime if currently in a scheduled sleep window.
  /// Returns null if manual sleep is active (indefinite until toggled off) or not sleeping.
  DateTime? nextWakeTime(DateTime localNow) {
    if (manualSleepActive || !sleepModeEnabled) return null;
    if (!isSleepActive(localNow)) return null;

    final startMin = parseMinutesOfDay(sleepStartTime);
    final endMin = parseMinutesOfDay(sleepEndTime);
    final endHour = endMin ~/ 60;
    final endMinute = endMin % 60;

    final todayEnd = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
      endHour,
      endMinute,
    );

    if (startMin < endMin) {
      return todayEnd;
    } else {
      final currentMin = localNow.hour * 60 + localNow.minute;
      if (currentMin >= startMin) {
        return todayEnd.add(const Duration(days: 1));
      }
      return todayEnd;
    }
  }
}

class SleepCountdownState {
  const SleepCountdownState({
    required this.nextReminderAtUtc,
    required this.remainingCountdownMs,
  });

  final DateTime? nextReminderAtUtc;
  final int? remainingCountdownMs;
}

class SleepModeCalculator {
  const SleepModeCalculator();

  /// Pauses an active countdown when entering sleep mode.
  SleepCountdownState pauseCountdown({
    required DateTime nowUtc,
    required DateTime? nextReminderAtUtc,
    required int? existingRemainingMs,
  }) {
    if (existingRemainingMs != null) {
      return SleepCountdownState(
        nextReminderAtUtc: null,
        remainingCountdownMs: existingRemainingMs,
      );
    }
    if (nextReminderAtUtc == null) {
      return const SleepCountdownState(
        nextReminderAtUtc: null,
        remainingCountdownMs: null,
      );
    }
    final remaining = nextReminderAtUtc.difference(nowUtc).inMilliseconds;
    return SleepCountdownState(
      nextReminderAtUtc: null,
      remainingCountdownMs: remaining > 0 ? remaining : 0,
    );
  }

  /// Resumes a paused countdown after waking, without firing overdue bursts.
  SleepCountdownState resumeCountdown({
    required DateTime wakeTimeUtc,
    required int? remainingCountdownMs,
    required Duration fallbackInterval,
  }) {
    final duration = remainingCountdownMs != null
        ? Duration(milliseconds: remainingCountdownMs)
        : fallbackInterval;
    // Ensure at least a 1-second buffer on wake so notifications don't burst instantaneously.
    final safeDuration =
        duration.inSeconds < 1 ? const Duration(seconds: 1) : duration;
    return SleepCountdownState(
      nextReminderAtUtc: wakeTimeUtc.add(safeDuration),
      remainingCountdownMs: null,
    );
  }
}
