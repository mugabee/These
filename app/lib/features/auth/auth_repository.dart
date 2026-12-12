import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';

/// Everything the app needs from sign-in, in one place.
/// Screens use this instead of calling Supabase directly, so tests can
/// replace it with a fake.
class AuthRepository {
  AuthRepository(this._auth);

  final GoTrueClient _auth;

  bool get isSignedIn => _auth.currentSession != null;

  /// Emits true/false whenever the user signs in or out.
  Stream<bool> get signedInChanges =>
      _auth.onAuthStateChange.map((state) => state.session != null);

  /// Sends a 6-digit code by SMS. [phone] must look like "+250780000001".
  Future<void> sendCode(String phone) => _auth.signInWithOtp(phone: phone);

  /// Checks the code. On success the user is signed in.
  Future<void> verifyCode(String phone, String code) =>
      _auth.verifyOTP(phone: phone, token: code, type: OtpType.sms);

  Future<void> signOut() => _auth.signOut();
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(Supabase.instance.client.auth),
);

/// Turns a sign-in error into a short message in the user's language.
String authErrorMessage(Object error, AppLocalizations l10n) {
  if (error is AuthRetryableFetchException) return l10n.errorNoConnection;
  if (error is AuthException) {
    switch (error.code) {
      case 'otp_expired':
        return l10n.errorWrongCode;
      case 'over_sms_send_rate_limit':
      case 'over_request_rate_limit':
        return l10n.errorTooManyTries;
      case 'sms_send_failed':
        return l10n.errorSmsFailed;
    }
  }
  return l10n.errorGeneric;
}
