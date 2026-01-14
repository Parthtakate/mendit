import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import '../models/booking_model.dart';

class BookingDetailsScreen extends StatelessWidget {
  final String bookingId;
  final BookingModel booking;

  const BookingDetailsScreen({
    super.key,
    required this.bookingId,
    required this.booking,
  });

  Future<void> _cancelBooking(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Cancel booking?"),
        content: const Text(
          "Are you sure you want to cancel this booking? This action cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Yes, cancel"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await FirebaseFirestore.instance
        .collection('bookings')
        .doc(bookingId)
        .update({
      'status': 'cancelled',
      'cancelledAt': FieldValue.serverTimestamp(),
    });

    if (context.mounted) {
      Navigator.pop(context); // back to MyBookings
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate =
    DateFormat('dd MMM yyyy').format(booking.date);

    final formattedTime =
        '${booking.hour.toString().padLeft(2, '0')}:${booking.minute.toString().padLeft(2, '0')}';

    final formattedPrice =
    booking.price.toStringAsFixed(0);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text("Booking details"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          children: [
            _card(
              booking.serviceName,
              [
                _row("Status", booking.status),
                _row("Date", formattedDate),
                _row("Time", formattedTime),
                _row("Price", "₹$formattedPrice"),
              ],
            ),
            const SizedBox(height: 16),
            _card(
              "Customer details",
              [
                _row("Name", booking.customerName),
                _row("Phone", booking.phone),
                _row("Address", booking.address),
              ],
            ),
            const SizedBox(height: 16),
            _card(
              "Problem description",
              [
                Text(
                  booking.description.isNotEmpty
                      ? booking.description
                      : "No description provided",
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 🔴 Cancel button (only if pending)
            if (booking.status == 'pending')
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _cancelBooking(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Cancel booking",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ───────── helpers ─────────

  Widget _card(String title, List<Widget> children) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    ),
  );

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.black54),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}
