import 'package:cloud_firestore/cloud_firestore.dart';

import '../../booking/models/booking_model.dart';
import '../domain/repositories/provider_booking_command_repository.dart';
import '../domain/value_objects/provider_id.dart';

class FirestoreProviderBookingCommandRepository
    implements ProviderBookingCommandRepository {
  FirestoreProviderBookingCommandRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String _statusAccepted = 'accepted';
  static const String _statusCancelled = 'cancelled';

  @override
  Future<void> acceptBooking(BookingModel booking, ProviderId providerId) async {
    final ref = _firestore.collection('bookings').doc(booking.id);
    await ref.update({
      'status': _statusAccepted,
      'providerId': providerId.value,
      'acceptedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> rejectBooking(BookingModel booking) async {
    final ref = _firestore.collection('bookings').doc(booking.id);
    await ref.update({
      'status': _statusCancelled,
      'cancelledAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> startBooking(BookingModel booking) async {
    final ref = _firestore.collection('bookings').doc(booking.id);
    await ref.update({
      'status': 'in_progress',
      'startedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> completeBooking(BookingModel booking) async {
    final ref = _firestore.collection('bookings').doc(booking.id);
    await ref.update({
      'status': 'completed',
      'completedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> cancelBooking(BookingModel booking, String reason) async {
    final ref = _firestore.collection('bookings').doc(booking.id);
    await ref.update({
      'status': _statusCancelled,
      'cancelledAt': FieldValue.serverTimestamp(),
      'cancellationReason': reason,
    });
  }
}
