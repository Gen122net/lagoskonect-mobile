import 'package:flutter/material.dart';
import 'package:lagoskonnect/pages/main_page.dart';
import 'package:lagoskonnect/widgets/common/app_bottom_nav_bar.dart';

/// Hosts a pushed page inside the same navigation experience as the main tabs.
class AppPageScaffold extends StatelessWidget {
  final Widget page;
  final int currentIndex;

  const AppPageScaffold({
    super.key,
    required this.page,
    this.currentIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: page,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentIndex,
        onTap: (index) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => MainPage(initialIndex: index)),
          );
        },
      ),
    );
  }
}
