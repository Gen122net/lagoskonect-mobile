import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/notification_service.dart';
import 'package:lagoskonnect/models/notification.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  List<AppNotification> _notifications = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _isLoading = true);
    final res = await context.read<NotificationService>().fetchNotifications();
    if (!mounted) return;
    if (res.isSuccess && res.data != null) {
      setState(() {
        _notifications = res.data!.data;
        _errorMessage = null;
      });
    } else {
      setState(() => _errorMessage = res.error?.message);
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text('Notifications', style: AppTextStyles.headlineSmall),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          if (_notifications.isNotEmpty)
            IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? _buildError()
          : _notifications.isEmpty
          ? _buildEmpty()
          : RefreshIndicator(
        onRefresh: _fetch,
        color: AppColors.primary,
        child: ListView(
          children: [
            _sectionHeader('RECENT'),
            ..._notifications.take(3).map(_tile),
            if (_notifications.length > 3) ...[
              _sectionHeader('YESTERDAY'),
              ..._notifications.skip(3).map(_tile),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
    child: Text(t, style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
  );

  Widget _tile(AppNotification n) {
    final unread = !n.isRead;
    return Container(
      color: unread ? AppColors.surface : null,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        leading: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: _bg(n.category),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_icon(n.category), color: _fg(n.category), size: 22),
        ),
        title: Text(n.title, style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${n.category} · ${n.createdAt}',
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
        ),
        trailing: unread
            ? Container(
          width: 8, height: 8,
          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
        )
            : null,
        onTap: () {},
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 44, color: AppColors.textMuted),
            const SizedBox(height: 16),
            Text('Could not load notifications', style: AppTextStyles.titleMedium),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 160,
              child: AppButton(
                text: 'Retry',
                leading: const Icon(Icons.refresh_rounded, size: 18, color: Colors.white),
                isExpanded: true,
                onPressed: _fetch,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withValues(alpha: 0.15), blurRadius: 40, spreadRadius: 8),
                ],
                color: AppColors.primary15,
              ),
              child: const Icon(Icons.notifications_off_outlined, size: 44, color: AppColors.primary),
            ),
            const SizedBox(height: 24),
            Text('No notification!', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text(
              "You have no new notifications at the moment.\nWe'll alert you when there's a governance\nupdate or a new discussion in your LGA.",
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 160,
              child: AppButton(
                text: 'Refresh',
                leading: const Icon(Icons.refresh_rounded, size: 18, color: Colors.white),
                isExpanded: true,
                onPressed: _fetch,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _bg(String c) {
    switch (c.toLowerCase()) {
      case 'official':
        return AppColors.primary15;
      case 'community':
        return AppColors.infoBg;
      case 'system':
        return AppColors.warningBg;
      default:
        return AppColors.surfaceHover;
    }
  }

  Color _fg(String c) {
    switch (c.toLowerCase()) {
      case 'official':
        return AppColors.primary;
      case 'community':
        return AppColors.info;
      case 'system':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _icon(String c) {
    switch (c.toLowerCase()) {
      case 'official':
        return Icons.campaign_outlined;
      case 'community':
        return Icons.chat_bubble_outline;
      case 'system':
        return Icons.error_outline;
      default:
        return Icons.notifications_none;
    }
  }
}