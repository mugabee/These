import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_repository.dart';
import 'server_status.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        actions: [
          // Temporary place for sign-out; it moves to the profile screen later.
          TextButton(
            key: const Key('sign-out-button'),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            child: const Text('Sign out'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Twese',
                style: theme.textTheme.displayMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // Developer check only: never shown in the real (release) app.
              if (kDebugMode) ...[
                const SizedBox(height: 24),
                const _ServerStatusLine(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows whether the app can reach the Supabase server. Tap to check again.
class _ServerStatusLine extends ConsumerWidget {
  const _ServerStatusLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(serverReachableProvider);
    final text = switch (status) {
      AsyncData(value: true) => 'Server: connected ✓',
      AsyncData(value: false) => 'Server: not reachable ✗',
      _ => 'Server: checking…',
    };
    return TextButton(
      onPressed: () => ref.invalidate(serverReachableProvider),
      child: Text(text),
    );
  }
}
