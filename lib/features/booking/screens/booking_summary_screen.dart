import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking_draft.dart';
import '../models/booking_model.dart';
import '../providers/booking_provider.dart';

/// ─────────────────────────────────────────
/// Booking Summary Screen
/// ─────────────────────────────────────────
class BookingSummaryScreen extends ConsumerStatefulWidget {
  final BookingDraft draft;

  const BookingSummaryScreen({
    super.key,
    required this.draft,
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
          (_, next) {
        next.whenOrNull(
          data: (booking) {
            if (booking == null) return;

            // reset provider before navigation
            ref.read(bookingProvider.notifier).reset();

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BookingSuccessScreen(
                  booking: booking,
                ),
              ),
            );
          },
          error: (e, _) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e.toString())),
            );
          },
        );
      },
    );
  }
  git status

  @override
  Widget build(BuildContext context) {
    final bookingState = ref.watch(bookingProvider);
    final draft = widget.draft;

    final formattedDate =
        "${draft.dateUtc.day}-${draft.dateUtc.month}-${draft.dateUtc.year}";
    final formattedTime =
        "${draft.hour.toString().padLeft(2, '0')}:${draft.minute.toString().padLeft(2, '0')}";

    final isLoading = bookingState.isLoading;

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
              draft.serviceName,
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
                    Text("Name: ${draft.customerName}"),
                    Text("Phone: ${draft.phone}"),
                    Text("Address: ${draft.address}"),

                    const SizedBox(height: 16),
                    const Text(
                      "Booking Time",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text("Date: $formattedDate"),
                    Text("Time: $formattedTime"),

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
                      draft.description.isEmpty
                          ? "No description provided."
                          : draft.description,
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                    isLoading ? null : () => Navigator.pop(context),
                    child: const Text("Edit Details"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                      ref
                          .read(bookingProvider.notifier)
                          .confirmBooking(draft);
                    },
                    child: isLoading
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Text("Confirm Booking"),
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
    final formattedDate =
        "${booking.date.day}-${booking.date.month}-${booking.date.year}";
    final formattedTime =
        "${booking.hour.toString().padLeft(2, '0')}:${booking.minute.toString().padLeft(2, '0')}";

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
              "Scheduled on $formattedDate at $formattedTime.",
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
