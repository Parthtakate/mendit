import 'dart:async';

import '../../../booking/models/booking_model.dart';
import '../../domain/repositories/provider_booking_query_repository.dart';
import '../../domain/value_objects/service_area.dart';

/// Query use case: stream pending bookings available in a given area.
class WatchPendingBookingsForArea {
  const WatchPendingBookingsForArea(this._repository);

  final ProviderBookingQueryRepository _repository;

  Stream<List<BookingModel>> call(ServiceArea area) {
    return _repository.watchPendingBookingsForArea(area);
  }
}

