import 'package:flutter/material.dart';
import 'main.dart'; // for Service model

class BookingSummaryScreen extends StatelessWidget {
  final Service service;
  final String name;
  final String phone;
  final String address;
  final String description;
  final DateTime date;
  final TimeOfDay time;

  const BookingSummaryScreen({
    super.key,
    required this.service,
    required this.name,
    required this.phone,
    required this.address,
    required this.description,
    required this.date,
    required this.time,
  });

  Future<void> _confirmBooking(BuildContext context) async {
    // fake loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    await Future.delayed(const Duration(seconds: 2));

    if (context.mounted) {
      Navigator.pop(context); // close dialog
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BookingSuccessScreen(
            service: service,
            date: date,
            time: time,
          ),
        ),
      );
    }
  }

  String get formattedDate =>
      "${date.day}-${date.month}-${date.year}";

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
              service.name,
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
                    Text("Name: $name"),
                    Text("Phone: $phone"),
                    Text("Address: $address"),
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
                    Text("Time: ${time.format(context)}"),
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
                      description.isEmpty
                          ? "No description provided."
                          : description,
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
                    onPressed: () {
                      Navigator.pop(context); // go back to edit form
                    },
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
  final Service service;
  final DateTime date;
  final TimeOfDay time;

  const BookingSuccessScreen({
    super.key,
    required this.service,
    required this.date,
    required this.time,
  });

  String get formattedDate =>
      "${date.day}-${date.month}-${date.year}";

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
              "Your ${service.name} booking is confirmed!",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Scheduled on $formattedDate at ${time.format(context)}.",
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
                  // Pop everything and go back to home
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
