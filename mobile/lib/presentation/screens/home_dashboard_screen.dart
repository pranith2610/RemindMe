import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/local_mission_repository.dart';
import '../providers/app_providers.dart';
import '../widgets/remindme_widgets.dart';
import 'create_mission_screen.dart';
import 'mission_detail_screen.dart';
import 'task_notification_preview_screen.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  String _formatInterval(int seconds) {
    if (seconds >= 3600) {
      final h = seconds ~/ 3600;
      return 'Every $h ${h == 1 ? 'hour' : 'hours'}';
    }
    final m = (seconds / 60).round();
    return 'Every $m min';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missionsAsync = ref.watch(missionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const RemindMeLogo(),
        actions: [
          IconButton(
            tooltip: 'Notification preview',
            icon: const Icon(Icons.notifications_none,
                color: RemindMeColors.textSecondary),
            onPressed: () {
              final active = (missionsAsync.valueOrNull ?? [])
                  .where((m) => m.mission.status == 'active')
                  .toList();
              final first = active.isNotEmpty ? active.first : null;
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TaskNotificationPreviewScreen(
                    missionName: first?.mission.name ?? 'Learn Python',
                    taskTitle: first?.currentPendingTask?.title ??
                        'Complete Python functions',
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Sync now',
            icon: const Icon(Icons.cloud_done_outlined,
                color: RemindMeColors.textSecondary),
            onPressed: () async {
              final user = ref.read(authProvider).valueOrNull;
              if (user != null) {
                await ref.read(syncServiceProvider).syncNow(user.userId);
              }
            },
          ),
        ],
      ),
      body: missionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (allMissions) {
          final active =
              allMissions.where((m) => m.mission.status == 'active').toList();
          final totalTasks =
              allMissions.fold<int>(0, (sum, m) => sum + m.totalCount);
          final doneTasks =
              allMissions.fold<int>(0, (sum, m) => sum + m.completedCount);

          return RemindMeResponsiveBody(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                RemindMeProgressCard(
                  title: 'Overall Progress',
                  completed: doneTasks,
                  total: totalTasks,
                ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Active Missions',
                      style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    '${active.length} / 3',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: RemindMeColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (active.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No active missions yet. Tap "+ New Mission" to start.',
                      style: TextStyle(color: RemindMeColors.textSecondary),
                    ),
                  ),
                ),
              for (final m in active) ...[
                _ActiveMissionCard(
                  aggregate: m,
                  intervalLabel:
                      _formatInterval(m.settings.reminderIntervalSeconds),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          MissionDetailScreen(missionId: m.mission.id),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CreateMissionScreen(),
                  ),
                ),
                icon: const Icon(Icons.add),
                label: const Text('New Mission'),
              ),
            ],
            ),
          );
        },
      ),
    );
  }
}

class _ActiveMissionCard extends StatelessWidget {
  const _ActiveMissionCard({
    required this.aggregate,
    required this.intervalLabel,
    required this.onTap,
  });

  final MissionAggregate aggregate;
  final String intervalLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pct = (aggregate.progress * 100).round();
    final current = aggregate.currentPendingTask;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: RemindMeColors.steelBlueDeep,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.code,
                        color: RemindMeColors.steelBlue, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(aggregate.mission.name,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          '${aggregate.completedCount} / ${aggregate.totalCount}  •  $intervalLabel',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$pct%',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: RemindMeColors.textSecondary),
                  ),
                ],
              ),
              if (current != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Current: ${current.title}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: RemindMeColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: aggregate.progress,
                  minHeight: 6,
                  backgroundColor: RemindMeColors.surfaceElevated,
                  valueColor:
                      const AlwaysStoppedAnimation(RemindMeColors.steelBlue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
