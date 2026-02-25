import '../../../booking/models/booking_model.dart';
import '../../domain/repositories/provider_booking_command_repository.dart';

/// Use case: provider marks a booking as completed.
class CompleteBookingCommand {
  const CompleteBookingCommand(this._repository);

  final ProviderBookingCommandRepository _repository;

  Future<void> call(
    BookingModel booking,
  ) {
    return _repository.completeBooking(booking);
  }
}

