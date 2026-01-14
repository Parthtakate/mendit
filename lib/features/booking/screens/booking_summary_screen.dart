import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking_model.dart';
import '../providers/booking_provider.dart';

/// ─────────────────────────────────────────
/// Formatting helpers (single source of truth)
/// ─────────────────────────────────────────
extension BookingFormatting on BookingModel {
  String get formattedDate =>
      "${date.day}-${date.month}-${date.year}";

  String get formattedTime {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return "$h:$m";
  }
}

/// ─────────────────────────────────────────
/// Booking Summary Screen
/// ─────────────────────────────────────────
class BookingSummaryScreen extends ConsumerStatefulWidget {
  final BookingModel booking;

  const BookingSummaryScreen({
    super.key,
    required this.booking,
  });

  @override
  ConsumerState<BookingSummaryScreen> createState() =>
      _BookingSummaryScreenState();
}

class _BookingSummaryScreenState
    extends ConsumerState<BookingSummaryScreen> {

  @override
  void initState() {
    super.initState();

    ref.listenManual<AsyncValue<BookingModel?>>(
      bookingProvider,
          (previous, next) {
        next.whenOrNull(
          data: (confirmedBooking) {
            if (!mounted || confirmedBooking == null) return;

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BookingSuccessScreen(
                  booking: confirmedBooking,
                ),
              ),
            );
          },
          error: (_, __) {
            if (!mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  "Failed to place booking. Please try again.",
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingState = ref.watch(bookingProvider);
    final booking = widget.booking;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Review Booking"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              booking.serviceName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Customer Details",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text("Name: ${booking.customerName}"),
                    Text("Phone: ${booking.phone}"),
                    Text("Address: ${booking.address}"),

                    const SizedBox(height: 16),
                    const Text(
                      "Booking Time",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text("Date: ${booking.formattedDate}"),
                    Text("Time: ${booking.formattedTime}"),

                    const SizedBox(height: 16),
                    const Text(
                      "Problem Description",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      booking.description.isEmpty
                          ? "No description provided."
                          : booking.description,
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            bookingState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Edit Details"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      ref
                          .read(bookingProvider.notifier)
                          .confirmBooking(
                        serviceId: booking.serviceId,
                        serviceName: booking.serviceName,
                        price: booking.price,
                        customerName: booking.customerName,
                        phone: booking.phone,
                        address: booking.address,
                        description: booking.description,
                        date: booking.date,
                        hour: booking.hour,
                        minute: booking.minute,
                      );
                    },
                    child: const Text("Confirm Booking"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────
/// Booking Success Screen
/// ─────────────────────────────────────────
class BookingSuccessScreen extends StatelessWidget {
  final BookingModel booking;

  const BookingSuccessScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Booking Confirmed"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 80,
              color: Colors.green,
            ),
            const SizedBox(height: 24),
            Text(
              "Your ${booking.serviceName} booking is confirmed!",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Scheduled on ${booking.formattedDate} "
                  "at ${booking.formattedTime}.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            const Text(
              "Our technician will contact you shortly for further details.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.popUntil(
                    context,
                        (route) => route.isFirst,
                  );
                },
                child: const Text("Back to Home"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
