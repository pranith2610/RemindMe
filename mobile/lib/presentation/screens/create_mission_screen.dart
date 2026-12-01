import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import 'active_mission_limit_screen.dart';

class _DraftTask {
  _DraftTask({required this.title, List<String>? subtasks})
      : subtasks = subtasks ?? [];
  String title;
  List<String> subtasks;
}

class CreateMissionScreen extends ConsumerStatefulWidget {
  const CreateMissionScreen({super.key});

  @override
  ConsumerState<CreateMissionScreen> createState() =>
      _CreateMissionScreenState();
}

class _CreateMissionScreenState extends ConsumerState<CreateMissionScreen> {
  int _step = 0; // 0 = Create Mission (Screen 2), 1 = Add Tasks (Screen 3)
  final _nameCtrl = TextEditingController();
  final _taskCtrl = TextEditingController();

  int _reminderHours = 5;
  int _retryHours = 1;
  DateTime? _deadline;
  final List<_DraftTask> _tasks = [];

  int get _totalSubtasks =>
      _tasks.fold(0, (sum, t) => sum + t.subtasks.length);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _taskCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitMission() async {
    if (_nameCtrl.text.trim().isEmpty || _tasks.isEmpty) return;

    final allMissions = ref.read(missionsProvider).valueOrNull ?? [];
    final activeMissions =
        allMissions.where((m) => m.mission.status == 'active').toList();

    bool pauseOldest = false;
    String? deleteMissionId;

    if (activeMissions.length >= 3) {
      final choice = await ActiveMissionLimitScreen.show(
        context,
        activeMissions: activeMissions,
      );
      if (choice == null) return; // cancelled
      if (choice == 'pause_oldest') {
        pauseOldest = true;
      } else {
        deleteMissionId = choice;
      }
    }

    await ref.read(missionsProvider.notifier).createMission(
          name: _nameCtrl.text.trim(),
          reminderInterval: Duration(hours: _reminderHours),
          retryInterval: Duration(hours: _retryHours),
          deadlineAt: _deadline,
          tasks: _tasks
              .map((t) => (title: t.title, subtasks: t.subtasks))
              .toList(),
          pauseOldestIfLimitReached: pauseOldest,
          deleteMissionIdIfLimitReached: deleteMissionId,
        );

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(preferencesProvider).valueOrNull;
    final subtasksEnabled = prefs?.subtasksEnabled ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(_step == 0 ? 'Create Mission' : 'Add Tasks'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () {
            if (_step == 1) {
              setState(() => _step = 0);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: _step == 0
          ? _buildMissionStep(context)
          : _buildTasksStep(context, subtasksEnabled),
    );
  }

  Widget _buildMissionStep(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: RemindMeColors.steelBlueDeep,
              shape: BoxShape.circle,
              border: Border.all(color: RemindMeColors.steelBlue),
            ),
            child: const Icon(Icons.track_changes,
                color: RemindMeColors.steelBlue, size: 30),
          ),
        ),
        const SizedBox(height: 24),
        Text('Mission Name *', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(hintText: 'e.g. Learn Python'),
        ),
        const SizedBox(height: 18),
        Text('Reminder Interval *',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          value: _reminderHours,
          dropdownColor: RemindMeColors.surfaceElevated,
          items: const [1, 2, 3, 5, 8, 12, 24]
              .map((h) => DropdownMenuItem(
                    value: h,
                    child: Text('Every $h ${h == 1 ? 'hour' : 'hours'}'),
                  ))
              .toList(),
          onChanged: (v) => setState(() => _reminderHours = v ?? 5),
        ),
        const SizedBox(height: 18),
        Text('Retry Interval (If No)',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          value: _retryHours,
          dropdownColor: RemindMeColors.surfaceElevated,
          items: const [1, 2, 3, 4]
              .map((h) => DropdownMenuItem(
                    value: h,
                    child: Text('After $h ${h == 1 ? 'hour' : 'hours'}'),
                  ))
              .toList(),
          onChanged: (v) => setState(() => _retryHours = v ?? 1),
        ),
        const SizedBox(height: 18),
        Text('Deadline (Optional)',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: DateTime.now().add(const Duration(days: 7)),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
            );
            if (picked != null) setState(() => _deadline = picked);
          },
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text(
            _deadline == null
                ? 'Select Optional Deadline'
                : '${_deadline!.year}-${_deadline!.month.toString().padLeft(2, '0')}-${_deadline!.day.toString().padLeft(2, '0')}',
          ),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () {
            if (_nameCtrl.text.trim().isEmpty) return;
            setState(() => _step = 1);
          },
          child: const Text('Next'),
        ),
      ],
    );
  }

  Widget _buildTasksStep(BuildContext context, bool subtasksEnabled) {
    return Column(
      children: [
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _tasks.length,
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (newIndex > oldIndex) newIndex--;
                final item = _tasks.removeAt(oldIndex);
                _tasks.insert(newIndex, item);
              });
            },
            itemBuilder: (ctx, idx) {
              final task = _tasks[idx];
              return Card(
                key: ValueKey('draft_${idx}_${task.title}'),
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_box_outline_blank,
                              color: RemindMeColors.textMuted),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(task.title,
                                style: Theme.of(context).textTheme.titleMedium),
                          ),
                          if (subtasksEnabled && _totalSubtasks < 5)
                            IconButton(
                              tooltip: 'Add subtask (${5 - _totalSubtasks} left)',
                              icon: const Icon(Icons.subdirectory_arrow_right,
                                  color: RemindMeColors.steelBlue, size: 20),
                              onPressed: () async {
                                final sub = await _promptSubtask(context);
                                if (sub != null &&
                                    sub.isNotEmpty &&
                                    _totalSubtasks < 5) {
                                  setState(() => task.subtasks.add(sub));
                                }
                              },
                            ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: RemindMeColors.textMuted, size: 20),
                            onPressed: () =>
                                setState(() => _tasks.removeAt(idx)),
                          ),
                          const Icon(Icons.drag_handle,
                              color: RemindMeColors.textMuted),
                        ],
                      ),
                      if (task.subtasks.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 34, top: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: task.subtasks
                                .map((s) => Text('• $s',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        color: RemindMeColors.textSecondary)))
                                .toList(),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Add a task (up to 100)...',
                      ),
                      onSubmitted: (_) => _addDraftTask(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _tasks.length >= 100 ? null : _addDraftTask,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                subtasksEnabled
                    ? '${_tasks.length} Tasks  •  $_totalSubtasks / 5 Subtasks'
                    : '${_tasks.length} Tasks Added',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _tasks.isEmpty ? null : _submitMission,
                child: const Text('Create Mission'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _addDraftTask() {
    final text = _taskCtrl.text.trim();
    if (text.isEmpty || _tasks.length >= 100) return;
    setState(() {
      _tasks.add(_DraftTask(title: text));
      _taskCtrl.clear();
    });
  }

  Future<String?> _promptSubtask(BuildContext context) {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: RemindMeColors.surfaceCard,
        title: const Text('Add Subtask (Max 5 per mission)'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Subtask title'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
