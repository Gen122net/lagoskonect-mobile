import 'package:flutter/material.dart';
import 'package:lagoskonnect/widgets/common/app_bottom_nav_bar.dart';
import 'package:lagoskonnect/pages/app/home_page.dart';
import 'package:lagoskonnect/pages/app/reel_feed_page.dart';
import 'package:lagoskonnect/pages/app/chat_list_page.dart';
import 'package:lagoskonnect/pages/app/trending_news_page.dart'; // Updated Import
import 'package:lagoskonnect/pages/app/profile_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  // Must match AppBottomNavBar order: Home, Reels, Chats, Trending, Profile
  final List<Widget> _pages = const [
    HomePage(),
    ReelFeedPage(),
    ChatListPage(),
    TrendingNewsPage(), // Wired the new Trending News page here
    ProfilePage(),
  ];

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    // Hide bottom nav on full-screen Reels (index 1), common premium pattern
    final hideNav = _currentIndex == 1;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: hideNav
          ? null
          : AppBottomNavBar(
              currentIndex: _currentIndex,
              onTap: _onNavTap,
            ),
    );
  }
}