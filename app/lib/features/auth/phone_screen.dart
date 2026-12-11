import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_repository.dart';
import 'phone_number.dart';

/// Step 1 of sign-in: the user types their phone number and we send a code.
class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _controller = TextEditingController();
  bool _sending = false;
  String? _error;

  /// The full number (+250...) if what was typed is valid, otherwise null.
  String? get _phone => normalizeRwandanPhone(_controller.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final phone = _phone;
    if (phone == null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).sendCode(phone);
      if (mounted) context.push('/sign-in/code', extra: phone);
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typed = _controller.text.trim();
    // Only complain about the format once something has been typed.
    final formatError = typed.isNotEmpty && _phone == null && typed.length >= 9
        ? 'Enter a Rwandan mobile number, for example 078 123 4567'
        : null;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 48),
            Text(
              'Twese',
              style: theme.textTheme.displaySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            Text('Enter your phone number', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'We will send you a 6-digit code by SMS.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            TextField(
              key: const Key('phone-field'),
              controller: _controller,
              keyboardType: TextInputType.phone,
              autofocus: true,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9 +\-]')),
                LengthLimitingTextInputFormatter(16),
              ],
              decoration: InputDecoration(
                prefixText: '$rwandaPrefix ',
                hintText: '78 123 4567',
                border: const OutlineInputBorder(),
                errorText: formatError,
              ),
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _sendCode(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('send-code-button'),
              onPressed: _phone != null && !_sending ? _sendCode : null,
              child: _sending
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Send code'),
            ),
          ],
        ),
      ),
    );
  }
}
