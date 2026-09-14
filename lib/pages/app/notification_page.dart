import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/notification_service.dart';
import 'package:lagoskonnect/models/notification.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  List<AppNotification> _notifications = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  String? _errorMessage;
  bool _markingAll = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    if (!_hasMore || _isLoading) return;
    setState(() => _isLoading = true);

    final res = await context
        .read<NotificationService>()
        .fetchNotifications(page: _currentPage);
    if (!mounted) return;

    if (res.isSuccess && res.data != null) {
      final result = res.data!;
      setState(() {
        _notifications.addAll(result.data);
        _hasMore = result.hasMore;
        _currentPage++;
        _errorMessage = null;
      });
    } else {
      setState(() => _errorMessage = res.error?.message ?? 'Failed to load notifications');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _refresh() async {
    setState(() {
      _notifications = [];
      _currentPage = 1;
      _hasMore = true;
      _errorMessage = null;
    });
    await _fetch();
  }

  Future<void> _openNotification(AppNotification n) async {
    if (!n.isRead) {
      setState(() {
        final i = _notifications.indexWhere((x) => x.id == n.id);
        if (i != -1) _notifications[i] = n.copyWithRead(true);
      });
      // Fire-and-forget: the row already reflects "read" optimistically; a
      // failure here just means it reappears as unread next refresh.
      context.read<NotificationService>().markNotificationRead(n.id);
    }
    // Notifications can point at very different destinations (a news post, a
    // marketplace listing, a chat thread, a job post...). Routing every
    // `linkTo` correctly needs a central deep-link resolver we don't have
    // yet, so for now opening just marks it read rather than guessing a
    // route and landing somewhere wrong.
  }

  Future<void> _markAllRead() async {
    setState(() => _markingAll = true);
    final response = await context.read<NotificationService>().markAllRead();
    if (!mounted) return;
    setState(() => _markingAll = false);

    if (response.isSuccess) {
      setState(() {
        _notifications = _notifications.map((n) => n.copyWithRead(true)).toList();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.error?.message ?? 'Could not mark all as read'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = _notifications.any((n) => !n.isRead);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: const Text('Notifications', style: AppTextStyles.headlineSmall),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          if (_notifications.isNotEmpty)
            _markingAll
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) {
                      if (value == 'mark_all') _markAllRead();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'mark_all',
                        enabled: hasUnread,
                        child: const Text('Mark all as read'),
                      ),
                    ],
                  ),
        ],
      ),
      body: _isLoading && _notifications.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null && _notifications.isEmpty
              ? _buildError()
              : _notifications.isEmpty
                  ? _buildEmpty()
                  : RefreshIndicator(
                      onRefresh: _refresh,
                      color: AppColors.primary,
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (notification) {
                          if (notification is ScrollEndNotification &&
                              notification.metrics.extentAfter < 100) {
                            _fetch();
                          }
                          return false;
                        },
                        child: _buildGroupedList(),
                      ),
                    ),
    );
  }

  Widget _buildGroupedList() {
    final groups = _groupByDate(_notifications);
    final items = <Widget>[];
    for (final group in groups.entries) {
      items.add(_sectionHeader(group.key));
      items.addAll(group.value.map(_tile));
    }
    if (_hasMore) {
      items.add(const Padding(
        padding: EdgeInsets.all(AppDimensions.paddingM),
        child: Center(child: CircularProgressIndicator()),
      ));
    }
    return ListView(children: items);
  }

  Map<String, List<AppNotification>> _groupByDate(List<AppNotification> items) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final groups = <String, List<AppNotification>>{};

    for (final n in items) {
      final dt = DateTime.tryParse(n.createdAt)?.toLocal();
      String label;
      if (dt == null) {
        label = 'EARLIER';
      } else {
        final day = DateTime(dt.year, dt.month, dt.day);
        if (day == today) {
          label = 'TODAY';
        } else if (day == yesterday) {
          label = 'YESTERDAY';
        } else {
          label = 'EARLIER';
        }
      }
      groups.putIfAbsent(label, () => []).add(n);
    }

    // Keep a stable Today → Yesterday → Earlier order regardless of insertion.
    const order = ['TODAY', 'YESTERDAY', 'EARLIER'];
    return {
      for (final key in order)
        if (groups.containsKey(key)) key: groups[key]!,
    };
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
            '${n.category} · ${_timeAgo(n.createdAt)}',
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
        ),
        trailing: unread
            ? Container(
          width: 8, height: 8,
          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
        )
            : null,
        onTap: () => _openNotification(n),
      ),
    );
  }

  String _timeAgo(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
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
            const Text('Could not load notifications', style: AppTextStyles.titleMedium),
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
                onPressed: _refresh,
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
            const Text('No notification!', style: AppTextStyles.headlineMedium),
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
                onPressed: _refresh,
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
