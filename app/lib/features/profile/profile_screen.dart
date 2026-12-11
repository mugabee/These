import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_repository.dart';
import 'avatar.dart';
import 'my_profile.dart';
import 'pick_photo.dart';
import 'profile_repository.dart';

/// Change your first name or photo, and sign out.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _nameController;
  bool _busy = false;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final name = ref.read(myProfileProvider).value?.firstName ?? '';
    _nameController = TextEditingController(text: name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// Runs [action] with a spinner, and shows [done] or an error message after.
  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save. Check your connection and try again.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveName() async {
    final error = validateFirstName(_nameController.text);
    setState(() => _nameError = error);
    if (error != null) return;
    FocusScope.of(context).unfocus();
    await _run(
      () => ref.read(myProfileProvider.notifier).saveFirstName(_nameController.text),
      'Name saved',
    );
  }

  Future<void> _changePhoto() async {
    final bytes = await pickProfilePhoto(context);
    if (bytes == null) return;
    await _run(() => ref.read(myProfileProvider.notifier).setPhoto(bytes), 'Photo saved');
  }

  Future<void> _removePhoto() =>
      _run(() => ref.read(myProfileProvider.notifier).removePhoto(), 'Photo removed');

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(myProfileProvider).value;
    final theme = Theme.of(context);
    final savedName = profile?.firstName ?? '';
    final nameChanged = _nameController.text.trim() != savedName;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Avatar(photoPath: profile?.photoPath, name: savedName, radius: 56),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  key: const Key('change-photo-button'),
                  onPressed: _busy ? null : _changePhoto,
                  icon: const Icon(Icons.photo_camera),
                  label: Text(profile?.photoPath == null ? 'Add photo' : 'Change photo'),
                ),
                if (profile?.photoPath != null)
                  TextButton(
                    key: const Key('remove-photo-button'),
                    onPressed: _busy ? null : _removePhoto,
                    child: const Text('Remove'),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              key: const Key('profile-name-field'),
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              maxLength: 50,
              decoration: InputDecoration(
                labelText: 'First name',
                border: const OutlineInputBorder(),
                errorText: _nameError,
              ),
              onChanged: (_) => setState(() => _nameError = null),
              onSubmitted: (_) => _saveName(),
            ),
            FilledButton(
              key: const Key('save-name-button'),
              onPressed: _busy || !nameChanged ? null : _saveName,
              child: const Text('Save name'),
            ),
            const SizedBox(height: 48),
            OutlinedButton.icon(
              key: const Key('sign-out-button'),
              onPressed: _busy ? null : () => ref.read(authRepositoryProvider).signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
              style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
            ),
          ],
        ),
      ),
    );
  }
}
