import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/local_mission_repository.dart';
import '../providers/app_providers.dart';
import 'active_mission_limit_screen.dart';
import 'reminder_settings_screen.dart';
import 'tasks_screen.dart';

/// Covers Screen 4 (Mission Detail), Screen 5 (Reminder Settings),
/// Screen 10 (Mission Pause), and Screen 12 (Mission Completion).
class MissionDetailScreen extends ConsumerWidget {
  const MissionDetailScreen({super.key, required this.missionId});

  final String missionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missions = ref.watch(missionsProvider).valueOrNull ?? [];
    final agg = missions.where((m) => m.mission.id == missionId).firstOrNull;

    if (agg == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mission')),
        body: const Center(child: Text('Mission not found')),
      );
    }

    if (agg.mission.status == 'completed') {
      return _MissionCompletedView(aggregate: agg);
    }
    if (agg.mission.status == 'paused') {
      return _MissionPausedView(aggregate: agg);
    }
    return _ActiveMissionDetailView(aggregate: agg);
  }
}

class _ActiveMissionDetailView extends ConsumerWidget {
  const _ActiveMissionDetailView({required this.aggregate});
  final MissionAggregate aggregate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = aggregate.currentPendingTask;
    final pct = (aggregate.progress * 100).round();

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await ref
                  .read(missionsProvider.notifier)
                  .deleteMission(aggregate.mission.id);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: RemindMeColors.steelBlueDeep,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.code,
                  color: RemindMeColors.steelBlue, size: 28),
            ),
            const SizedBox(height: 12),
            Text(aggregate.mission.name,
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${aggregate.completedCount} / ${aggregate.totalCount} Tasks',
                    style: Theme.of(context).textTheme.bodyMedium),
                Text('$pct%', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: aggregate.progress,
                minHeight: 8,
                backgroundColor: RemindMeColors.surfaceElevated,
                valueColor:
                    const AlwaysStoppedAnimation(RemindMeColors.steelBlue),
              ),
            ),
            const SizedBox(height: 20),
            if (current != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Current Task',
                          style: TextStyle(
                              fontSize: 12,
                              color: RemindMeColors.steelBlue,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(current.title,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => ref
                                  .read(missionsProvider.notifier)
                                  .completeTask(aggregate.mission.id, current.id),
                              child: const Text('Complete'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => ref
                                  .read(missionsProvider.notifier)
                                  .skipTask(aggregate, current.id),
                              child: const Text('Skip'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _QuickActionButton(
                  icon: Icons.checklist_outlined,
                  label: 'Tasks',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const TasksScreen()),
                  ),
                ),
                _QuickActionButton(
                  icon: Icons.tune,
                  label: 'Settings',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ReminderSettingsScreen(aggregate: aggregate),
                    ),
                  ),
                ),
                _QuickActionButton(
                  icon: Icons.pause_circle_outline,
                  label: 'Pause',
                  onTap: () => ref
                      .read(missionsProvider.notifier)
                      .pauseMission(aggregate.mission.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openReminderSettings(BuildContext context, MissionAggregate agg) {
    showModalBottomSheet(
      context: context,
      backgroundColor: RemindMeColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reminder Settings',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: const Text('Reminder Interval'),
              trailing: Text(
                  '${agg.settings.reminderIntervalSeconds ~/ 3600}h'),
            ),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Retry Interval (If No)'),
              trailing:
                  Text('${agg.settings.retryIntervalSeconds ~/ 60}m'),
            ),
            ListTile(
              leading: const Icon(Icons.tag),
              title: const Text('Max Retries'),
              trailing: Text('${agg.settings.maxRetries} times'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: RemindMeColors.textPrimary),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// Screen 10: Mission Paused
class _MissionPausedView extends ConsumerWidget {
  const _MissionPausedView({required this.aggregate});
  final MissionAggregate aggregate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(aggregate.mission.name)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: RemindMeColors.steelBlueDeep,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.pause,
                  color: RemindMeColors.steelBlue, size: 36),
            ),
            const SizedBox(height: 20),
            Text('Mission Paused',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            const Text(
              'This mission is paused. Reactivate it to resume reminders from your next pending task.',
              textAlign: TextAlign.center,
              style: TextStyle(color: RemindMeColors.textSecondary),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () async {
                final all = ref.read(missionsProvider).valueOrNull ?? [];
                final active =
                    all.where((m) => m.mission.status == 'active').toList();
                if (active.length >= 3) {
                  final choice = await ActiveMissionLimitScreen.show(
                    context,
                    activeMissions: active,
                  );
                  if (choice == null) return;
                  if (choice == 'pause_oldest') {
                    await ref
                        .read(missionsProvider.notifier)
                        .pauseMission(active.first.mission.id);
                  } else {
                    await ref
                        .read(missionsProvider.notifier)
                        .deleteMission(choice);
                  }
                }
                await ref.read(missionsProvider.notifier).reactivateMission(
                      aggregate.mission.id,
                      Duration(
                          seconds: aggregate.settings.reminderIntervalSeconds),
                    );
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Reactivate'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const TasksScreen()),
              ),
              child: const Text('View Tasks'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 12: Completion Screen
class _MissionCompletedView extends StatelessWidget {
  const _MissionCompletedView({required this.aggregate});
  final MissionAggregate aggregate;

  @override
  Widget build(BuildContext context) {
    final days = aggregate.mission.completedAt != null
        ? aggregate.mission.completedAt!
            .difference(aggregate.mission.createdAt)
            .inDays
            .clamp(1, 9999)
        : 1;

    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: RemindMeColors.steelBlueDeep,
                shape: BoxShape.circle,
                border: Border.all(color: RemindMeColors.steelBlue, width: 2),
              ),
              child: const Icon(Icons.check,
                  color: RemindMeColors.steelBlue, size: 44),
            ),
            const SizedBox(height: 20),
            Text('Mission Completed!',
                style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 8),
            Text(aggregate.mission.name,
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            '${aggregate.completedCount} / ${aggregate.totalCount}',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          const Text('Tasks',
                              style:
                                  TextStyle(color: RemindMeColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            '$days ${days == 1 ? 'Day' : 'Days'}',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          const Text('Duration',
                              style:
                                  TextStyle(color: RemindMeColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
