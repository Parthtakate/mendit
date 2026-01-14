// booking/providers/booking_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking_model.dart';
import '../services/booking_service.dart';

/// BookingService provider (injectable, mockable)
final bookingServiceProvider = Provider<BookingService>((ref) {
  return BookingService();
});

/// Provider exposed to UI
final bookingProvider =
NotifierProvider<BookingNotifier, AsyncValue<BookingModel?>>(
  BookingNotifier.new,
);

class BookingNotifier extends Notifier<AsyncValue<BookingModel?>> {

  @override
  AsyncValue<BookingModel?> build() {
    return const AsyncData(null);
  }

  /// Called by UI to confirm a booking
  Future<void> confirmBooking({
    required String serviceId,
    required String serviceName,
    required double price,
    required String customerName,
    required String phone,
    required String address,
    required String description,
    required DateTime date,
    required int hour,
    required int minute,
  }) async {
    if (state.isLoading) return;
    state = const AsyncLoading();

    try {
      final bookingService = ref.read(bookingServiceProvider);
      final booking = await bookingService.createBooking(
      serviceId: serviceId,
        serviceName: serviceName,
        price: price,
        customerName: customerName,
        phone: phone,
        address: address,
        description: description,
        date: date,
        hour: hour,
        minute: minute,
      );

      state = AsyncData(booking);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
  void reset() {
    if (state.isLoading) return;
    state = const AsyncData(null);
  }
}
