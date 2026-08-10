import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'parent/home_screen.dart';
import 'parent/search_screen.dart';
import 'parent/bookings_screen.dart';

/// Root shell for a signed-in parent: bottom tab bar over Home / Browse /
/// Bookings / Messages / Profile. Sitter accounts and the admin dashboard
/// get their own shells (see screens/sitter and screens/admin) since
/// their navigation and permissions are different.
class MainShell extends StatefulWidget {
  final String parentFirstName;
  const MainShell({super.key, required this.parentFirstName});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(parentFirstName: widget.parentFirstName, onSeeAllTapped: () => setState(() => _index = 1)),
      const SearchScreen(),
      const BookingsScreen(),
      const _PlaceholderScreen(title: 'Messages', icon: Icons.chat_bubble_outline_rounded, message: 'Messages with your sitters will show up here.'),
      const _PlaceholderScreen(title: 'Profile', icon: Icons.person_outline_rounded, message: 'Family profile, payment methods, and settings go here.'),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.sageDeep.withOpacity(0.12),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded, color: AppColors.sageDeep), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search_rounded), selectedIcon: Icon(Icons.search_rounded, color: AppColors.sageDeep), label: 'Browse'),
          NavigationDestination(icon: Icon(Icons.calendar_today_outlined), selectedIcon: Icon(Icons.calendar_today_rounded, color: AppColors.sageDeep), label: 'Bookings'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline_rounded), selectedIcon: Icon(Icons.chat_bubble_rounded, color: AppColors.sageDeep), label: 'Messages'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded, color: AppColors.sageDeep), label: 'Profile'),
        ],
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final String message;
  const _PlaceholderScreen({required this.title, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 36, color: const Color(0xFFD8D5D1)),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center, style: AppTextStyles.body(size: 14, weight: FontWeight.w600, color: AppColors.inkSoft)),
            ],
          ),
        ),
      ),
    );
  }
}
