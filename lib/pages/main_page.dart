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

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    // Built fresh each time rather than a fixed const list, so Reels can be
    // told whether it's the visible tab — see ReelFeedPage's `active` doc.
    // IndexedStack still keeps every tab's State alive across rebuilds.
    final pages = [
      const HomePage(),
      ReelFeedPage(active: _currentIndex == 1),
      const ChatListPage(),
      const TrendingNewsPage(), // Wired the new Trending News page here
      const ProfilePage(),
    ];
    return Scaffold(
      extendBody: false,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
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
