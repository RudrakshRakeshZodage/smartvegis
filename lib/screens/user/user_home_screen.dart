import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'price_comparison_screen.dart';
import 'raise_complaint_screen.dart';
import 'nearby_markets_view.dart';
import 'user_profile_screen.dart';
import '../common/chat_list_screen.dart';

import '../../widgets/responsive_layout.dart';
import 'package:go_router/go_router.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    NearbyMarketsView(),
    PriceComparisonScreen(),
    ChatListScreen(), // Placeholder for central button if needed, or re-arrange
    UserProfileScreen(),
  ];
  
  // Adjusted mapping for the 5-item bottom bar vs 4 items logic
  // Index 0: Home
  // Index 1: Compare
  // Index 2: FAB/Middle (Flash Deal or Scan) - No separate screen, checks separate logic? Or opens Flash Deal?
  // Index 3: Chats
  // Index 4: Profile
  
  // Simplified for now: 4 tabs, but we can style it to look like the reference.
  // Actually, let's stick to the 4 main screens, but the bar can visually support them.
  // Reference has 5 items. I will add a "Wallet/Cart" or similar dummy for now to balance it if needed,
  // but let's stick to the functioning 4 for reliability, just styled beautifully.
  
  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context) || ResponsiveLayout.isTablet(context);

    return Scaffold(
      // Remove default AppBar! Each screen (NearbyMarketsView) handles its own for a full-screen premium feel.
      // We only show it on Desktop where standard nav is preferred, OR remove it entirely there too.
      // Let's remove it entirely for a cleaner look. Sidebar handles nav on desktop.
      body: Stack(
        children: [
          // 1. Main Content
          Row(
            children: [
              if (isDesktop)
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (v) => setState(() => _selectedIndex = v),
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: Colors.white,
                  elevation: 5,
                  indicatorColor: Colors.green[100],
                  selectedIconTheme: const IconThemeData(color: Color(0xFF1B5E20)),
                  unselectedIconTheme: IconThemeData(color: Colors.grey[400]),
                  selectedLabelTextStyle: const TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold),
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: Text('Home')),
                    NavigationRailDestination(icon: Icon(Icons.compare_arrows_outlined), selectedIcon: Icon(Icons.compare_arrows), label: Text('Compare')),
                    NavigationRailDestination(icon: Icon(Icons.message_outlined), selectedIcon: Icon(Icons.message), label: Text('Chats')),
                    NavigationRailDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: Text('Profile')),
                  ],
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    child: CircleAvatar(
                      backgroundColor: Colors.green[50], 
                      child: const Icon(Icons.local_grocery_store, color: Colors.green),
                    ),
                  ),
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20.0),
                        child: IconButton(
                          icon: const Icon(Icons.logout, color: Colors.grey),
                          onPressed: () async {
                             await Provider.of<AuthService>(context, listen: false).signOut();
                             if (mounted) context.go('/login');
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                
              Expanded(
                child: MaxWidthContainer(
                   // Use IndexedStack to preserve state between tabs
                   child: IndexedStack(
                     index: _selectedIndex,
                     children: _widgetOptions,
                   ),
                ),
              ),
            ],
          ),

          // 2. Mobile Floating Bottom Bar (Horizontal)
          if (!isDesktop)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: _buildFloatingBottomBar(),
            ),
        ],
      ),
    );
  }

  Widget _buildFloatingBottomBar() {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFF1B5E20), 
        borderRadius: BorderRadius.circular(35), 
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(0, Icons.home_rounded),
          _buildNavItem(1, Icons.compare_arrows_rounded),
          
          // Central Action Button
          Container(
            height: 50, width: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5)]
            ),
            child: IconButton(
              icon: const Icon(Icons.add, color: Color(0xFF1B5E20), size: 30),
               onPressed: () => context.push('/map'),
            ),
          ),

          _buildNavItem(2, Icons.message_rounded),
          _buildNavItem(3, Icons.person_rounded),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon) {
    bool isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      customBorder: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: isSelected 
          ? BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle)
          : null,
        child: Icon(
          icon, 
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
          size: 24,
        ),
      ),
    );
  }
}

// Helper generic icon to avoid 'const' issues if we switch icons dynamically
class ClientIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const ClientIcon(this.icon, {super.key, required this.color, required this.size});
  @override
  Widget build(BuildContext context) => Icon(icon, color: color, size: size);
}

class MaxWidthContainer extends StatelessWidget {
  final Widget child;
  const MaxWidthContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: child,
      ),
    );
  }
}
