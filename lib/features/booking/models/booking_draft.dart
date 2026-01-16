class BookingDraft {
  final String serviceId;
  final String serviceName;
  final double price;

  final String customerName;
  final String phone;
  final String address;
  final String description;

  /// UTC-normalized date (midnight)
  final DateTime dateUtc;
  final int hour;
  final int minute;

  const BookingDraft({
    required this.serviceId,
    required this.serviceName,
    required this.price,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.description,
    required this.dateUtc,
    required this.hour,
    required this.minute,
  });
}
