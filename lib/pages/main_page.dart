import 'package:flutter/material.dart';
import 'package:lagoskonnect/widgets/common/app_bottom_nav_bar.dart';
import 'package:lagoskonnect/pages/app/home_page.dart';
import 'package:lagoskonnect/pages/app/reel_feed_page.dart';
import 'package:lagoskonnect/pages/app/chat_list_page.dart';
import 'package:lagoskonnect/pages/app/trending_news_page.dart'; // Updated Import
import 'package:lagoskonnect/pages/app/profile_page.dart';

class MainPage extends StatefulWidget {
  /// Which bottom-nav tab to land on — set when the drawer jumps here from a
  /// pushed page (e.g. "Reels" from the drawer while on Settings).
  final int initialIndex;

  const MainPage({super.key, this.initialIndex = 0});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late int _currentIndex = widget.initialIndex;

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
    return Scaffold(
      extendBody: false,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      // Always visible — it's the only escape route from a tab that has no
      // back stack of its own (see each tab page's own drawer/back handling).
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
