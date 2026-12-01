import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/local_mission_repository.dart';
import '../providers/app_providers.dart';
import '../widgets/remindme_widgets.dart';

/// Screen 5: Reminder Settings
/// Configure per-mission reminder interval, retry interval after NO, max retries,
/// and view/toggle Sleep Time.
class ReminderSettingsScreen extends ConsumerStatefulWidget {
  const ReminderSettingsScreen({super.key, required this.aggregate});

  final MissionAggregate aggregate;

  @override
  ConsumerState<ReminderSettingsScreen> createState() =>
      _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState
    extends ConsumerState<ReminderSettingsScreen> {
  late int _reminderHours;
  late int _retryMinutes;
  late int _maxRetries;

  @override
  void initState() {
    super.initState();
    _reminderHours =
        (widget.aggregate.settings.reminderIntervalSeconds / 3600)
            .round()
            .clamp(1, 24);
    _retryMinutes =
        (widget.aggregate.settings.retryIntervalSeconds / 60)
            .round()
            .clamp(15, 180);
    _maxRetries = widget.aggregate.settings.maxRetries.clamp(1, 10);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(preferencesProvider).valueOrNull;
    final user = ref.watch(authProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Reminder Settings')),
      body: RemindMeResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined,
                            color: RemindMeColors.steelBlue),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Reminder Interval',
                              style: Theme.of(context).textTheme.titleMedium),
                        ),
                        DropdownButton<int>(
                          value: [1, 2, 3, 5, 8, 12, 24]
                                  .contains(_reminderHours)
                              ? _reminderHours
                              : 5,
                          dropdownColor: RemindMeColors.surfaceElevated,
                          underline: const SizedBox.shrink(),
                          items: const [1, 2, 3, 5, 8, 12, 24]
                              .map((h) => DropdownMenuItem(
                                    value: h,
                                    child: Text('Every $h ${h == 1 ? 'hr' : 'hrs'}'),
                                  ))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _reminderHours = v ?? 5),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      children: [
                        const Icon(Icons.refresh,
                            color: RemindMeColors.steelBlue),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Retry Interval (If No)',
                              style: Theme.of(context).textTheme.titleMedium),
                        ),
                        DropdownButton<int>(
                          value: [15, 30, 60, 120].contains(_retryMinutes)
                              ? _retryMinutes
                              : 60,
                          dropdownColor: RemindMeColors.surfaceElevated,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: 15, child: Text('After 15 min')),
                            DropdownMenuItem(value: 30, child: Text('After 30 min')),
                            DropdownMenuItem(value: 60, child: Text('After 1 hour')),
                            DropdownMenuItem(value: 120, child: Text('After 2 hours')),
                          ],
                          onChanged: (v) =>
                              setState(() => _retryMinutes = v ?? 60),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      children: [
                        const Icon(Icons.tag, color: RemindMeColors.steelBlue),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Max Retries',
                              style: Theme.of(context).textTheme.titleMedium),
                        ),
                        DropdownButton<int>(
                          value: [1, 2, 3, 4, 5].contains(_maxRetries)
                              ? _maxRetries
                              : 3,
                          dropdownColor: RemindMeColors.surfaceElevated,
                          underline: const SizedBox.shrink(),
                          items: const [1, 2, 3, 4, 5]
                              .map((n) => DropdownMenuItem(
                                    value: n,
                                    child: Text('$n ${n == 1 ? 'time' : 'times'}'),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => _maxRetries = v ?? 3),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.bedtime_outlined,
                    color: RemindMeColors.steelBlue),
                title: const Text('Sleep Time'),
                subtitle: Text(
                  prefs == null
                      ? '22:30 - 07:00'
                      : '${prefs.sleepStartTime} - ${prefs.sleepEndTime}',
                ),
                value: prefs?.sleepModeEnabled ?? false,
                onChanged: user == null
                    ? null
                    : (val) async {
                        await ref.read(localRepoProvider).updatePreferences(
                              user.userId,
                              sleepModeEnabled: val,
                            );
                        ref.invalidate(preferencesProvider);
                      },
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                await ref
                    .read(missionsProvider.notifier)
                    .updateMissionSettings(
                      missionId: widget.aggregate.mission.id,
                      reminderInterval: Duration(hours: _reminderHours),
                      retryInterval: Duration(minutes: _retryMinutes),
                      maxRetries: _maxRetries,
                    );
                if (mounted) Navigator.of(context).pop();
              },
              child: const Text('Save Settings'),
            ),
          ],
        ),
      ),
    );
  }
}
