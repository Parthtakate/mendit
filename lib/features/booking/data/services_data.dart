import 'package:flutter/material.dart';
import '../models/service.dart';

final List<Service> services = [

  // ───────── Core Repair & Maintenance ─────────

  Service(
    id: '1',
    name: 'Plumbing',
    description: 'Leakage repair, pipe fixing & drainage issues',
    startingPrice: 299,
    icon: Icons.plumbing,
    imagePath: 'assets/services/plumbing.webp',
  ),

  Service(
    id: '2',
    name: 'Electrician',
    description: 'Switches, wiring, lights & power issues',
    startingPrice: 249,
    icon: Icons.electrical_services,
    imagePath: 'assets/services/electrician.jpeg',
  ),

  Service(
    id: '3',
    name: 'Carpentry',
    description: 'Furniture repair, doors & fittings',
    startingPrice: 349,
    icon: Icons.handyman,
    imagePath: 'assets/services/carpenter.webp',
  ),

  Service(
    id: '4',
    name: 'AC Services',
    description: 'AC servicing, gas refill & repairs',
    startingPrice: 599,
    icon: Icons.ac_unit,
    imagePath: 'assets/services/ac_service.jpg',
  ),

  // ───────── Cleaning & Hygiene ─────────

  Service(
    id: '5',
    name: 'Home Cleaning',
    description: 'Complete home & deep cleaning',
    startingPrice: 799,
    icon: Icons.cleaning_services,
    imagePath: 'assets/services/cleaning.jpeg',
  ),

  Service(
    id: '6',
    name: 'Bathroom Cleaning',
    description: 'Tiles, fittings & deep sanitization',
    startingPrice: 399,
    icon: Icons.bathroom,
    imagePath: 'assets/services/Bathroom_Cleaning.jpg',
  ),

  Service(
    id: '7',
    name: 'Sofa & Carpet Cleaning',
    description: 'Stain removal & fabric care',
    startingPrice: 499,
    icon: Icons.chair,
    imagePath: 'assets/services/Sofa_cleaning.jpg',
  ),

  Service(
    id: '8',
    name: 'Pest Control',
    description: 'Cockroach, mosquito & termite control',
    startingPrice: 699,
    icon: Icons.bug_report,
    imagePath: 'assets/services/pest_cleaning.webp',
  ),

  // ───────── Installation Services ─────────

  Service(
    id: '9',
    name: 'Appliance Installation',
    description: 'Washing machine, fridge & microwave',
    startingPrice: 349,
    icon: Icons.kitchen,
    imagePath: 'assets/services/appliance_install.jpg',
  ),

  Service(
    id: '10',
    name: 'RO / Water Purifier',
    description: 'RO installation & filter change',
    startingPrice: 449,
    icon: Icons.opacity,
    imagePath: 'assets/services/ro_install.webp',
  ),

  Service(
    id: '11',
    name: 'TV & Home Theatre',
    description: 'Wall mounting & setup',
    startingPrice: 499,
    icon: Icons.tv,
    imagePath: 'assets/services/tv_install.webp',
  ),

  Service(
    id: '12',
    name: 'CCTV Installation',
    description: 'Home security camera setup',
    startingPrice: 899,
    icon: Icons.videocam,
    imagePath: 'assets/services/cctv.jpg',
  ),

  // ───────── Painting & Finishing ─────────

  Service(
    id: '13',
    name: 'Interior Painting',
    description: 'Room painting & touch-ups',
    startingPrice: 1499,
    icon: Icons.format_paint,
    imagePath: 'assets/services/painting.jpg',
  ),

  Service(
    id: '14',
    name: 'Waterproofing',
    description: 'Leakage & seepage protection',
    startingPrice: 1299,
    icon: Icons.water_damage,
    imagePath: 'assets/services/waterproofing.jpg',
  ),

  // ───────── Support & Special ─────────

  Service(
    id: '15',
    name: 'Helper / Labour',
    description: 'Loading, shifting & assistance',
    startingPrice: 199,
    icon: Icons.people,
    imagePath: 'assets/services/helper.webp',
  ),

  Service(
    id: '16',
    name: 'Emergency Service',
    description: 'Urgent plumber or electrician',
    startingPrice: 499,
    icon: Icons.warning_amber_rounded,
    imagePath: 'assets/services/emergency.webp',
  ),
];
