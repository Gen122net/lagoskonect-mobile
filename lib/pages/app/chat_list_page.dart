import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/chat_service.dart';
import 'package:lagoskonnect/models/chat_preview.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  List<ChatPreview> _conversations = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchConversations();
  }

  Future<void> _fetchConversations() async {
    setState(() => _isLoading = true);

    final chatService = Provider.of<ChatService>(context, listen: false);
    final response = await chatService.fetchConversations();

    if (response.isSuccess && response.data != null) {
      setState(() {
        _conversations = response.data!.data;
        _errorMessage = null;
      });
    } else {
      setState(() => _errorMessage = response.error?.message ?? 'Failed to load conversations');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Chat'),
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
              ? _buildError()
              : _conversations.isEmpty
                  ? _buildEmpty()
                  : ListView.separated(
                      itemCount: _conversations.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.borderLight),
                      itemBuilder: (context, index) {
                        final conv = _conversations[index];
                        return ListTile(
                          leading: AvatarWidget(
                            size: AppDimensions.avatarL,
                            fallbackText: conv.name,
                          ),
                          title: Text(conv.name, style: AppTextStyles.titleMedium),
                          subtitle: conv.lastMessage != null
                              ? Text(
                                  conv.lastMessage!.text,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                                )
                              : const SizedBox.shrink(),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (conv.lastMessage != null)
                                Text(
                                  _timeAgo(conv.lastMessage!.createdAt),
                                  style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                                ),
                              if (conv.unreadCount > 0)
                                Container(
                                  width: 20,
                                  height: 20,
                                  margin: const EdgeInsets.only(top: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      conv.unreadCount > 9 ? '9+' : conv.unreadCount.toString(),
                                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.white, fontSize: 10),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          onTap: () {},
                        );
                      },
                    ),
    );
  }

  String _timeAgo(String createdAt) {
    return 'Just now';
  }

  Widget _buildError() {
    return Center(
      child: Text(_errorMessage ?? 'Error', style: AppTextStyles.bodyMedium),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Text(
        'No conversations yet',
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
