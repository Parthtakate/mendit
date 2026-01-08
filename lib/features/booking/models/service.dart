import 'package:flutter/material.dart';

@immutable
class Service {
  final String id;
  final String name;
  final String description;
  final double startingPrice;
  final IconData icon;
  final String imagePath;

  const Service({
    required this.id,
    required this.name,
    required this.description,
    required this.startingPrice,
    required this.icon,
    required this.imagePath,
  });
}
