import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'users_list_screen.dart';

class MainPortalScreen extends StatefulWidget {
  const MainPortalScreen({super.key});

  @override
  State<MainPortalScreen> createState() => _MainPortalScreenState();
}

class _MainPortalScreenState extends State<MainPortalScreen> {
  int _currentIndex = 0;

  static const _navItems = <Map<String, dynamic>>[
    {'icon': Icons.home_filled, 'label': 'Home'},
    {'icon': Icons.notifications_none, 'label': 'Alerts'},
    {'icon': Icons.chat_bubble_outline, 'label': 'Messages'},
    {'icon': Icons.work_outline, 'label': 'Services'},
    {'icon': Icons.person_outline, 'label': 'Profile'},
  ];

  @override
  void initState() {
    super.initState();
    // Redirect to LoginScreen if user is not authenticated
    if (authService.currentUser == null) {
      Future.microtask(() {
        if (!mounted) return;
        final navigator = Navigator.of(context);
        navigator.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0B2540);
    const gold = Color(0xFFCFB04A);

    return Scaffold(
      backgroundColor: navy,
      body: Stack(
        children: [
          // Centered faint watermark/logo
          Center(
            child: Opacity(
              opacity: 0.08,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.gavel_rounded, size: 140.0, color: Colors.white),
                  SizedBox(height: 8.0),
                  Text(
                    'LawLink',
                    style: TextStyle(color: Colors.white, fontSize: 28.0),
                  ),
                ],
              ),
            ),
          ),

          // Top-right buttons: profile and users list
          Positioned(
            top: 20,
            right: 18,
            child: Row(
              children: [
                // Users list button
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const UsersListScreen(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6.0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: gold, width: 2.0),
                    ),
                    child: const Icon(
                      Icons.people_outline,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Profile button
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6.0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: gold, width: 2.0),
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // Custom bottom navigation bar matching the mock
      bottomNavigationBar: Container(
        color: const Color(0xFF111214),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 74,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_navItems.length, (index) {
                final item = _navItems[index];
                final selected = index == _currentIndex;

                return GestureDetector(
                  onTap: () => setState(() => _currentIndex = index),
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width / _navItems.length,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // top indicator
                        Container(
                          margin: const EdgeInsets.only(bottom: 6.0),
                          height: 3,
                          width: 40,
                          decoration: BoxDecoration(
                            color: selected ? gold : Colors.transparent,
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                        ),

                        Icon(
                          item['icon'] as IconData,
                          color: selected ? gold : Colors.white70,
                        ),
                        const SizedBox(height: 6.0),
                        Text(
                          item['label'] as String,
                          style: TextStyle(
                            color: selected ? gold : Colors.white54,
                            fontSize: 12.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
