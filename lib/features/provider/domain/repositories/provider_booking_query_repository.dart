import '../../../booking/models/booking_model.dart';
import '../value_objects/provider_id.dart';
import '../value_objects/service_area.dart';

/// Read-side port for provider-facing booking queries.
///
/// Implementations are responsible for projecting Firestore data
/// into [BookingModel] instances suitable for provider dashboards
/// and job discovery flows.
abstract class ProviderBookingQueryRepository {
  /// Streams bookings relevant to the provider's dashboard
  /// (e.g. today's jobs, upcoming jobs, active jobs).
  Stream<List<BookingModel>> watchDashboardBookings(
    ProviderId providerId,
  );

  /// Streams bookings that are still pending and available
  /// to be picked up by providers in the given [area].
  Stream<List<BookingModel>> watchPendingBookingsForArea(
    ServiceArea area,
  );

  /// Streams pending bookings filtered by service type.
  Stream<List<BookingModel>> watchPendingBookingsByService(
    String serviceType,
  );
}

