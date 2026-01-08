import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/booking.dart';

class BookingSummaryScreen extends StatelessWidget {
  final Booking booking;

  const BookingSummaryScreen({
    super.key,
    required this.booking,
  });

  Future<void> _confirmBooking(BuildContext context) async {
    // Show loader
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("User not logged in");
      }

      final bookingsRef = FirebaseFirestore.instance
          .collection('user')
          .doc(user.uid)
          .collection('bookings');

      await bookingsRef.add(booking.toMap());

      if (!context.mounted) return;

      Navigator.pop(context); // close loader

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BookingSuccessScreen(
            booking: booking,
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // close loader

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to place booking: $e"),
          ),
        );
      }
    }
  }

  String get formattedDate =>
      "${booking.date.day}-${booking.date.month}-${booking.date.year}";

  @override
  Widget build(BuildContext context) {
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
              booking.service.name,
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
                    Text("Date: $formattedDate"),
                    Text("Time: ${booking.time.format(context)}"),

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

            Row(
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
                    onPressed: () => _confirmBooking(context),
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

class BookingSuccessScreen extends StatelessWidget {
  final Booking booking;

  const BookingSuccessScreen({
    super.key,
    required this.booking,
  });

  String get formattedDate =>
      "${booking.date.day}-${booking.date.month}-${booking.date.year}";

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
              "Your ${booking.service.name} booking is confirmed!",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Scheduled on $formattedDate at ${booking.time.format(context)}.",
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
                  Navigator.popUntil(context, (route) => route.isFirst);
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
