import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../booking/screens/booking_screen.dart';
import '../../booking/screens/map_screen.dart';
import '../../booking/models/service.dart';
import '../../booking/data/services_data.dart';
import '../../profile/presentation/screens/profile_screen.dart'; // ✅ CORRECT IMPORT

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<Service> _filteredServices;

  String _currentLocation = 'Select location';
  bool _isFetchingLocation = false;

  @override
  void initState() {
    super.initState();
    _filteredServices = List.from(services);
    _loadSavedLocation();
  }

  Future<void> _loadSavedLocation() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc =
    await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

    final loc = doc.data()?['location'];
    if (loc == null) return;

    setState(() {
      _currentLocation =
      'Lat ${loc['latitude'].toStringAsFixed(4)}, '
          'Lng ${loc['longitude'].toStringAsFixed(4)}';
    });
  }

  Future<void> _saveLocation(double lat, double lng) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
      {
        'location': {
          'latitude': lat,
          'longitude': lng,
          'updatedAt': FieldValue.serverTimestamp(),
        },
      },
      SetOptions(merge: true),
    );
  }

  Future<void> _openMapScreen() async {
    if (_isFetchingLocation) return;

    setState(() => _isFetchingLocation = true);

    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MapScreen()),
    );

    if (result != null) {
      await _saveLocation(result['latitude'], result['longitude']);
      await _loadSavedLocation();
    }

    setState(() => _isFetchingLocation = false);
  }

  Future<String> _loadUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'there';

    final doc =
    await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

    return doc.data()?['name'] ?? 'there';
  }

  void _onSearchChanged(String query) {
    setState(() {
      _filteredServices = query.isEmpty
          ? List.from(services)
          : services
          .where((s) =>
          s.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _loadUserName(),
      builder: (context, snapshot) {
        final name = snapshot.data ?? 'there';

        return Scaffold(
          body: Stack(
            children: [
              const _GradientHeader(),
              SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _TopBar(
                              name: name,
                              location: _currentLocation,
                              isLoading: _isFetchingLocation,
                              onLocationTap: _openMapScreen,
                            ),
                            const SizedBox(height: 16),
                            _SearchCard(
                              controller: _searchController,
                              onChanged: _onSearchChanged,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding:
                        const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                              top: Radius.circular(28)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PopularServicesRow(
                              services: services.take(4).toList(),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'All Services',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            GridView.builder(
                              shrinkWrap: true,
                              physics:
                              const NeverScrollableScrollPhysics(),
                              itemCount: _filteredServices.length,
                              gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemBuilder: (_, i) =>
                                  _ServiceCard(service: _filteredServices[i]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ───────── UI COMPONENTS ─────────

class PopularServicesRow extends StatelessWidget {
  final List<Service> services;
  const PopularServicesRow({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Popular Services',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 135,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            scrollDirection: Axis.horizontal,
            itemCount: services.length,
            separatorBuilder: (_, __) =>
            const SizedBox(width: 16),
            itemBuilder: (_, i) =>
                _PopularServiceCard(service: services[i]),
          ),
        ),
      ],
    );
  }
}

class _GradientHeader extends StatelessWidget {
  const _GradientHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 280,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0EA5E9), Color(0xFF2563EB)],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String name;
  final String location;
  final bool isLoading;
  final VoidCallback onLocationTap;

  const _TopBar({
    required this.name,
    required this.location,
    required this.isLoading,
    required this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hi 👋',
                style: TextStyle(color: Colors.white70)),
            Text(
              name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            GestureDetector(
              onTap: onLocationTap,
              child: Text(
                location,
                style:
                const TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.person, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SearchCard extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchCard({
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          decoration: const InputDecoration(
            hintText: 'Search services...',
            prefixIcon: Icon(Icons.search),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }
}

class _PopularServiceCard extends StatelessWidget {
  final Service service;
  const _PopularServiceCard({required this.service});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingScreen(service: service),
        ),
      ),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF0EA5E9)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(service.icon,
                color: Colors.white, size: 28),
            const Spacer(),
            Text(
              service.name,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
            Text(
              'From ₹${service.startingPrice}',
              style: const TextStyle(
                  color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final Service service;
  const _ServiceCard({required this.service});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingScreen(service: service),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: AssetImage(service.imagePath),
            fit: BoxFit.cover,
            colorFilter: const ColorFilter.mode(
                Colors.black45, BlendMode.darken),
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(service.icon, color: Colors.white),
            const Spacer(),
            Text(
              service.name,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
