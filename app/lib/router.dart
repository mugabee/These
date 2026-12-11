import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/auth_repository.dart';
import 'features/auth/code_screen.dart';
import 'features/auth/phone_screen.dart';
import 'features/home/home_screen.dart';

/// All the app's screens and their addresses.
///
/// Signed-out users can only see the sign-in screens; signed-in users are
/// sent away from them to Home. The router re-checks this every time the
/// user signs in or out.
final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  final refresh = _StreamListenable(auth.signedInChanges);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final onSignIn = state.matchedLocation.startsWith('/sign-in');
      if (!auth.isSignedIn) return onSignIn ? null : '/sign-in';
      if (onSignIn) return '/';
      return null; // stay where you are
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        name: 'sign-in',
        builder: (context, state) => const PhoneScreen(),
        routes: [
          GoRoute(
            path: 'code',
            name: 'sign-in-code',
            // The phone number is passed from the phone screen. If it is
            // missing (for example after the app restarts), go back a step.
            redirect: (context, state) => state.extra is String ? null : '/sign-in',
            builder: (context, state) => CodeScreen(phone: state.extra! as String),
          ),
        ],
      ),
    ],
  );
});

/// Tells the router to re-check its redirect whenever [stream] emits.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
