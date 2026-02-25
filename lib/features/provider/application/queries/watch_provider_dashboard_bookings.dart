import 'dart:async';

import '../../../booking/models/booking_model.dart';
import '../../domain/repositories/provider_booking_query_repository.dart';
import '../../domain/value_objects/provider_id.dart';

/// Query use case: stream bookings for the provider dashboard.
class WatchProviderDashboardBookings {
  const WatchProviderDashboardBookings(this._repository);

  final ProviderBookingQueryRepository _repository;

  Stream<List<BookingModel>> call(ProviderId providerId) {
    return _repository.watchDashboardBookings(providerId);
  }
}

