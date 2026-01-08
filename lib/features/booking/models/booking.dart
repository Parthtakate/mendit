import 'package:flutter/material.dart';
import 'service.dart';

class Booking {
  final Service service;
  final String customerName;
  final String phone;
  final String address;
  final String description;
  final DateTime date;
  final TimeOfDay time;

  const Booking({
    required this.service,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.description,
    required this.date,
    required this.time,
  });

  Map<String, dynamic> toMap() {
    return {
      'serviceId': service.id,
      'serviceName': service.name,
      'price': service.startingPrice,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'description': description,
      'date': date.toIso8601String(),
      'time': '${time.hour}:${time.minute}',
      'status': 'pending',
      'createdAt': DateTime.now(),
    };
  }
}
