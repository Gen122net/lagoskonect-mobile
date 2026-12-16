import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/notification_service.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';

// Pages
import 'package:lagoskonnect/pages/app/jobs_page.dart';
import 'package:lagoskonnect/pages/app/marketplace_page.dart';
import 'package:lagoskonnect/pages/app/news_page.dart';
import 'package:lagoskonnect/pages/app/notification_page.dart';
import 'package:lagoskonnect/pages/app/profile_page.dart';
import 'package:lagoskonnect/pages/app/referral_page.dart';
import 'package:lagoskonnect/pages/app/settings/settings_page.dart';
import 'package:lagoskonnect/pages/app/chat_list_page.dart';
import 'package:lagoskonnect/pages/app/messages_page.dart';
import 'package:lagoskonnect/pages/app/create_post_page.dart';
import 'package:lagoskonnect/pages/app/support/support_home_page.dart';
import 'package:lagoskonnect/pages/app/events_page.dart';
import 'package:lagoskonnect/pages/app/challenge_page.dart';
import 'package:lagoskonnect/pages/main_page.dart';
import 'package:lagoskonnect/widgets/common/app_page_scaffold.dart';

class AppDrawer extends StatefulWidget {
  final String currentRoute;

  const AppDrawer({super.key, this.currentRoute = '/home'});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchUnreadCount();
  }

  Future<void> _fetchUnreadCount() async {
    final response = await context.read<NotificationService>().fetchUnreadCount();
    if (!mounted) return;
    if (response.isSuccess && response.data != null) {
      setState(() => _unreadCount = response.data!);
    }
  }

  Future<void> _go(BuildContext context, Widget page, {int currentIndex = 0}) {
    Navigator.of(context).pop(); // close drawer first
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AppPageScaffold(
          page: page,
          currentIndex: currentIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.currentUser;
    final currentRoute = widget.currentRoute;

    return Drawer(
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Row(
                children: [
                  AvatarWidget(
                    imageUrl: user?.avatarUrl,
                    fallbackText: user?.displayName ?? 'User',
                    size: 48,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'John Doe',
                          style: AppTextStyles.titleMedium
                              .copyWith(fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          user?.lgaName != null ? '${user!.lgaName}, LGA' : '—',
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.borderLight),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    _DrawerItem(
                      icon: Icons.home_rounded,
                      label: 'Home',
                      isActive: currentRoute == '/home',
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context)
                            .pushNamedAndRemoveUntil('/home', (_) => false);
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.show_chart_rounded,
                      label: 'News',
                      onTap: () => _go(context, const NewsPage()),
                    ),
                    _DrawerItem(
                      icon: Icons.work_outline_rounded,
                      label: 'Jobs',
                      onTap: () => _go(context, const JobsPage()),
                    ),
                    _DrawerItem(
                      icon: Icons.storefront_rounded,
                      label: 'Marketplace',
                      onTap: () => _go(context, const MarketplacePage()),
                    ),
                    _DrawerItem(
                      icon: Icons.movie_creation_outlined,
                      label: 'Reels',
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const MainPage(initialIndex: 1),
                          ),
                        );
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.forum_outlined,
                      label: 'Community Chat',
                      onTap: () => _go(context, const ChatListPage()),
                    ),
                    _DrawerItem(
                      icon: Icons.event_outlined,
                      label: 'Events',
                      onTap: () => _go(context, const EventsPage()),
                    ),
                    _DrawerItem(
                      icon: Icons.emoji_events_outlined,
                      label: '₦50K Challenge',
                      onTap: () => _go(context, const ChallengePage()),
                    ),
                    _DrawerItem(
                      icon: Icons.mail_outline_rounded,
                      label: 'Messages',
                      onTap: () => _go(context, const MessagesPage()),
                    ),
                    _DrawerItem(
                      icon: Icons.add_box_outlined,
                      label: 'Create Post',
                      onTap: () => _go(context, const CreatePostPage()),
                    ),
                    _DrawerItem(
                      icon: Icons.notifications_none_rounded,
                      label: 'Notifications',
                      badgeCount: _unreadCount,
                      onTap: () {
                        // Refresh the badge once the user comes back — the
                        // notifications page is where they get marked read.
                        _go(context, const NotificationPage()).then((_) {
                          if (mounted) _fetchUnreadCount();
                        });
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.star_border_rounded,
                      label: 'Referrals',
                      onTap: () => _go(context, const ReferralPage()),
                    ),
                    _DrawerItem(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      onTap: () => _go(context, const SettingsPage()),
                    ),
                    _DrawerItem(
                      icon: Icons.person_outline_rounded,
                      label: 'My Profile',
                      customLeading: AvatarWidget(
                        size: 24,
                        fallbackText: user?.displayName ?? 'U',
                        imageUrl: user?.avatarUrl,
                      ),
                      onTap: () => _go(context, const ProfilePage()),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(color: AppColors.borderLight),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  _DrawerItem(
                    icon: Icons.support_agent_rounded,
                    label: 'Customer Support',
                    onTap: () => _go(context, const SupportHomePage()),
                  ),
                  _DrawerItem(
                    icon: Icons.logout_rounded,
                    label: 'Logout',
                    color: const Color(0xFFF97316),
                    onTap: () {
                      authService.logout();
                      Navigator.of(context)
                          .pushNamedAndRemoveUntil('/login', (route) => false);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final int badgeCount;
  final Color? color;
  final Widget? customLeading;

  const _DrawerItem({
    required this.icon,
    required this.label,
    this.isActive = false,
    required this.onTap,
    this.badgeCount = 0,
    this.color,
    this.customLeading,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;
    final inactiveColor = color ?? AppColors.textPrimary;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 52,
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary15 : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: isActive ? AppColors.primary : Colors.transparent,
              width: 4,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            customLeading ??
                Icon(icon,
                    size: 24, color: isActive ? activeColor : inactiveColor),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.labelLarge.copyWith(
                  color: isActive ? activeColor : inactiveColor,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (badgeCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF97316),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
