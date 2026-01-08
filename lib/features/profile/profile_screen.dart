import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../booking/screens/my_bookings_screen.dart';
import 'profile_subpages.dart';
import '../auth/presentation/providers/logout_provider.dart';
import 'presentation/providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final logoutState = ref.watch(logoutProvider);

    if (profile.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(profile.name, profile.email),
            const SizedBox(height: 24),

            _sectionHeader("My account"),
            _sectionCard(children: [
              _tile(Icons.receipt_long_outlined, "My bookings",
                      () => _push(context, const MyBookingsScreen())),
              _divider(),
              _tile(Icons.person_outline, "Personal details",
                      () => _push(context, const PersonalDetailsScreen())),
              _divider(),
              _tile(Icons.location_on_outlined, "Addresses",
                      () => _push(context, const AddressesScreen())),
            ]),

            const SizedBox(height: 26),

            Center(
              child: TextButton.icon(
                onPressed: logoutState.status == LogoutStatus.loading
                    ? null
                    : () => ref.read(logoutProvider.notifier).logout(),
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: const Text(
                  "Logout",
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────── helpers ─────────

  void _push(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Widget _header(String name, String email) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: const Color(0xFFE0F7FA),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'U',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0083B0),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600)),
              Text(email,
                  style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(title,
        style: const TextStyle(
            fontWeight: FontWeight.w600, color: Colors.black54)),
  );

  Widget _sectionCard({required List<Widget> children}) => Container(
    decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(children: children),
  );

  Widget _tile(IconData icon, String title, VoidCallback onTap) => ListTile(
    leading: Icon(icon, color: Colors.black54),
    title: Text(title),
    trailing: const Icon(Icons.arrow_forward_ios,
        size: 14, color: Colors.black26),
    onTap: onTap,
  );

  Widget _divider() => const Divider(height: 0, indent: 56);
}
