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
    super.dispose();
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
                  const Icon(Icons.search_rounded,
                      size: 19, color: AppColors.textMuted),
                  const SizedBox(width: 12),
                  const Icon(Icons.more_vert_rounded,
                      size: 19, color: AppColors.textMuted),
                ],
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

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      itemCount: _messages.length,
      itemBuilder: (context, i) {
        final msg = _messages[i];
        final isMe = myId != null && msg.userId == myId;

        return Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75),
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
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      msg.userName,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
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
          ),
        );
      },
    );
  }

  String _formatTime(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    return DateFormat('h:mm a').format(dt.toLocal());
  }
}
