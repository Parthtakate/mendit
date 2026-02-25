import '../../../booking/models/booking_model.dart';
import '../../domain/repositories/provider_booking_command_repository.dart';
import '../../domain/value_objects/provider_id.dart';

/// Use case: provider accepts a booking.
///
/// Orchestrates the write-side repository without exposing
/// persistence details to the UI layer.
class AcceptBookingCommand {
  const AcceptBookingCommand(this._repository);

  final ProviderBookingCommandRepository _repository;

  Future<void> call(
    BookingModel booking,
    ProviderId providerId,
  ) {
    return _repository.acceptBooking(booking, providerId);
  }
}

