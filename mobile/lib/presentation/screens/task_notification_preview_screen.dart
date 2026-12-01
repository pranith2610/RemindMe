import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/remindme_widgets.dart';

/// Screen 6: Task Notification Preview
/// Displays a non-faked, explicit preview of the actionable OS notification
/// ("YES" and "NO" actions) so users can inspect how reminders look.
class TaskNotificationPreviewScreen extends StatelessWidget {
  const TaskNotificationPreviewScreen({
    super.key,
    this.missionName = 'Learn Python',
    this.taskTitle = 'Complete Python functions',
  });

  final String missionName;
  final String taskTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Preview')),
      body: RemindMeResponsiveBody(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: RemindMeColors.surfaceCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: RemindMeColors.borderSubtle),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: RemindMeColors.steelBlue, size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Preview only: live reminders are scheduled through the OS notification service.',
                        style: TextStyle(
                          fontSize: 12,
                          color: RemindMeColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                '2:00',
                style: Theme.of(context)
                    .textTheme
                    .headlineLarge
                    ?.copyWith(fontSize: 52, fontWeight: FontWeight.w500),
              ),
              const Text(
                'Wed, 23 Apr',
                style: TextStyle(color: RemindMeColors.textSecondary),
              ),
              const SizedBox(height: 28),
              Card(
                color: RemindMeColors.surfaceElevated,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.check_circle_outline,
                              color: RemindMeColors.steelBlue, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'RemindMe  •  Now',
                            style: TextStyle(
                              fontSize: 12,
                              color: RemindMeColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Mission: $missionName',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Did you complete this task?',
                        style: TextStyle(color: RemindMeColors.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Current task: $taskTitle',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Preview: YES marks task complete & starts next interval.'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('YES'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Preview: NO keeps task active & schedules retry.'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.close, size: 18),
                              label: const Text('NO'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
