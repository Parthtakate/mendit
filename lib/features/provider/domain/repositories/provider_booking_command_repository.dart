import '../../../booking/models/booking_model.dart';
import '../value_objects/provider_id.dart';

/// Write-side port for provider interactions with bookings.
///
/// Implementations are responsible for persisting state transitions
/// (e.g. accept, start, complete, cancel) while keeping the
/// [BookingModel] domain contract intact.
abstract class ProviderBookingCommandRepository {
  Future<void> acceptBooking(
    BookingModel booking,
    ProviderId providerId,
  );

  Future<void> startBooking(
    BookingModel booking,
  );

  Future<void> completeBooking(
    BookingModel booking,
  );

  Future<void> cancelBooking(
    BookingModel booking,
    String reason,
  );

  Future<void> rejectBooking(BookingModel booking);
}

