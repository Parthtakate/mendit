// booking/services/booking_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/booking_model_mapper.dart';


import '../models/booking_model.dart';

class BookingService {
  BookingService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const String _statusPending = 'pending';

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

    final docRef = _firestore.collection('bookings').doc();

    final bookingData = _buildBookingMap(
      userId: user.uid,
      serviceId: serviceId,
      serviceName: serviceName,
      price: price,
      customerName: customerName,
      phone: phone,
      address: address,
      description: description,
      date: date,
      hour: hour,
      minute: minute,
    );

    await docRef.set(bookingData);

    // Local fallback — Firestore remains source of truth
    final now = DateTime.now();

    return BookingModel(
      id: docRef.id,
      userId: user.uid,
      serviceId: serviceId,
      serviceName: serviceName,
      price: price,
      customerName: customerName,
      phone: phone,
      address: address,
      description: description,
      date: date,
      hour: hour,
      minute: minute,
      status: _statusPending,
      createdAt: now,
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
          (snapshot) => snapshot.docs
          .map(BookingModelMapper.fromFirestore)
          .toList(),
    );
  }


  Map<String, dynamic> _buildBookingMap({
    required String userId,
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
  }) {
    return {
      'userId': userId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'price': price,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'description': description,
      'date': Timestamp.fromDate(date),
      'time': {
        'hour': hour,
        'minute': minute,
      },
      'status': _statusPending,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
