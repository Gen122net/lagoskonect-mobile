import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/notification_service.dart';
import 'package:lagoskonnect/models/notification.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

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
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() => _isLoading = true);

    final notifService = Provider.of<NotificationService>(context, listen: false);
    final response = await notifService.fetchNotifications();

    if (response.isSuccess && response.data != null) {
      setState(() {
        _notifications = response.data!.data;
        _errorMessage = null;
      });
    } else {
      setState(() => _errorMessage = response.error?.message ?? 'Failed to load notifications');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!, style: AppTextStyles.bodyMedium))
              : _notifications.isEmpty
                  ? const Center(child: Text('No notifications'))
                  : ListView.separated(
                      itemCount: _notifications.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.borderLight),
                      itemBuilder: (context, index) {
                        final notif = _notifications[index];
                        return ListTile(
                          leading: CircleAvatar(
                            radius: AppDimensions.avatarSM / 2,
                            backgroundColor: _getCategoryColor(notif.category),
                            child: Icon(
                              Icons.notifications,
                              size: AppDimensions.iconSM,
                              color: AppColors.white,
                            ),
                          ),
                          title: Text(notif.title, style: AppTextStyles.titleMedium),
                          subtitle: Text(
                            notif.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                          ),
                          trailing: Text(
                            notif.createdAt,
                            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                          ),
                          tileColor: notif.isRead ? null : AppColors.primary15,
                          onTap: () {},
                        );
                      },
                    ),
    );
  }

  Color _getCategoryColor(String category) {
    return category == 'Official' ? AppColors.info : AppColors.primary;
  }
}
