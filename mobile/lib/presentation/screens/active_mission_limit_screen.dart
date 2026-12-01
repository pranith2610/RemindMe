import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/local_mission_repository.dart';
import '../widgets/remindme_widgets.dart';

/// Screen 8: Active Mission Limit
/// Shown when user tries to create or activate more than 3 active missions.
/// Allows either auto-pausing the 1st-created active mission or deleting one.
class ActiveMissionLimitScreen extends StatelessWidget {
  const ActiveMissionLimitScreen({
    super.key,
    required this.activeMissions,
  });

  final List<MissionAggregate> activeMissions;

  static Future<String?> show(
    BuildContext context, {
    required List<MissionAggregate> activeMissions,
  }) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ActiveMissionLimitScreen(activeMissions: activeMissions),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final oldest = activeMissions.isNotEmpty ? activeMissions.first : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Mission Limit'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(null),
        ),
      ),
      body: RemindMeResponsiveBody(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: RemindMeColors.steelBlueDeep,
                  shape: BoxShape.circle,
                  border: Border.all(color: RemindMeColors.steelBlue),
                ),
                child: const Icon(
                  Icons.layers_outlined,
                  color: RemindMeColors.steelBlue,
                  size: 34,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Active Mission Limit',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                'You can have up to 3 active missions at once. Pause your oldest active mission automatically or delete one to continue.',
                textAlign: TextAlign.center,
                style: TextStyle(color: RemindMeColors.textSecondary),
              ),
              const SizedBox(height: 28),
              if (oldest != null) ...[
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop('pause_oldest'),
                  child: Text('Auto-Pause "${oldest.mission.name}"'),
                ),
                const SizedBox(height: 16),
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Or delete an existing active mission:',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 10),
              for (final m in activeMissions) ...[
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(m.mission.name),
                    subtitle: Text('${m.completedCount} / ${m.totalCount} tasks'),
                    trailing: TextButton(
                      onPressed: () => Navigator.of(context).pop(m.mission.id),
                      child: const Text(
                        'Delete',
                        style: TextStyle(color: RemindMeColors.dangerMuted),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(null),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
