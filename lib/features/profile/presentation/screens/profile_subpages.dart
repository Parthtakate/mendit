import 'package:flutter/material.dart';

const _bgColor = Color(0xFFF5F7FB);
const _cardRadius = 16.0;

//
// ───────────────────────────────
// PERSONAL DETAILS
// ───────────────────────────────
//
class PersonalDetailsScreen extends StatelessWidget {
  const PersonalDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: _appBar("Personal details"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle("Basic information"),
              const SizedBox(height: 6),
              const Text(
                "This information is used for bookings and communication.",
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
              const SizedBox(height: 20),

              _filledField("Full name"),
              const SizedBox(height: 12),
              _filledField("Phone number",
                  keyboard: TextInputType.phone),
              const SizedBox(height: 12),
              _filledField("Alternate phone (optional)",
                  keyboard: TextInputType.phone),

              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0083B0),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Save changes",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//
// ───────────────────────────────
// ADDRESSES
// ───────────────────────────────
//
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: _appBar("My addresses"),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text("Add address"),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        itemCount: 2,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _card(
              child: ListTile(
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                leading: const Icon(Icons.home_outlined),
                title: Text(
                  index == 0 ? "Home" : "Work",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  "Street, Area, City, PIN code",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (index == 0) _chip("Default"),
                    PopupMenuButton<String>(
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: "default", child: Text("Set default")),
                        PopupMenuItem(value: "edit", child: Text("Edit")),
                        PopupMenuItem(value: "delete", child: Text("Delete")),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

//
// ───────────────────────────────
// HELP & SUPPORT
// ───────────────────────────────
//
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: _appBar("Help & support"),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          const Text(
            "We’re here to help you",
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
          const SizedBox(height: 16),
          _helpTile(Icons.chat_bubble_outline, "Chat with support",
              "Quick help from our team"),
          const SizedBox(height: 12),
          _helpTile(Icons.call_outlined, "Call us",
              "Mon–Sun, 9:00 AM – 8:00 PM"),
          const SizedBox(height: 12),
          _helpTile(Icons.article_outlined, "FAQs",
              "Browse common questions"),
        ],
      ),
    );
  }
}

//
// ───────────────────────────────
// NOTIFICATIONS
// ───────────────────────────────
//
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    bool push = true;
    bool email = true;
    bool sms = false;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: _appBar("Notifications"),
      body: StatefulBuilder(
        builder: (_, setState) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              _sectionTitle("Communication preferences"),
              const SizedBox(height: 10),
              _switchTile("Push notifications",
                  "Bookings & reminders", push, (v) {
                    setState(() => push = v);
                  }),
              _switchTile(
                  "Email updates", "Invoices & updates", email, (v) {
                setState(() => email = v);
              }),
              _switchTile("SMS alerts", "Critical alerts", sms, (v) {
                setState(() => sms = v);
              }),
            ],
          );
        },
      ),
    );
  }
}

//
// ───────────────────────────────
// SHARED HELPERS
// ───────────────────────────────
//
PreferredSizeWidget _appBar(String title) => AppBar(
  title: Text(title,
      style: const TextStyle(
          fontWeight: FontWeight.w600, color: Colors.black87)),
  backgroundColor: Colors.transparent,
  elevation: 0,
  scrolledUnderElevation: 0,
  iconTheme: const IconThemeData(color: Colors.black87),
);

Widget _card({required Widget child}) => Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(_cardRadius),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 10,
        offset: const Offset(0, 6),
      ),
    ],
  ),
  child: child,
);

Widget _sectionTitle(String text) => Text(
  text,
  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
);

Widget _filledField(String label,
    {TextInputType keyboard = TextInputType.text}) {
  return TextField(
    keyboardType: keyboard,
    decoration: InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

Widget _chip(String text) => Container(
  margin: const EdgeInsets.only(right: 6),
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
  decoration: BoxDecoration(
    color: const Color(0xFFE0F7FA),
    borderRadius: BorderRadius.circular(12),
  ),
  child: Text(text,
      style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFF0083B0))),
);

Widget _helpTile(IconData icon, String title, String subtitle) => _card(
  child: Row(
    children: [
      Icon(icon, color: Colors.black87),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(subtitle,
                style:
                const TextStyle(fontSize: 13, color: Colors.black54)),
          ],
        ),
      ),
      const Icon(Icons.chevron_right, color: Colors.black26),
    ],
  ),
);

Widget _switchTile(String title, String subtitle, bool value,
    ValueChanged<bool> onChanged) =>
    _card(
      child: SwitchListTile(
        title:
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
      ),
    );
