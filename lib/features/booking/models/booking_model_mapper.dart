// booking/models/booking_model_mapper.dart

import 'package:cloud_firestore/cloud_firestore.dart';

import 'booking_model.dart';

class BookingModelMapper {
  static BookingModel fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data();
    if (data == null) {
      throw StateError(
        'BookingMapper: document ${doc.id} has no data',
      );
    }

    // ---- Time parsing (defensive) ----
    final timeData = data['time'];
    if (timeData == null || timeData is! Map<String, dynamic>) {
      throw StateError(
        'BookingMapper: missing or invalid `time` field in booking ${doc.id}',
      );
    }

    final hour = timeData['hour'];
    final minute = timeData['minute'];

    if (hour is! int || minute is! int) {
      throw StateError(
        'BookingMapper: invalid time values in booking ${doc.id} (hour=$hour, minute=$minute)',
      );
    }

    // ---- createdAt (nullable, server timestamp safe) ----
    final createdAtTimestamp = data['createdAt'];
    final createdAt = createdAtTimestamp is Timestamp
        ? createdAtTimestamp.toDate()
        : DateTime.now(); // safe fallback

    // ---- date ----
    final dateField = data['date'];
    if (dateField is! Timestamp) {
      throw StateError(
        'BookingMapper: invalid or missing `date` field in booking ${doc.id}',
      );
    }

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
      date: dateField.toDate(),
      hour: hour,
      minute: minute,
      status: data['status'] as String,
      createdAt: createdAt,
    );
  }
}
