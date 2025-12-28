import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';
import 'signup_screen.dart';
import 'booking_screen.dart';
import 'profile_screen.dart';
import 'map_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MenditApp());
}

// ───────────────────────────────────────────
// APP ROOT
// ───────────────────────────────────────────

class MenditApp extends StatelessWidget {
  const MenditApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mendit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0EA5E9),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const AuthWrapper(),
      routes: {
        '/signup': (_) => const SignupScreen(),
        '/profile': (_) => const ProfileScreen(),
      },
    );
  }
}

// ───────────────────────────────────────────
// AUTH WRAPPER
// ───────────────────────────────────────────

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) return const HomeScreen();
        return const LoginScreen();
      },
    );
  }
}

// ───────────────────────────────────────────
// MODEL
// ───────────────────────────────────────────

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

const List<Service> services = [
  Service(
    id: '1',
    name: 'Plumbing',
    description: 'Fix leaks, taps and pipes',
    startingPrice: 299,
    icon: Icons.plumbing,
    imagePath: 'assets/plumbing.webp',
  ),
  Service(
    id: '2',
    name: 'Electrician',
    description: 'Wiring, switches and lighting',
    startingPrice: 249,
    icon: Icons.electrical_services,
    imagePath: 'assets/electrician.jpeg',
  ),
  Service(
    id: '3',
    name: 'Home Cleaning',
    description: 'Full home and deep cleaning',
    startingPrice: 799,
    icon: Icons.cleaning_services,
    imagePath: 'assets/cleaning.jpeg',
  ),
  Service(
    id: '4',
    name: 'AC Service',
    description: 'AC servicing and gas refill',
    startingPrice: 599,
    icon: Icons.ac_unit,
    imagePath: 'assets/ac_service.jpg',
  ),
];

// ───────────────────────────────────────────
// HOME SCREEN
// ───────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<Service> _filteredServices;

  String _currentLocation = 'Select location';
  bool _isFetchingLocation = false; // ✅ KEPT (UI only)

  @override
  void initState() {
    super.initState();
    _filteredServices = services;
    _loadSavedLocation();
  }

  // ───────── LOAD SAVED LOCATION ─────────

  Future<void> _loadSavedLocation() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    final data = doc.data();
    if (data == null || data['location'] == null) return;

    final loc = data['location'];

    if (!mounted) return;

    setState(() {
      _currentLocation =
      'Lat ${loc['latitude'].toStringAsFixed(4)}, '
          'Lng ${loc['longitude'].toStringAsFixed(4)}';
    });
  }

  // ───────── SAVE LOCATION ─────────

  Future<void> _saveLocation(double lat, double lng) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set(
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

  // ───────── OPEN MAP (SAFE) ─────────

  Future<void> _openMapScreen() async {
    if (_isFetchingLocation) return;

    setState(() => _isFetchingLocation = true);

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MapScreen(),
      ),
    );

    if (!mounted) return;

    if (result != null &&
        result['latitude'] != null &&
        result['longitude'] != null) {
      final double lat = result['latitude'];
      final double lng = result['longitude'];

      setState(() {
        _currentLocation =
        'Lat ${lat.toStringAsFixed(4)}, Lng ${lng.toStringAsFixed(4)}';
      });

      // 🔥 Firestore write OUTSIDE UI state
      await _saveLocation(lat, lng);
    }

    if (!mounted) return;

    setState(() => _isFetchingLocation = false);
  }

  // ───────── USER NAME ─────────

  Future<String> _loadUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'there';

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    return doc.data()?['name'] ?? 'there';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ───────── SEARCH ─────────

  void _onSearchChanged(String query) {
    setState(() {
      if (query.trim().isEmpty) {
        _filteredServices = services;
      } else {
        final q = query.toLowerCase();
        _filteredServices = services.where((s) {
          return s.name.toLowerCase().contains(q) ||
              s.description.toLowerCase().contains(q);
        }).toList();
      }
    });
  }

  // ───────── UI ─────────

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
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TopBar(
                        name: name,
                        location: _currentLocation,
                        isLoading: _isFetchingLocation,
                        onLocationTap: _openMapScreen, // ✅ SAFE
                      ),
                      const SizedBox(height: 16),
                      _SearchCard(
                        name: name,
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Popular services',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _filteredServices.length,
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.78,
                        ),
                        itemBuilder: (_, i) =>
                            _ServiceCard(service: _filteredServices[i]),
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

// ───────────────────────────────────────────
// UI COMPONENTS (UNCHANGED)
// ───────────────────────────────────────────

class _GradientHeader extends StatelessWidget {
  const _GradientHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0EA5E9), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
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
            const Text('Hi 👋', style: TextStyle(color: Colors.white70)),
            Text(
              name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: onLocationTap,
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on,
                        size: 14, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      location,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 11),
                    ),
                    const SizedBox(width: 4),
                    isLoading
                        ? const SizedBox(
                      height: 12,
                      width: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(Icons.map,
                        size: 14, color: Colors.white),
                  ],
                ),
              ),
            ),
          ],
        ),
        const Spacer(),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/profile'),
          child: const CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(Icons.person, color: Color(0xFF0EA5E9)),
          ),
        ),
      ],
    );
  }
}

class _SearchCard extends StatelessWidget {
  final String name;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchCard({
    required this.name,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back, $name',
              style:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: 'Search plumber, electrician, cleaning...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
              ),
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
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookingScreen(service: service),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          image: DecorationImage(
            image: AssetImage(service.imagePath),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.35),
              BlendMode.darken,
            ),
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
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'From ₹${service.startingPrice.toInt()}',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
