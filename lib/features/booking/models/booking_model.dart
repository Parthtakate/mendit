// booking/models/booking_model.dart

class BookingModel {
  final String id; // Firestore document ID
  final String userId; // customer UID

  final String serviceId;
  final String serviceName;
  final double price;

  final String customerName;
  final String phone;
  final String address;
  final String description;

  final DateTime date;
  final int hour;
  final int minute;

  final String status; // pending, accepted, rejected, completed
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.serviceId,
    required this.serviceName,
    required this.price,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.description,
    required this.date,
    required this.hour,
    required this.minute,
    required this.status,
    required this.createdAt,
  });
}
