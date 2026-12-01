import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/screens/auth_screens.dart';
import 'presentation/screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: RemindMeApp()));
}

class RemindMeApp extends ConsumerStatefulWidget {
  const RemindMeApp({super.key});

  @override
  ConsumerState<RemindMeApp> createState() => _RemindMeAppState();
}

class _RemindMeAppState extends ConsumerState<RemindMeApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(notificationServiceProvider).initialize(
        onForegroundResponse: (_) {
          ref.read(missionsProvider.notifier).refresh();
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      title: 'RemindMe',
      debugShowCheckedModeBanner: false,
      theme: RemindMeTheme.dark(),
      home: authState.when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (_, __) => const AuthGateScreen(),
        data: (session) =>
            session == null ? const AuthGateScreen() : const MainShell(),
      ),
    );
  }
}
