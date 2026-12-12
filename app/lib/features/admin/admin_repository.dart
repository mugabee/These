import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../driver/driver_repository.dart';

/// A driver application waiting for an admin's decision.
class PendingApplication {
  const PendingApplication({
    required this.userId,
    required this.firstName,
    required this.licenceNumber,
    required this.submittedAt,
    this.photoPath,
    this.idDocumentPath,
    this.licenceDocPath,
    this.vehicle,
  });

  final String userId;
  final String firstName;
  final String? photoPath;
  final String licenceNumber;
  final DateTime submittedAt;
  final String? idDocumentPath;
  final String? licenceDocPath;
  final Vehicle? vehicle;
}

/// Admin-only actions. The database refuses all of this for non-admins
/// (row-level security and the checks inside approve_driver()).
class AdminRepository {
  AdminRepository(this._client);

  final SupabaseClient _client;

  /// Applications waiting for review, oldest first, with the applicant's
  /// first name and their car.
  Future<List<PendingApplication>> listPending() async {
    final rows = await _client
        .from('drivers')
        // drivers links to profiles twice (applicant and reviewer), so name the link.
        .select('user_id, licence_number, id_document_path, licence_doc_path, submitted_at, '
            'profile:profiles!drivers_user_id_fkey(first_name, photo_path), '
            'vehicles(plate, make_model, colour, passenger_seats, registration_doc_path, is_active, created_at)')
        .eq('status', 'pending')
        .order('submitted_at', ascending: true);

    return [
      for (final row in rows)
        PendingApplication(
          userId: row['user_id'] as String,
          firstName: (row['profile'] as Map?)?['first_name'] as String? ?? '?',
          photoPath: (row['profile'] as Map?)?['photo_path'] as String?,
          licenceNumber: row['licence_number'] as String,
          submittedAt: DateTime.parse(row['submitted_at'] as String),
          idDocumentPath: row['id_document_path'] as String?,
          licenceDocPath: row['licence_doc_path'] as String?,
          vehicle: _activeVehicle(row['vehicles'] as List),
        ),
    ];
  }

  /// The newest active car, as the driver's application form uses.
  static Vehicle? _activeVehicle(List cars) {
    final active = cars.cast<Map<String, dynamic>>().where((c) => c['is_active'] == true).toList()
      ..sort((a, b) => (b['created_at'] as String).compareTo(a['created_at'] as String));
    if (active.isEmpty) return null;
    final car = active.first;
    return Vehicle(
      plate: car['plate'] as String,
      makeModel: car['make_model'] as String,
      colour: car['colour'] as String,
      passengerSeats: car['passenger_seats'] as int,
      registrationDocPath: car['registration_doc_path'] as String?,
    );
  }

  /// Approves, or rejects with a reason the driver will see.
  Future<void> decide(String userId, {required bool approve, String? reason}) => _client.rpc(
        'approve_driver',
        params: {'driver': userId, 'approve': approve, 'reason': reason},
      );
}

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(Supabase.instance.client),
);

/// The waiting applications. Reloads each time an admin screen opens.
final pendingApplicationsProvider = FutureProvider.autoDispose<List<PendingApplication>>(
  (ref) => ref.watch(adminRepositoryProvider).listPending(),
);
