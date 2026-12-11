import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The signed-in user's own profile.
class Profile {
  const Profile({required this.id, this.firstName, this.photoPath});

  final String id;
  final String? firstName;

  /// Path inside the private 'avatars' bucket, e.g. `<user id>/photo.jpg`.
  final String? photoPath;

  bool get hasName => (firstName ?? '').trim().isNotEmpty;

  Profile copyWith({String? firstName, String? photoPath, bool clearPhoto = false}) =>
      Profile(
        id: id,
        firstName: firstName ?? this.firstName,
        photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      );
}

/// Loads and saves the user's first name and photo.
/// Screens use this instead of calling Supabase directly, so tests can fake it.
class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;

  static const _bucket = 'avatars';

  String get _userId => _client.auth.currentUser!.id;

  Future<Profile> loadMine() async {
    final row = await _client
        .from('profiles')
        .select('id, first_name, photo_path')
        .eq('id', _userId)
        .single();
    return Profile(
      id: row['id'] as String,
      firstName: row['first_name'] as String?,
      photoPath: row['photo_path'] as String?,
    );
  }

  Future<void> saveFirstName(String firstName) => _client
      .from('profiles')
      .update({'first_name': firstName.trim()}).eq('id', _userId);

  /// Uploads a new photo (replacing any old one) and returns its path.
  Future<String> uploadPhoto(Uint8List jpegBytes) async {
    // The security rules only allow uploads into a folder named after your own user id.
    final path = '$_userId/photo.jpg';
    await _client.storage.from(_bucket).uploadBinary(
          path,
          jpegBytes,
          fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
        );
    await _client.from('profiles').update({'photo_path': path}).eq('id', _userId);
    return path;
  }

  Future<void> removePhoto(String path) async {
    await _client.storage.from(_bucket).remove([path]);
    await _client.from('profiles').update({'photo_path': null}).eq('id', _userId);
  }

  /// A temporary link (valid 1 hour) for showing a photo from the private bucket.
  Future<String> photoUrl(String path) =>
      _client.storage.from(_bucket).createSignedUrl(path, 3600);
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(Supabase.instance.client),
);

/// Returns an error message, or null if the first name is fine.
/// (The database also refuses names that are empty or longer than 50 characters.)
String? validateFirstName(String input) {
  final name = input.trim();
  if (name.isEmpty) return 'Please enter your first name.';
  if (name.length > 50) return 'Please use 50 characters or fewer.';
  return null;
}
