import 'package:cloud_firestore/cloud_firestore.dart';

import '../../booking/models/booking_model.dart';
import '../domain/repositories/provider_booking_query_repository.dart';
import '../domain/value_objects/provider_id.dart';
import '../domain/value_objects/service_area.dart';

class FirestoreProviderBookingQueryRepository
    implements ProviderBookingQueryRepository {
  FirestoreProviderBookingQueryRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String _statusPending = 'pending';

  @override
  Stream<List<BookingModel>> watchDashboardBookings(ProviderId providerId) {
    return _firestore
        .collection('bookings')
        .where('providerId', isEqualTo: providerId.value)
        .where('status', whereIn: ['accepted', 'in_progress'])
        .orderBy('date')
        .snapshots()
        .map(_mapSnapshotToBookings);
  }

  @override
  Stream<List<BookingModel>> watchPendingBookingsForArea(ServiceArea area) {
    return const Stream.empty();
  }

  @override
  Stream<List<BookingModel>> watchPendingBookingsByService(String serviceType) {
    return _firestore
        .collection('bookings')
        .where('serviceName', isEqualTo: serviceType)
        .where('status', isEqualTo: _statusPending)
        .orderBy('date')
        .orderBy('hour')
        .snapshots()
        .map(_mapSnapshotToBookings);
  }

  List<BookingModel> _mapSnapshotToBookings(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs.map(_docToBookingModel).toList();
  }

  BookingModel _docToBookingModel(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Booking document ${doc.id} has no data');
    }

    final int hour = data['hour'] ??
        (data['time'] != null ? (data['time'] as Map)['hour'] as int : 0);
    final int minute = data['minute'] ??
        (data['time'] != null ? (data['time'] as Map)['minute'] as int : 0);

    final createdAtTimestamp = data['createdAt'];
    final createdAt = createdAtTimestamp is Timestamp
        ? createdAtTimestamp.toDate()
        : DateTime.now();

    final dateField = data['date'];
    final date = dateField is Timestamp ? dateField.toDate() : DateTime.now();

    return BookingModel(
      id: doc.id,
      userId: data['userId'] as String,
      serviceId: data['serviceId'] as String,
      serviceName: data['serviceName'] as String,
      price: (data['price'] as num).toDouble(),
      customerName: data['customerName'] as String,
      phone: data['phone'] as String,
      address: data['address'] as String,
      description: data['description'] as String? ?? '',
      date: date,
      hour: hour,
      minute: minute,
      status: data['status'] as String,
      createdAt: createdAt,
      providerId: data['providerId'] as String?,
      acceptedAt: data['acceptedAt'] is Timestamp
          ? (data['acceptedAt'] as Timestamp).toDate()
          : null,
      startedAt: data['startedAt'] is Timestamp
          ? (data['startedAt'] as Timestamp).toDate()
          : null,
      completedAt: data['completedAt'] is Timestamp
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      cancelledAt: data['cancelledAt'] is Timestamp
          ? (data['cancelledAt'] as Timestamp).toDate()
          : null,
      penaltyApplied: data['penaltyApplied'] as bool? ?? false,
    );
  }
}
