import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import '../widgets/remindme_widgets.dart';
import 'task_notification_preview_screen.dart';

/// Screen 11: App Settings
/// Includes Sleep Mode (scheduled + manual), Enable Subtasks toggle (max 5/mission),
/// Sync & Backup, and Account/Logout.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;
    final prefsAsync = ref.watch(preferencesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: prefsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (prefs) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (user != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.person_outline,
                        color: RemindMeColors.steelBlue),
                    title: Text(user.fullName),
                    subtitle: Text(user.email),
                  ),
                ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.notifications_none),
                      title: const Text('Notifications'),
                      subtitle: const Text('Preview actionable YES / NO alert'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TaskNotificationPreviewScreen(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.bedtime_outlined),
                      title: const Text('Sleep Mode (Scheduled)'),
                      subtitle: Text(
                        prefs == null
                            ? '22:30 - 07:00'
                            : '${prefs.sleepStartTime} - ${prefs.sleepEndTime}',
                      ),
                      value: prefs?.sleepModeEnabled ?? false,
                      onChanged: user == null
                          ? null
                          : (val) async {
                              await ref
                                  .read(localRepoProvider)
                                  .updatePreferences(user.userId,
                                      sleepModeEnabled: val);
                              ref.invalidate(preferencesProvider);
                            },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.nights_stay_outlined),
                      title: const Text('Manual Sleep Mode'),
                      subtitle: const Text(
                          'Pause all reminder countdowns immediately'),
                      value: prefs?.manualSleepActive ?? false,
                      onChanged: user == null
                          ? null
                          : (val) async {
                              await ref
                                  .read(localRepoProvider)
                                  .updatePreferences(user.userId,
                                      manualSleepActive: val);
                              ref.invalidate(preferencesProvider);
                            },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.account_tree_outlined),
                      title: const Text('Enable Subtasks'),
                      subtitle: const Text(
                          'Allow up to 5 subtasks per mission when creating'),
                      value: prefs?.subtasksEnabled ?? false,
                      onChanged: user == null
                          ? null
                          : (val) async {
                              await ref
                                  .read(localRepoProvider)
                                  .updatePreferences(user.userId,
                                      subtasksEnabled: val);
                              ref.invalidate(preferencesProvider);
                            },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.sync),
                      title: const Text('Sync Now'),
                      subtitle: const Text('Push offline changes to cloud'),
                      onTap: user == null
                          ? null
                          : () async {
                              final summary = await ref
                                  .read(syncServiceProvider)
                                  .syncNow(user.userId);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Sync: ${summary.state.name} (${summary.pendingCount} pending)'),
                                  ),
                                );
                              }
                            },
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.dark_mode_outlined),
                      title: Text('Appearance'),
                      trailing: Text('Dark',
                          style: TextStyle(color: RemindMeColors.textSecondary)),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text('About RemindMe'),
                      trailing: Text('v1.0.0',
                          style: TextStyle(color: RemindMeColors.textSecondary)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => ref.read(authProvider.notifier).logout(),
                icon: const Icon(Icons.logout,
                    color: RemindMeColors.dangerMuted),
                label: const Text(
                  'Log Out',
                  style: TextStyle(color: RemindMeColors.dangerMuted),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
