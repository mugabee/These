import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'avatar.dart';
import 'my_profile.dart';
import 'pick_photo.dart';
import 'profile_repository.dart';

/// Shown once, after the first sign-in: first name (required) and photo (optional).
/// When the name is saved, the router moves on to Home by itself.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _nameController = TextEditingController();
  Uint8List? _photo;
  bool _saving = false;
  String? _nameError;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    final bytes = await pickProfilePhoto(context);
    if (bytes != null) setState(() => _photo = bytes);
  }

  Future<void> _continue() async {
    final nameError = validateFirstName(_nameController.text);
    setState(() {
      _nameError = nameError;
      _error = null;
    });
    if (nameError != null) return;

    setState(() => _saving = true);
    final profile = ref.read(myProfileProvider.notifier);
    try {
      // Photo first: saving the name is what moves the user on to Home.
      if (_photo != null) await profile.setPhoto(_photo!);
      await profile.saveFirstName(_nameController.text);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not save. Check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            Text('Welcome to Twese!', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text('Other riders and drivers will see your first name and photo.'),
            const SizedBox(height: 32),
            Center(
              child: GestureDetector(
                onTap: _saving ? null : _choosePhoto,
                child: Avatar(bytes: _photo, name: _nameController.text, radius: 56),
              ),
            ),
            Center(
              child: TextButton.icon(
                key: const Key('choose-photo-button'),
                onPressed: _saving ? null : _choosePhoto,
                icon: const Icon(Icons.photo_camera),
                label: Text(_photo == null ? 'Add a photo (optional)' : 'Change photo'),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              key: const Key('first-name-field'),
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              maxLength: 50,
              decoration: InputDecoration(
                labelText: 'First name',
                border: const OutlineInputBorder(),
                errorText: _nameError,
              ),
              onChanged: (_) => setState(() => _nameError = null),
              onSubmitted: (_) => _continue(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('welcome-continue-button'),
              onPressed: _saving ? null : _continue,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
