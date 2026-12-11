import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import 'package:twese/app.dart';
import 'package:twese/features/auth/auth_repository.dart';
import 'package:twese/features/home/server_status.dart';

/// Pretend sign-in service: the code 123456 always works, nothing else does.
class FakeAuthRepository implements AuthRepository {
  final _changes = StreamController<bool>.broadcast();
  bool _signedIn = false;
  final sentTo = <String>[];

  @override
  bool get isSignedIn => _signedIn;

  @override
  Stream<bool> get signedInChanges => _changes.stream;

  @override
  Future<void> sendCode(String phone) async => sentTo.add(phone);

  @override
  Future<void> verifyCode(String phone, String code) async {
    if (code != '123456') {
      throw const AuthException('bad code', code: 'otp_expired');
    }
    _signedIn = true;
    _changes.add(true);
  }

  @override
  Future<void> signOut() async {
    _signedIn = false;
    _changes.add(false);
  }
}

void main() {
  late FakeAuthRepository auth;

  Widget app() => ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          serverReachableProvider.overrideWith((ref) async => true),
        ],
        child: const TweseApp(),
      );

  setUp(() => auth = FakeAuthRepository());

  testWidgets('a signed-out user lands on the phone screen', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Enter your phone number'), findsOneWidget);
  });

  testWidgets('Send code stays disabled until the number is valid', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    FilledButton button() =>
        tester.widget<FilledButton>(find.byKey(const Key('send-code-button')));

    expect(button().onPressed, isNull);
    await tester.enterText(find.byKey(const Key('phone-field')), '078000');
    await tester.pump();
    expect(button().onPressed, isNull);
    await tester.enterText(find.byKey(const Key('phone-field')), '0780000001');
    await tester.pump();
    expect(button().onPressed, isNotNull);
  });

  testWidgets('full sign-in and sign-out', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    // Phone number -> code is sent to the full +250 number.
    await tester.enterText(find.byKey(const Key('phone-field')), '0780000001');
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-code-button')));
    await tester.pumpAndSettle();
    expect(auth.sentTo, ['+250780000001']);
    expect(find.text('Enter the code'), findsOneWidget);

    // A wrong code shows an error and keeps the user signed out.
    await tester.enterText(find.byKey(const Key('code-field')), '000000');
    await tester.pumpAndSettle();
    expect(find.textContaining('wrong or has expired'), findsOneWidget);
    expect(auth.isSignedIn, isFalse);

    // The right code opens Home.
    await tester.enterText(find.byKey(const Key('code-field')), '123456');
    await tester.pumpAndSettle();
    expect(find.text('Twese'), findsOneWidget);
    expect(find.byKey(const Key('sign-out-button')), findsOneWidget);

    // Signing out goes back to the phone screen.
    await tester.tap(find.byKey(const Key('sign-out-button')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your phone number'), findsOneWidget);
  });
}
