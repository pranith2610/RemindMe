import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/local_mission_repository.dart';
import '../providers/app_providers.dart';
import '../widgets/remindme_widgets.dart';

enum _TaskFilter { all, pending, done }

/// Screen 7: Task Management
/// View, complete, reopen, skip, edit, delete, or add tasks at any time.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  _TaskFilter _filter = _TaskFilter.all;

  @override
  Widget build(BuildContext context) {
    final missions = ref.watch(missionsProvider).valueOrNull ?? [];
    final activeMissions =
        missions.where((m) => m.mission.status != 'completed').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      floatingActionButton: activeMissions.isEmpty
          ? null
          : FloatingActionButton(
              backgroundColor: RemindMeColors.steelBlue,
              foregroundColor: RemindMeColors.background,
              onPressed: () => _showAddTaskDialog(context, activeMissions),
              child: const Icon(Icons.add),
            ),
      body: RemindMeResponsiveBody(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _FilterPill(
                    label: 'All',
                    selected: _filter == _TaskFilter.all,
                    onTap: () => setState(() => _filter = _TaskFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Pending',
                    selected: _filter == _TaskFilter.pending,
                    onTap: () => setState(() => _filter = _TaskFilter.pending),
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Done',
                    selected: _filter == _TaskFilter.done,
                    onTap: () => setState(() => _filter = _TaskFilter.done),
                  ),
                ],
              ),
            ),
            Expanded(
              child: activeMissions.isEmpty
                  ? const Center(
                      child: Text(
                        'No tasks in active or paused missions.',
                        style: TextStyle(color: RemindMeColors.textSecondary),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final agg in activeMissions) ...[
                          Text(agg.mission.name,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          for (final task in agg.topLevelTasks)
                            if (_matchesFilter(task.status))
                              Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: IconButton(
                                    icon: Icon(
                                      task.status == 'completed'
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color: task.status == 'completed'
                                          ? RemindMeColors.steelBlue
                                          : RemindMeColors.textMuted,
                                    ),
                                    onPressed: () {
                                      if (task.status == 'pending') {
                                        ref
                                            .read(missionsProvider.notifier)
                                            .completeTask(
                                                agg.mission.id, task.id);
                                      } else {
                                        ref
                                            .read(missionsProvider.notifier)
                                            .reopenTask(task.id);
                                      }
                                    },
                                  ),
                                  title: Text(
                                    task.title,
                                    style: TextStyle(
                                      decoration: task.status == 'completed'
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: task.status == 'skipped'
                                          ? RemindMeColors.warningMuted
                                          : RemindMeColors.textPrimary,
                                    ),
                                  ),
                                  subtitle: task.status == 'skipped'
                                      ? const Text('Skipped',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color:
                                                  RemindMeColors.warningMuted))
                                      : null,
                                  trailing: PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert,
                                        color: RemindMeColors.textMuted),
                                    onSelected: (action) {
                                      if (action == 'skip') {
                                        ref
                                            .read(missionsProvider.notifier)
                                            .skipTask(agg, task.id);
                                      } else if (action == 'edit') {
                                        _showEditTaskDialog(
                                            context, task.id, task.title);
                                      } else if (action == 'reopen') {
                                        ref
                                            .read(missionsProvider.notifier)
                                            .reopenTask(task.id);
                                      } else if (action == 'delete') {
                                        ref
                                            .read(missionsProvider.notifier)
                                            .deleteTask(task.id);
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      if (task.status == 'pending')
                                        const PopupMenuItem(
                                            value: 'skip', child: Text('Skip')),
                                      if (task.status != 'pending')
                                        const PopupMenuItem(
                                            value: 'reopen',
                                            child: Text('Reopen')),
                                      const PopupMenuItem(
                                          value: 'edit', child: Text('Edit')),
                                      const PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Delete')),
                                    ],
                                  ),
                                ),
                              ),
                          const SizedBox(height: 16),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  bool _matchesFilter(String status) {
    switch (_filter) {
      case _TaskFilter.all:
        return true;
      case _TaskFilter.pending:
        return status == 'pending';
      case _TaskFilter.done:
        return status == 'completed';
    }
  }

  Future<void> _showAddTaskDialog(
    BuildContext context,
    List<MissionAggregate> missions,
  ) async {
    String selectedMissionId = missions.first.mission.id;
    final ctrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: RemindMeColors.surfaceCard,
          title: const Text('Add Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedMissionId,
                dropdownColor: RemindMeColors.surfaceElevated,
                items: missions
                    .map((m) => DropdownMenuItem(
                          value: m.mission.id,
                          child: Text(m.mission.name),
                        ))
                    .toList(),
                onChanged: (v) =>
                    setDialogState(() => selectedMissionId = v ?? selectedMissionId),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Task title'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                ref
                    .read(missionsProvider.notifier)
                    .addTaskToMission(selectedMissionId, ctrl.text);
                Navigator.of(ctx).pop();
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditTaskDialog(
    BuildContext context,
    String taskId,
    String currentTitle,
  ) async {
    final ctrl = TextEditingController(text: currentTitle);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: RemindMeColors.surfaceCard,
        title: const Text('Edit Task'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(missionsProvider.notifier).editTaskTitle(taskId, ctrl.text);
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: RemindMeColors.steelBlue,
      backgroundColor: RemindMeColors.surfaceCard,
      labelStyle: TextStyle(
        color: selected ? RemindMeColors.background : RemindMeColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
