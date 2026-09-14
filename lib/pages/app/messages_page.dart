import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/dm_conversation.dart';
import 'package:lagoskonnect/services/dm_service.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/pages/app/dm_thread_page.dart';
import 'package:lagoskonnect/widgets/common/app_page_scaffold.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  List<DmConversation> _conversations = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final response = await context.read<DmService>().fetchConversations();
    if (!mounted) return;
    if (response.isSuccess && response.data != null) {
      setState(() => _conversations = response.data!.data);
    } else {
      setState(
          () => _error = response.error?.message ?? 'Could not load messages.');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text('Messages', style: AppTextStyles.headlineSmall),
        actions: [
          IconButton(
              onPressed: _fetch, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: AppTextStyles.bodyMedium))
              : _conversations.isEmpty
                  ? Center(
                      child: Text(
                        'No private messages yet',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetch,
                      color: AppColors.primary,
                      child: ListView.separated(
                        itemCount: _conversations.length,
                        separatorBuilder: (_, __) => const Divider(
                            height: 1, color: AppColors.borderLight),
                        itemBuilder: (_, index) => _ConversationTile(
                          conversation: _conversations[index],
                        ),
                      ),
                    ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final DmConversation conversation;

  const _ConversationTile({required this.conversation});

  @override
  Widget build(BuildContext context) {
    final last = conversation.lastMessage;
    final timestamp = DateTime.tryParse(last?.createdAt ?? '');
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingL,
        vertical: 6,
      ),
      leading: Stack(
        children: [
          AvatarWidget(
            imageUrl: conversation.otherUser.avatarUrl,
            fallbackText: conversation.otherUser.name,
            size: 48,
          ),
          if (conversation.online)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        conversation.otherUser.name,
        style: AppTextStyles.titleMedium.copyWith(
          fontWeight:
              conversation.unread > 0 ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      subtitle: Text(
        last?.text ?? 'Start a private conversation',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.bodySmall.copyWith(
          color: conversation.unread > 0
              ? AppColors.textPrimary
              : AppColors.textSecondary,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (timestamp != null)
            Text(
              DateFormat('h:mm a').format(timestamp.toLocal()),
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            ),
          if (conversation.unread > 0)
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${conversation.unread}',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AppPageScaffold(
            currentIndex: 2,
            page: DmThreadPage(conversation: conversation),
          ),
        ),
      ),
    );
  }
}
