import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'homepage.dart';



class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const bg = Color(0xFF0F1115);
  static const card = Color(0xFF1A1D22);
  static const divider = Color(0xFF2A2F36);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 18),
            const Text(
              "Setting",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 18),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // Premium Plan single card
                  _groupCard(
                    children: [
                      _tile(
                        context,
                        icon: Icons.workspace_premium_outlined,
                        title: "Premium Plan",
                        onTap: () {
                          _toast(context, "Premium Plan tapped");
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  _sectionTitle("Setting"),
                  const SizedBox(height: 8),

                  // Setting group
                  _groupCard(
                    children: [
                      _tile(
                        context,
                        icon: Icons.notifications_none,
                        title: "Notification & Record",
                        onTap: () => _toast(context, "Notification & Record tapped"),
                      ),
                      _line(),
                      _tile(
                        context,
                        icon: Icons.phone_android_outlined,
                        title: "Display Setting",
                        onTap: () => _toast(context, "Display Setting tapped"),
                      ),
                      _line(),
                      _tile(
                        context,
                        icon: Icons.person_outline,
                        title: "Account Setting",
                        onTap: () => _showAccountSheet(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  _sectionTitle("File Export"),
                  const SizedBox(height: 8),

                  // Export group
                  _groupCard(
                    children: [
                      _tile(
                        context,
                        icon: Icons.table_chart_outlined,
                        title: "Excel",
                        onTap: () => _toast(context, "Export Excel (later)"),
                      ),
                      _line(),
                      _tile(
                        context,
                        icon: Icons.picture_as_pdf_outlined,
                        title: "PDF",
                        onTap: () => _toast(context, "Export PDF (later)"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  _sectionTitle("About App"),
                  const SizedBox(height: 8),

                  // About group
                  _groupCard(
                    children: [
                      _tile(
                        context,
                        icon: Icons.star_border,
                        title: "Rate This App",
                        onTap: () => _toast(context, "Rate tapped"),
                      ),
                      _line(),
                      _tile(
                        context,
                        icon: Icons.share_outlined,
                        title: "Share This App",
                        onTap: () => _toast(context, "Share tapped"),
                      ),
                      _line(),
                      _tile(
                        context,
                        icon: Icons.info_outline,
                        title: "Detail Info",
                        onTap: () => _showDetailInfo(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- UI widgets ----------
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _groupCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }

  Widget _line() {
    return const Divider(height: 1, thickness: 1, color: divider);
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: Colors.white70),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white60),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
    );
  }

  // ---------- actions ----------
  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  void _showDetailInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF20242B),
        title: const Text("Detail Info", style: TextStyle(color: Colors.white)),
        content: const Text(
          "Daily Dose\nVersion: 1.0.0\n\nMore details can be added here.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  void _showAccountSheet(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF20242B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Account Setting",
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),

              if (user == null)
                const Text("You are using Guest mode", style: TextStyle(color: Colors.white70))
              else
                Text("Logged in as: ${user.email}", style: const TextStyle(color: Colors.white70)),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4DBBFF),
                    foregroundColor: Colors.black,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () async {
                    Navigator.pop(context);

                    await Supabase.instance.client.auth.signOut();
                    if (!context.mounted) return;

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomePage()),
                      (route) => false,
                    );
                  },
                  child: const Text("Sign Out", style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}
