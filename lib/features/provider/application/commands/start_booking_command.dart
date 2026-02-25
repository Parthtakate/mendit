import '../../../booking/models/booking_model.dart';
import '../../domain/repositories/provider_booking_command_repository.dart';

/// Use case: provider starts work on a booking.
class StartBookingCommand {
  const StartBookingCommand(this._repository);

  final ProviderBookingCommandRepository _repository;

  Future<void> call(
    BookingModel booking,
  ) {
    return _repository.startBooking(booking);
  }
}

