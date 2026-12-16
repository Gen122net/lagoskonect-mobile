import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/support_ticket.dart';
import 'package:lagoskonnect/services/support_service.dart';

class TicketDetailPage extends StatefulWidget {
  final int ticketId;
  const TicketDetailPage({super.key, required this.ticketId});

  @override
  State<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends State<TicketDetailPage> {
  SupportTicket? _ticket;
  List<SupportMessage> _messages = [];
  bool _loading = true;
  String? _error;
  final _reply = TextEditingController();
  bool _sending = false;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reply.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final response = await context.read<SupportService>().fetchTicket(widget.ticketId);
    if (!mounted) return;
    if (response.isSuccess && response.data != null) {
      setState(() {
        _ticket = response.data!.ticket;
        _messages = response.data!.messages;
        _error = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } else {
      setState(() => _error = response.error?.message ?? 'Could not open that.');
    }
    setState(() => _loading = false);
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _send() async {
    final text = _reply.text.trim();
    if (text.length < 2 || _sending) return;

    setState(() => _sending = true);
    final response = await context.read<SupportService>().replyToTicket(
          id: widget.ticketId,
          message: text,
        );
    if (!mounted) return;
    setState(() => _sending = false);

    if (response.isSuccess && response.data != null) {
      _reply.clear();
      setState(() => _messages = response.data!);
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.error?.message ?? 'That did not send.'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = _ticket;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(ticket?.subject ?? 'Case', style: AppTextStyles.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                  ),
                )
              : ticket == null
                  ? const SizedBox.shrink()
                  : Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                          decoration: const BoxDecoration(
                            border: Border(bottom: BorderSide(color: AppColors.borderLight)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${ticket.ref} · opened ${_fmt(ticket.createdAt)}',
                                  style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _statusBg(ticket.status),
                                  borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
                                ),
                                child: Text(
                                  ticket.statusLabel,
                                  style: AppTextStyles.labelSmall.copyWith(color: _statusFg(ticket.status)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(AppDimensions.paddingL),
                            itemCount: _messages.length,
                            itemBuilder: (context, i) => _bubble(_messages[i]),
                          ),
                        ),
                        if (ticket.status == 'closed')
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'This case is closed. Ask a new question if you still need us.',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.caption,
                            ),
                          )
                        else
                          SafeArea(
                            top: false,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _reply,
                                      minLines: 1,
                                      maxLines: 4,
                                      decoration: InputDecoration(
                                        hintText: 'Add something…',
                                        filled: true,
                                        fillColor: AppColors.surface,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _sending
                                      ? const Padding(
                                          padding: EdgeInsets.all(10),
                                          child: SizedBox(
                                            width: 20, height: 20,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          ),
                                        )
                                      : IconButton(
                                          onPressed: _send,
                                          icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                                        ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
    );
  }

  Widget _bubble(SupportMessage m) {
    final mine = m.isFromMember;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(mine ? 14 : 2),
            bottomRight: Radius.circular(mine ? 2 : 14),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mine ? 'You' : 'Lagos Konect',
              style: AppTextStyles.labelSmall.copyWith(
                color: mine ? AppColors.white70 : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              m.body,
              style: AppTextStyles.bodyMedium.copyWith(
                color: mine ? AppColors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _fmt(m.createdAt),
              style: AppTextStyles.caption.copyWith(
                color: mine ? AppColors.white70 : AppColors.textMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'resolved':
        return AppColors.successBg;
      case 'pending':
        return AppColors.infoBg;
      case 'closed':
        return AppColors.surfaceHover;
      default:
        return AppColors.warningBg;
    }
  }

  Color _statusFg(String status) {
    switch (status) {
      case 'resolved':
        return AppColors.success;
      case 'pending':
        return AppColors.info;
      case 'closed':
        return AppColors.textMuted;
      default:
        return AppColors.warning;
    }
  }

  String _fmt(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '';
    return DateFormat('d MMM, h:mm a').format(dt);
  }
}
