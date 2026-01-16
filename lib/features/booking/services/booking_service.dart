import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/booking_model.dart';

/// Thrown when a user attempts to create a booking
/// that overlaps with an existing non-terminal booking.
class BookingTimeConflictException implements Exception {
  @override
  String toString() =>
      'BookingTimeConflictException: overlapping booking exists';
}

class BookingService {
  BookingService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const String _statusPending = 'pending';
  static const Duration _slotDuration = Duration(hours: 1);

  DateTime _normalizeDateUtc(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  Future<BookingModel> createBooking({
    required String serviceId,
    required String serviceName,
    required double price,
    required String customerName,
    required String phone,
    required String address,
    required String description,
    required DateTime date,
    required int hour,
    required int minute,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final normalizedDate = _normalizeDateUtc(date);

    final requestedStartUtc = DateTime.utc(
      normalizedDate.year,
      normalizedDate.month,
      normalizedDate.day,
      hour,
      minute,
    );
    final requestedEndUtc = requestedStartUtc.add(_slotDuration);

    // ------------------------------------------------------------
    // STEP 1: Conflict check (outside transaction)
    // ------------------------------------------------------------
    final existingSnapshot = await _firestore
        .collection('bookings')
        .where('userId', isEqualTo: user.uid)
        .where(
      'date',
      isEqualTo: Timestamp.fromDate(normalizedDate),
    )
        .where('status', whereIn: const [
      'pending',
      'accepted',
      'in_progress',
    ])
        .get();

    for (final doc in existingSnapshot.docs) {
      final data = doc.data();

      // ✅ Backward-compatible hour/minute read
      final int existingHour = data['hour'] ??
          (data['time'] != null ? data['time']['hour'] as int : 0);

      final int existingMinute = data['minute'] ??
          (data['time'] != null ? data['time']['minute'] as int : 0);

      final existingStartUtc = DateTime.utc(
        normalizedDate.year,
        normalizedDate.month,
        normalizedDate.day,
        existingHour,
        existingMinute,
      );
      final existingEndUtc = existingStartUtc.add(_slotDuration);

      final overlaps =
          requestedStartUtc.isBefore(existingEndUtc) &&
              requestedEndUtc.isAfter(existingStartUtc);

      if (overlaps) {
        throw BookingTimeConflictException();
      }
    }

    // ------------------------------------------------------------
    // STEP 2: Atomic write
    // ------------------------------------------------------------
    final newBookingRef = _firestore.collection('bookings').doc();

    await _firestore.runTransaction((transaction) async {
      transaction.set(newBookingRef, {
        'userId': user.uid,
        'serviceId': serviceId,
        'serviceName': serviceName,
        'price': price,

        'customerName': customerName,
        'phone': phone,
        'address': address,
        'description': description,

        // ✅ UTC-normalized date
        'date': Timestamp.fromDate(normalizedDate),

        // ✅ Flattened time (new standard)
        'hour': hour,
        'minute': minute,

        // ✅ Lifecycle
        'status': _statusPending,

        // ✅ Server authoritative
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    // NOTE: createdAt here is approximate until re-read
    return BookingModel(
      id: newBookingRef.id,
      userId: user.uid,
      serviceId: serviceId,
      serviceName: serviceName,
      price: price,
      customerName: customerName,
      phone: phone,
      address: address,
      description: description,
      date: normalizedDate,
      hour: hour,
      minute: minute,
      status: _statusPending,
      createdAt: DateTime.now().toUtc(),
    );
  }

  Stream<List<BookingModel>> watchMyBookings() {
    final user = _auth.currentUser;
    if (user == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
        final data = doc.data();

        // ✅ Backward-compatible hour/minute read
        final int hour = data['hour'] ??
            (data['time'] != null ? data['time']['hour'] as int : 0);

        final int minute = data['minute'] ??
            (data['time'] != null ? data['time']['minute'] as int : 0);

        return BookingModel(
          id: doc.id,
          userId: data['userId'] as String,
          serviceId: data['serviceId'] as String,
          serviceName: data['serviceName'] as String,
          price: (data['price'] as num).toDouble(),
          customerName: data['customerName'] as String,
          phone: data['phone'] as String,
          address: data['address'] as String,
          description: data['description'] as String,
          date: (data['date'] as Timestamp).toDate(),
          hour: hour,
          minute: minute,
          status: data['status'] as String,
          createdAt: (data['createdAt'] as Timestamp).toDate(),
        );
      }).toList(),
    );
  }
}
