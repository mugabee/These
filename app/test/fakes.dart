// Pretend versions of the server, so app tests run without Supabase.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException, PostgrestException;
import 'package:twese/features/admin/admin_repository.dart';
import 'package:twese/features/auth/auth_repository.dart';
import 'package:twese/features/driver/driver_repository.dart';
import 'package:twese/features/home/server_status.dart';
import 'package:twese/features/profile/profile_repository.dart';
import 'package:twese/l10n/language.dart';

/// Sign-in: the code 123456 always works, nothing else does.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({bool signedIn = false}) : isSignedIn = signedIn;

  final _changes = StreamController<bool>.broadcast();
  final sentTo = <String>[];

  @override
  bool isSignedIn;

  @override
  Stream<bool> get signedInChanges => _changes.stream;

  @override
  Future<void> sendCode(String phone) async => sentTo.add(phone);

  @override
  Future<void> verifyCode(String phone, String code) async {
    if (code != '123456') {
      throw const AuthException('bad code', code: 'otp_expired');
    }
    isSignedIn = true;
    _changes.add(true);
  }

  @override
  Future<void> signOut() async {
    isSignedIn = false;
    _changes.add(false);
  }
}

/// Profile kept in memory. Starts with [firstName] (null = brand-new user).
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.firstName, this.photoPath, this.language = 'en', this.isAdmin = false});

  String? firstName;
  String? photoPath;
  String language;
  bool isAdmin;

  @override
  Future<Profile> loadMine() async => Profile(
        id: 'user-1',
        firstName: firstName,
        photoPath: photoPath,
        language: language,
        isAdmin: isAdmin,
      );

  @override
  Future<void> saveLanguage(String code) async => language = code;

  @override
  Future<void> saveFirstName(String name) async => firstName = name.trim();

  @override
  Future<String> uploadPhoto(Uint8List jpegBytes) async => photoPath = 'user-1/photo.jpg';

  @override
  Future<void> removePhoto(String path) async => photoPath = null;

  // Never answers, so tests don't try to download a real image.
  @override
  Future<String> photoUrl(String path) => Completer<String>().future;
}

/// Driver applications kept in memory. [plateTaken] pretends the plate is
/// already registered.
class FakeDriverRepository implements DriverRepository {
  FakeDriverRepository({this.application});

  DriverApplication? application;
  bool plateTaken = false;
  final uploaded = <DriverDocument>[];
  DriverApplicationForm? lastSubmit;

  @override
  Future<DriverApplication?> loadMine() async => application;

  @override
  Future<String> uploadDocument(DriverDocument doc, Uint8List jpegBytes) async {
    uploaded.add(doc);
    return 'user-1/${doc.fileName}';
  }

  @override
  Future<void> submit(DriverApplicationForm form) async {
    if (plateTaken) {
      throw const PostgrestException(message: 'duplicate', code: '23505');
    }
    lastSubmit = form;
    application = DriverApplication(
      status: DriverStatus.pending,
      licenceNumber: form.licenceNumber,
      idDocumentPath: form.documentPaths[DriverDocument.nationalId],
      licenceDocPath: form.documentPaths[DriverDocument.licence],
      vehicle: Vehicle(
        plate: form.plate,
        makeModel: form.makeModel,
        colour: form.colour,
        passengerSeats: form.passengerSeats,
        registrationDocPath: form.documentPaths[DriverDocument.registration],
      ),
    );
  }

  // Never answers, so tests don't try to download a real image.
  @override
  Future<String> documentUrl(String path) => Completer<String>().future;
}

/// Admin actions kept in memory: a list of waiting applications, and the
/// decisions taken.
class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository([List<PendingApplication>? pending]) : pending = pending ?? [];

  final List<PendingApplication> pending;
  final decisions = <({String userId, bool approve, String? reason})>[];

  @override
  Future<List<PendingApplication>> listPending() async => List.of(pending);

  @override
  Future<void> decide(String userId, {required bool approve, String? reason}) async {
    decisions.add((userId: userId, approve: approve, reason: reason));
    pending.removeWhere((a) => a.userId == userId);
  }
}

/// Overrides that swap the real server for the fakes above.
/// [signedOutLanguage] is the language picked on the sign-in screen: most
/// tests use English so they can look for English text; null = the real default.
List<Override> fakeServer(
  FakeAuthRepository auth,
  FakeProfileRepository profile, {
  bool reachable = true,
  String? signedOutLanguage = 'en',
  FakeDriverRepository? driver,
  FakeAdminRepository? admin,
}) =>
    [
      adminRepositoryProvider.overrideWithValue(admin ?? FakeAdminRepository()),
      driverRepositoryProvider.overrideWithValue(driver ?? FakeDriverRepository()),
      authRepositoryProvider.overrideWithValue(auth),
      profileRepositoryProvider.overrideWithValue(profile),
      serverReachableProvider.overrideWith((ref) async => reachable),
      signedOutLanguageProvider.overrideWith(() => SignedOutLanguage(initial: signedOutLanguage)),
    ];
