import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/booking_model.dart';
import '../services/booking_service.dart';
import 'booking_provider.dart';
import '../../auth/presentation/providers/auth_provider.dart';

// Streams the current user's bookings in real time
final myBookingsProvider =
StreamProvider.autoDispose<List<BookingModel>>((ref) {
  final authAsync = ref.watch(authStateProvider);

  return authAsync.when(
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
    data: (User? user) {
      if (user == null) {
        return const Stream.empty();
      }

      final bookingService = ref.read(bookingServiceProvider);
      return bookingService.watchMyBookings();
    },
  );
});
