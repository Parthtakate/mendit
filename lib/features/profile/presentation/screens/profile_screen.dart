import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../booking/screens/my_bookings_screen.dart';
import 'profile_subpages.dart';
import '../../../auth/presentation/providers/logout_provider.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final logoutState = ref.watch(logoutProvider);

    ref.listen(logoutProvider, (previous, next) {
      if (next.status == LogoutStatus.success) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
      if (next.status == LogoutStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage ?? 'Logout failed')),
        );
      }
    });

    if (profile.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _profileHeader(context, profile.name, profile.email),

            const SizedBox(height: 28),

            _section(
              title: 'Account',
              children: [
                _menuTile(
                  icon: Icons.receipt_long_outlined,
                  title: 'My bookings',
                  subtitle: 'View and manage service history',
                  onTap: () => _push(context, const MyBookingsScreen()),
                ),
                _menuTile(
                  icon: Icons.person_outline,
                  title: 'Personal details',
                  subtitle: 'Name, contact info',
                  onTap: () => _push(context, const PersonalDetailsScreen()),
                ),
                _menuTile(
                  icon: Icons.location_on_outlined,
                  title: 'Saved addresses',
                  subtitle: 'Manage service locations',
                  onTap: () => _push(context, const AddressesScreen()),
                ),
              ],
            ),

            const SizedBox(height: 24),

            _section(
              title: 'Support',
              children: [
                _menuTile(
                  icon: Icons.help_outline,
                  title: 'Help & support',
                  subtitle: 'FAQs and customer care',
                  onTap: () {},
                ),
                _menuTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Terms & privacy',
                  subtitle: 'Policies and legal info',
                  onTap: () {},
                ),
              ],
            ),

            const SizedBox(height: 40),

            Center(
              child: TextButton.icon(
                onPressed: logoutState.status == LogoutStatus.loading
                    ? null
                    : () => ref.read(logoutProvider.notifier).logout(),
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: const Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────── Helpers ─────────────────

  void _push(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _profileHeader(BuildContext context, String name, String email) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'U',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () =>
                      _push(context, const PersonalDetailsScreen()),
                  child: const Text('Edit profile'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      leading: Icon(icon, color: Colors.black87),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(
        Icons.chevron_right,
        color: Colors.black26,
      ),
      onTap: onTap,
    );
  }
}
