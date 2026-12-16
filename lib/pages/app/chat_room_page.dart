import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/chat_message.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/chat_service.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/pages/app/user_profile_page.dart';

/// The LGA group chat room — one room per LGA, matching the server's
/// /chat/messages (scoped by lgaId), not a 1:1 conversation.
class ChatRoomPage extends StatefulWidget {
  final int lgaId;
  final String lgaName;

  const ChatRoomPage({super.key, required this.lgaId, required this.lgaName});

  @override
  State<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<ChatRoomPage> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<ChatMessage> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _errorMessage;
  int? _onlineCount;
  bool _searching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchMessages();
    _fetchOnlineCount();
  }

  Future<void> _fetchOnlineCount() async {
    final response = await context.read<ChatService>().fetchOnlineCount(widget.lgaId);
    if (!mounted) return;
    if (response.isSuccess && response.data != null) {
      setState(() => _onlineCount = response.data!);
    }
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<ChatMessage> get _visibleMessages {
    if (_searchQuery.isEmpty) return _messages;
    final q = _searchQuery.toLowerCase();
    return _messages.where((m) => (m.text ?? '').toLowerCase().contains(q)).toList();
  }

  Future<void> _fetchMessages() async {
    setState(() => _isLoading = true);

    final chatService = context.read<ChatService>();
    final response = await chatService.fetchMessages(lgaId: widget.lgaId);

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      setState(() {
        _messages = response.data!.data;
        _errorMessage = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } else {
      setState(() =>
          _errorMessage = response.error?.message ?? 'Failed to load messages');
    }

    setState(() => _isLoading = false);
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
  }

  Future<void> _send() async {
    final text = _msgController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    _msgController.clear();

    final chatService = context.read<ChatService>();
    final response =
        await chatService.sendMessage(lgaId: widget.lgaId, text: text);

    if (!mounted) return;
    setState(() => _isSending = false);

    if (response.isSuccess && response.data != null) {
      setState(() => _messages = [..._messages, response.data!]);
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(response.error?.message ?? 'Message failed to send')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final myId = context.watch<AuthService>().currentUser?.id;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            AvatarWidget(size: 36, fallbackText: widget.lgaName),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${widget.lgaName} LGA',
                style: AppTextStyles.titleMedium
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              color: AppColors.bg,
              child: Row(
                children: [
                  Text(
                    _onlineCount != null
                        ? '$_onlineCount ACTIVE MEMBER${_onlineCount == 1 ? '' : 'S'}'
                        : 'ACTIVE MEMBERS',
                    style: AppTextStyles.overline
                        .copyWith(color: AppColors.success),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded,
                        size: 19, color: AppColors.textMuted),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() {
                      _searching = !_searching;
                      if (!_searching) {
                        _searchController.clear();
                        _searchQuery = '';
                      }
                    }),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded,
                        size: 19, color: AppColors.textMuted),
                    onSelected: (v) {
                      if (v == 'refresh') _fetchMessages();
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'refresh', child: Text('Refresh')),
                    ],
                  ),
                ],
              ),
            ),
            if (_searching)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  onChanged: (v) => setState(() => _searchQuery = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search messages…',
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            Expanded(child: _buildBody(myId)),

            // Input Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: AppColors.bg,
                border: Border(top: BorderSide(color: AppColors.borderLight)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(
                    icon: _isSending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded,
                            color: AppColors.primary),
                    onPressed: _isSending ? null : _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(int? myId) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorMessage!,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              TextButton(onPressed: _fetchMessages, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_messages.isEmpty) {
      return Center(
        child: Text('No messages yet. Say hello!',
            style:
                AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted)),
      );
    }

    final visible = _visibleMessages;
    if (_searchQuery.isNotEmpty && visible.isEmpty) {
      return Center(
        child: Text('No messages match "$_searchQuery"',
            style:
                AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted)),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchMessages,
      color: AppColors.primary,
      child: ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      itemCount: visible.length,
      itemBuilder: (context, i) {
        final msg = visible[i];
        final isMe = myId != null && msg.userId == myId;

        final bubble = Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * (isMe ? 0.75 : 0.66)),
            decoration: BoxDecoration(
              color: isMe ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMe ? 16 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 16),
              ),
              border: isMe ? null : Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isMe)
                  GestureDetector(
                    onTap: () => openUserProfile(context, msg.userName),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        msg.userName,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                Text(
                  msg.text ?? '',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isMe ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(msg.createdAt),
                  style: AppTextStyles.caption.copyWith(
                    color: isMe ? Colors.white70 : AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          );

        if (isMe) {
          return Align(alignment: Alignment.centerRight, child: bubble);
        }
        // Other members: their picture sits beside the message, and tapping
        // it (or their name) opens their profile.
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8, top: 2),
              child: AvatarWidget(
                imageUrl: msg.avatarUrl,
                fallbackText: msg.userName,
                size: 34,
                onTap: () => openUserProfile(context, msg.userName),
              ),
            ),
            Flexible(child: bubble),
          ],
        );
      },
      ),
    );
  }

  String _formatTime(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    return DateFormat('h:mm a').format(dt.toLocal());
  }
}
