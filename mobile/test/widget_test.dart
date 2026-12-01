import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:remindme/core/storage/secure_storage.dart';
import 'package:remindme/core/theme/app_theme.dart';
import 'package:remindme/data/local/app_database.dart';
import 'package:remindme/presentation/providers/app_providers.dart';
import 'package:remindme/presentation/screens/auth_screens.dart';
import 'package:remindme/services/api_client.dart';

class _TestAuthNotifier extends AuthNotifier {
  _TestAuthNotifier(super.storage, super.api);

  @override
  Future<void> restoreSession() async {
    state = const AsyncValue.data(null);
  }
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('RemindMe renders AuthGateScreen when unauthenticated',
      (WidgetTester tester) async {
    final testDb = AppDatabase(NativeDatabase.memory());
    final storage = SecureSessionStorage();
    final api = ApiClient(storage: storage);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) {
            ref.onDispose(testDb.close);
            return testDb;
          }),
          authProvider.overrideWith((_) => _TestAuthNotifier(storage, api)),
        ],
        child: MaterialApp(
          theme: RemindMeTheme.dark(),
          home: const AuthGateScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('RemindMe'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
