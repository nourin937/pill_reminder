import 'package:flutter/material.dart';

// ✅ These 3 imports connect the tabs to your pages
import 'task_page.dart';
import 'pills_page.dart';
import 'settings_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  // ✅ This list decides which page opens for each bottom tab
  final pages = const [
    TaskPage(),     // index 0
    PillsPage(),    // index 1
    SettingsPage(), // index 2
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[index], // ✅ shows the selected page

      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            label: "Task",
          ),
          NavigationDestination(
            icon: Icon(Icons.medication_outlined),
            label: "Pills",
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: "Settings",
          ),
        ],
      ),
    );
  }
}
