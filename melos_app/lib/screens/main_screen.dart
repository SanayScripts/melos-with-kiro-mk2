import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/feed_provider.dart';
import '../providers/community_provider.dart';
import '../providers/message_provider.dart';
import '../providers/map_provider.dart';
import '../widgets/custom_bottom_nav.dart';
import 'home_feed_screen.dart';
import 'map_screen.dart';
import 'communities_screen.dart';
import 'chat_list_screen.dart';
import 'settings_screen.dart';
import '../utils/constants.dart';

/// Main screen with bottom navigation containing all primary app features
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Handle bottom navigation tap
  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  /// Handle page view changes
  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FeedProvider()),
        ChangeNotifierProvider(create: (_) => CommunityProvider()),
        ChangeNotifierProvider(create: (_) => MessageProvider()),
        ChangeNotifierProvider(create: (_) => MapProvider()),
      ],
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          onPageChanged: _onPageChanged,
          children: [
            const HomeFeedScreen(),
            const MapScreen(),
            const CommunitiesScreen(),
            const ChatListScreen(),
            _buildSettingsScreen(),
          ],
        ),
        bottomNavigationBar: CustomBottomNav(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          items: const [
            CustomBottomNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home,
              label: 'Feed',
            ),
            CustomBottomNavItem(
              icon: Icons.map_outlined,
              activeIcon: Icons.map,
              label: 'Map',
            ),
            CustomBottomNavItem(
              icon: Icons.groups_outlined,
              activeIcon: Icons.groups,
              label: 'Communities',
            ),
            CustomBottomNavItem(
              icon: Icons.chat_outlined,
              activeIcon: Icons.chat,
              label: 'Messages',
            ),
            CustomBottomNavItem(
              icon: Icons.person_outline,
              activeIcon: Icons.person,
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }





  /// Settings screen (Profile tab)
  Widget _buildSettingsScreen() {
    return const SettingsScreen();
  }
}