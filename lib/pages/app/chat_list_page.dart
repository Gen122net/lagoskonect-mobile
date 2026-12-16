import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:lagoskonnect/services/chat_service.dart';
import 'package:lagoskonnect/models/chat_preview.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/widgets/common/app_logo.dart';
import 'package:lagoskonnect/widgets/common/app_drawer.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/pages/app/chat_room_page.dart';
import 'package:lagoskonnect/widgets/common/app_page_scaffold.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  List<ChatPreview> _conversations = [];
  bool _isLoading = true;
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _fetchConversations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchConversations() async {
    setState(() => _isLoading = true);

    final chatService = Provider.of<ChatService>(context, listen: false);
    final response = await chatService.fetchConversations();

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      setState(() {
        _conversations = response.data!.data;
        _errorMessage = null;
      });
    } else {
      setState(() => _errorMessage =
          response.error?.message ?? 'Failed to load conversations');
    }

    setState(() => _isLoading = false);
  }

  List<ChatPreview> get _filtered {
    if (_query.isEmpty) return _conversations;
    final q = _query.toLowerCase();
    return _conversations.where((c) {
      return c.name.toLowerCase().contains(q) ||
          (c.lastMessage?.text.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final conversations = _filtered;
    return Scaffold(
      backgroundColor: AppColors.bg,
      // Only reachable via a back arrow when pushed from the drawer itself;
      // as the "Chats" tab root there's nothing to pop to, so Flutter falls
      // back to a drawer button automatically (no explicit `leading` here).
      drawer: const AppDrawer(currentRoute: '/chats'),
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            const AppLogo(size: 28),
            const SizedBox(width: 8),
            Text('Community Chat',
                style: AppTextStyles.headlineSmall
                    .copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: _fetchConversations,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingL, vertical: 12),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v.trim()),
                decoration: InputDecoration(
                  hintText: 'Search communities...',
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.textMuted),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),

            // Conversations List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? Center(
                          child: Text(_errorMessage!,
                              style: AppTextStyles.bodyMedium))
                      : conversations.isEmpty
                          ? (_query.isNotEmpty
                              ? Center(
                                  child: Text('No communities match "$_query"',
                                      style: AppTextStyles.bodyMedium
                                          .copyWith(color: AppColors.textSecondary)))
                              : _buildEmpty())
                          : ListView.separated(
                              itemCount: conversations.length,
                              separatorBuilder: (_, __) => const Divider(
                                  height: 1,
                                  color: AppColors.borderLight,
                                  indent: 72),
                              itemBuilder: (context, index) {
                                final conv = conversations[index];
                                final hasUnread = conv.unreadCount > 0;

                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: AppDimensions.paddingL,
                                    vertical: 4,
                                  ),
                                  leading: AvatarWidget(
                                    size: 48,
                                    fallbackText: conv.name,
                                  ),
                                  title: Text(
                                    conv.name,
                                    style: AppTextStyles.titleMedium.copyWith(
                                      fontWeight: hasUnread
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      conv.lastMessage?.text ??
                                          'Tap to view conversation',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: hasUnread
                                            ? AppColors.textPrimary
                                            : AppColors.textSecondary,
                                        fontWeight: hasUnread
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        _formatTime(
                                            conv.lastMessage?.createdAt),
                                        style: AppTextStyles.caption.copyWith(
                                          color: hasUnread
                                              ? AppColors.primary
                                              : AppColors.textMuted,
                                        ),
                                      ),
                                      if (hasUnread)
                                        Container(
                                          margin: const EdgeInsets.only(top: 6),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 2),
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            '${conv.unreadCount}',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                    ],
                                  ),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => AppPageScaffold(
                                          currentIndex: 2,
                                          page: ChatRoomPage(
                                              lgaId: conv.id,
                                              lgaName: conv.name),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    return DateFormat('h:mm a').format(dt.toLocal());
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.chat_bubble_outline,
              size: 64, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text('No conversations yet',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
