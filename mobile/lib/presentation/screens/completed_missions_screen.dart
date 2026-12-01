import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import 'mission_detail_screen.dart';

/// Screen 9: Completed Missions
class CompletedMissionsScreen extends ConsumerWidget {
  const CompletedMissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missions = ref.watch(missionsProvider).valueOrNull ?? [];
    final completed =
        missions.where((m) => m.mission.status == 'completed').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Completed')),
      body: completed.isEmpty
          ? const Center(
              child: Text(
                'No completed missions yet.',
                style: TextStyle(color: RemindMeColors.textSecondary),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: completed.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, idx) {
                final agg = completed[idx];
                final dateStr = agg.mission.completedAt != null
                    ? DateFormat('dd MMM yyyy')
                        .format(agg.mission.completedAt!.toLocal())
                    : '';
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.check_circle,
                        color: RemindMeColors.steelBlue),
                    title: Text(agg.mission.name),
                    subtitle: Text('Completed on $dateStr'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            MissionDetailScreen(missionId: agg.mission.id),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
