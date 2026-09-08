import 'package:flutter/material.dart';
import 'package:lagoskonnect/widgets/common/app_bottom_nav_bar.dart';
import 'package:lagoskonnect/pages/app/news_page.dart';
import 'package:lagoskonnect/pages/app/reel_feed_page.dart';
import 'package:lagoskonnect/pages/app/chat_list_page.dart';
import 'package:lagoskonnect/pages/app/notification_page.dart';
import 'package:lagoskonnect/pages/app/profile_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const NewsPage(),
    const NewsPage(),
    const ReelFeedPage(),
    const ChatListPage(),
    const NotificationPage(),
    const ProfilePage(),
  ];

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
