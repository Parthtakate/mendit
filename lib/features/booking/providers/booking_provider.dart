// booking/providers/booking_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking_model.dart';
import '../models/booking_draft.dart';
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
  Future<void> confirmBooking(BookingDraft draft) async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    try {
      final bookingService = ref.read(bookingServiceProvider);

      final booking = await bookingService.createBooking(
        serviceId: draft.serviceId,
        serviceName: draft.serviceName,
        price: draft.price,
        customerName: draft.customerName,
        phone: draft.phone,
        address: draft.address,
        description: draft.description,
        date: draft.dateUtc,
        hour: draft.hour,
        minute: draft.minute,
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
