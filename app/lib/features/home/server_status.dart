import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/supabase_config.dart';

/// True if the Supabase server answers, false if it cannot be reached.
/// Used only by the debug status line on the home screen.
final serverReachableProvider = FutureProvider<bool>((ref) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  try {
    // Supabase's sign-in service has a simple "are you alive?" address.
    final request = await client.getUrl(Uri.parse('$supabaseUrl/auth/v1/health'));
    request.headers.set('apikey', supabasePublishableKey);
    final response = await request.close().timeout(const Duration(seconds: 5));
    await response.drain<void>();
    return response.statusCode == 200;
  } catch (_) {
    // No network, wrong address, or Supabase not running.
    return false;
  } finally {
    client.close(force: true);
  }
});
