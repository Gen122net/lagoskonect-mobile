import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/dm_conversation.dart';
import 'package:lagoskonnect/services/dm_service.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';

class DmThreadPage extends StatefulWidget {
  final DmConversation conversation;

  const DmThreadPage({super.key, required this.conversation});

  @override
  State<DmThreadPage> createState() => _DmThreadPageState();
}

class _DmThreadPageState extends State<DmThreadPage> {
  final _controller = TextEditingController();
  List<DmMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    final response = await context.read<DmService>().fetchMessages(
          widget.conversation.conversationId,
        );
    if (!mounted) return;
    if (response.isSuccess && response.data != null) {
      setState(() => _messages = response.data!.data);
    }
    setState(() => _loading = false);
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    _controller.clear();
    final response = await context.read<DmService>().sendMessage(
          conversationId: widget.conversation.conversationId,
          text: text,
        );
    if (!mounted) return;
    if (response.isSuccess && response.data != null) {
      setState(() => _messages = [..._messages, response.data!]);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(response.error?.message ?? 'Message failed to send')),
      );
    }
    setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.conversation.otherUser;
    return Scaffold(
      backgroundColor: const Color(0xFFF0FAF0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF0FAF0),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            AvatarWidget(
                imageUrl: user.avatarUrl, fallbackText: user.name, size: 34),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: AppTextStyles.titleSmall),
                Text(
                  widget.conversation.online ? 'Online' : 'Offline',
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
        actions: const [
          Icon(Icons.phone_outlined, color: AppColors.primary),
          SizedBox(width: 12),
          Icon(Icons.videocam_outlined, color: AppColors.primary),
          SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(AppDimensions.paddingL),
                    itemCount: _messages.length,
                    itemBuilder: (_, index) {
                      final message = _messages[index];
                      return Align(
                        alignment: message.mine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * .75,
                          ),
                          decoration: BoxDecoration(
                            color: message.mine
                                ? AppColors.primary
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  message.text,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: message.mine
                                        ? AppColors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatTime(message.createdAt),
                                style: AppTextStyles.caption.copyWith(
                                  color: message.mine
                                      ? AppColors.white70
                                      : AppColors.textMuted,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              color: AppColors.white,
              child: Row(
                children: [
                  const Icon(Icons.attach_file_rounded,
                      color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Message...',
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded,
                            color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? '' : DateFormat('h:mm a').format(date.toLocal());
  }
}
