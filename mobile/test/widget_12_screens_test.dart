import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:remindme/core/storage/secure_storage.dart';
import 'package:remindme/core/theme/app_theme.dart';
import 'package:remindme/data/local/app_database.dart';
import 'package:remindme/data/repositories/local_mission_repository.dart';
import 'package:remindme/presentation/providers/app_providers.dart';
import 'package:remindme/presentation/screens/active_mission_limit_screen.dart';
import 'package:remindme/presentation/screens/auth_screens.dart';
import 'package:remindme/presentation/screens/completed_missions_screen.dart';
import 'package:remindme/presentation/screens/create_mission_screen.dart';
import 'package:remindme/presentation/screens/home_dashboard_screen.dart';
import 'package:remindme/presentation/screens/settings_screen.dart';
import 'package:remindme/presentation/screens/task_notification_preview_screen.dart';
import 'package:remindme/presentation/screens/tasks_screen.dart';
import 'package:remindme/services/api_client.dart';

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(super.storage, super.api);

  @override
  Future<void> restoreSession() async {
    state = const AsyncValue.data(null);
  }
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Widget wrapWithTheme(Widget child) {
    final testDb = AppDatabase(NativeDatabase.memory());
    final storage = SecureSessionStorage();
    final api = ApiClient(storage: storage);

    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          ref.onDispose(testDb.close);
          return testDb;
        }),
        authProvider.overrideWith((_) => _FakeAuthNotifier(storage, api)),
        missionsProvider.overrideWith(
          (ref) => MissionsNotifier(
            db: testDb,
            repo: ref.watch(localRepoProvider),
            notifications: ref.watch(notificationServiceProvider),
            syncService: ref.watch(syncServiceProvider),
            userId: null,
          ),
        ),
        preferencesProvider.overrideWith((_) async => null),
      ],
      child: MaterialApp(
        theme: RemindMeTheme.dark(),
        home: child,
      ),
    );
  }

  group('RemindMe 12-Screen UI Smoke & Interaction Tests', () {
    testWidgets('Screen 1: HomeDashboardScreen renders branding and New Mission',
        (tester) async {
      await tester.pumpWidget(wrapWithTheme(const HomeDashboardScreen()));
      await tester.pump();
      expect(find.text('RemindMe'), findsOneWidget);
      expect(find.text('New Mission'), findsOneWidget);
    });

    testWidgets(
        'Screen 2 & 3: CreateMissionScreen validates and advances to Add Tasks',
        (tester) async {
      await tester.pumpWidget(wrapWithTheme(const CreateMissionScreen()));
      await tester.pump();
      expect(find.text('Create Mission'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Learn Python');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Add Tasks'), findsOneWidget);
    });

    testWidgets(
        'Screen 6: TaskNotificationPreviewScreen displays YES and NO actions',
        (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(const TaskNotificationPreviewScreen()),
      );
      await tester.pump();
      expect(find.text('Mission: Learn Python'), findsOneWidget);
      expect(find.text('YES'), findsOneWidget);
      expect(find.text('NO'), findsOneWidget);
    });

    testWidgets('Screen 8: ActiveMissionLimitScreen shows limit and Cancel',
        (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const ActiveMissionLimitScreen(
              activeMissions: <MissionAggregate>[]),
        ),
      );
      await tester.pump();
      expect(find.text('Active Mission Limit'), findsWidgets);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('AuthGateScreen toggles between Sign In and Create Account',
        (tester) async {
      await tester.pumpWidget(wrapWithTheme(const AuthGateScreen()));
      await tester.pump();
      expect(find.text('Sign In'), findsOneWidget);
      await tester.tap(find.text('Need an account? Register'));
      await tester.pumpAndSettle();
      expect(find.text('Create Account'), findsOneWidget);
    });

    testWidgets('Screen 7: TasksScreen renders cleanly with empty state',
        (tester) async {
      await tester.pumpWidget(wrapWithTheme(const TasksScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Tasks'), findsOneWidget);
    });

    testWidgets(
        'Screen 9: CompletedMissionsScreen renders cleanly with empty state',
        (tester) async {
      await tester.pumpWidget(wrapWithTheme(const CompletedMissionsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Completed'), findsOneWidget);
    });

    testWidgets('Screen 11: SettingsScreen renders cleanly', (tester) async {
      await tester.pumpWidget(wrapWithTheme(const SettingsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
    });
  });
}
