import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'provider_profile_screen.dart';

class ProviderDashboard extends StatefulWidget {
  const ProviderDashboard({super.key});

  @override
  State<ProviderDashboard> createState() => _ProviderDashboardState();
}

class _ProviderDashboardState extends State<ProviderDashboard> {
  bool isAvailable = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAvailability();
  }

  Future<void> _loadAvailability() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final doc = await FirebaseFirestore.instance
        .collection('providers')
        .doc(uid)
        .get();

    if (doc.exists) {
      setState(() {
        isAvailable = doc.data()?['isAvailable'] ?? false;
        isLoading = false;
      });
    } else {
      // First-time provider document
      await FirebaseFirestore.instance
          .collection('providers')
          .doc(uid)
          .set({
        'isAvailable': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      setState(() {
        isAvailable = false;
        isLoading = false;
      });
    }
  }

  Future<void> _updateAvailability(bool value) async {
    setState(() => isAvailable = value);

    final uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection('providers')
        .doc(uid)
        .update({
      'isAvailable': value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          const _GradientHeader(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TopBar(
                    isAvailable: isAvailable,
                    onToggle: _updateAvailability,
                    onProfileTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProviderProfileScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  const _EarningsCard(),
                  const SizedBox(height: 20),

                  const _StatsRow(),
                  const SizedBox(height: 24),

                  const Text(
                    'New job requests',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),

                  const _JobRequestCard(
                    customerName: 'Rahul Sharma',
                    service: 'Electrician',
                    location: 'Sector 21, Noida',
                    price: 499,
                  ),
                  const _JobRequestCard(
                    customerName: 'Anita Verma',
                    service: 'Plumber',
                    location: 'Indirapuram',
                    price: 699,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ───────────────────────── HEADER ───────────────────────── */

class _GradientHeader extends StatelessWidget {
  const _GradientHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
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

/* ───────────────────────── TOP BAR ───────────────────────── */

class _TopBar extends StatelessWidget {
  final bool isAvailable;
  final ValueChanged<bool> onToggle;
  final VoidCallback onProfileTap;

  const _TopBar({
    required this.isAvailable,
    required this.onToggle,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Welcome 👋', style: TextStyle(color: Colors.white70)),
            SizedBox(height: 4),
            Text(
              'Service Provider',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const Spacer(),
        Column(
          children: [
            Row(
              children: [
                Switch(
                  value: isAvailable,
                  onChanged: onToggle,
                  activeColor: Colors.greenAccent,
                ),
                GestureDetector(
                  onTap: onProfileTap,
                  child: const CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      color: Color(0xFF0EA5E9),
                    ),
                  ),
                ),
              ],
            ),
            Text(
              isAvailable ? 'Online' : 'Offline',
              style: TextStyle(
                fontSize: 12,
                color: isAvailable ? Colors.greenAccent : Colors.white70,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/* ───────────────────────── EARNINGS ───────────────────────── */

class _EarningsCard extends StatelessWidget {
  const _EarningsCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0EA5E9).withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.currency_rupee,
                color: Color(0xFF0EA5E9),
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Today’s earnings',
                    style: TextStyle(color: Colors.black54)),
                SizedBox(height: 6),
                Text(
                  '₹1,250',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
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

/* ───────────────────────── STATS ───────────────────────── */

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        _StatCard(title: 'Jobs', value: '3'),
        SizedBox(width: 12),
        _StatCard(title: 'Completed', value: '28'),
        SizedBox(width: 12),
        _StatCard(title: 'Rating', value: '4.8 ⭐'),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 0,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(title,
                  style: const TextStyle(
                      fontSize: 12, color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}

/* ───────────────────────── JOB REQUEST CARD ───────────────────────── */

class _JobRequestCard extends StatelessWidget {
  final String customerName;
  final String service;
  final String location;
  final int price;

  const _JobRequestCard({
    required this.customerName,
    required this.service,
    required this.location,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(customerName,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('$service • $location',
                style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('₹$price',
                    style:
                    const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                TextButton(onPressed: () {}, child: const Text('Reject')),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Accept'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
