import '../../../booking/models/booking_model.dart';
import '../../domain/repositories/provider_booking_command_repository.dart';

/// Use case: provider cancels a booking with a reason.
class CancelBookingCommand {
  const CancelBookingCommand(this._repository);

  final ProviderBookingCommandRepository _repository;

  Future<void> call(
    BookingModel booking,
    String reason,
  ) {
    return _repository.cancelBooking(booking, reason);
  }
}

