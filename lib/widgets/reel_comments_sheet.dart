import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/reel_comment.dart';
import 'package:lagoskonnect/pages/app/user_profile_page.dart';
import 'package:lagoskonnect/services/reel_service.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';

/// Opens the comments for a reel. [onCountChanged] is called with the new
/// total whenever the member posts, so the count on the reel updates too.
Future<void> showReelCommentsSheet(
  BuildContext context, {
  required String reelId,
  required int initialCount,
  required ValueChanged<int> onCountChanged,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.borderRadiusLG)),
    ),
    builder: (_) => _ReelCommentsSheet(
      reelId: reelId,
      initialCount: initialCount,
      onCountChanged: onCountChanged,
    ),
  );
}

class _ReelCommentsSheet extends StatefulWidget {
  final String reelId;
  final int initialCount;
  final ValueChanged<int> onCountChanged;

  const _ReelCommentsSheet({
    required this.reelId,
    required this.initialCount,
    required this.onCountChanged,
  });

  @override
  State<_ReelCommentsSheet> createState() => _ReelCommentsSheetState();
}

class _ReelCommentsSheetState extends State<_ReelCommentsSheet> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  List<ReelComment> _comments = [];
  final Map<int, List<ReelComment>> _replies = {};
  final Set<int> _expanded = {};
  final Set<int> _loadingReplies = {};

  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  String? _error;
  bool _sending = false;
  ReelComment? _replyingTo;
  late int _count = widget.initialCount;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 200) _loadMore();
    });
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await context.read<ReelService>().fetchComments(widget.reelId, page: 1);
    if (!mounted) return;
    setState(() {
      if (res.isSuccess && res.data != null) {
        _comments = res.data!.data;
        _hasMore = res.data!.hasMore;
        _page = 2;
      } else {
        _error = res.error?.message ?? 'Could not load comments.';
      }
      _loading = false;
    });
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    final res = await context.read<ReelService>().fetchComments(widget.reelId, page: _page);
    if (!mounted) return;
    setState(() {
      if (res.isSuccess && res.data != null) {
        _comments = [..._comments, ...res.data!.data];
        _hasMore = res.data!.hasMore;
        _page++;
      } else {
        _hasMore = false;
      }
      _loadingMore = false;
    });
  }

  Future<void> _toggleReplies(ReelComment c) async {
    if (_expanded.contains(c.id)) {
      setState(() => _expanded.remove(c.id));
      return;
    }
    setState(() {
      _expanded.add(c.id);
      _loadingReplies.add(c.id);
    });
    final res = await context.read<ReelService>().fetchReplies(widget.reelId, c.id);
    if (!mounted) return;
    setState(() {
      if (res.isSuccess && res.data != null) _replies[c.id] = res.data!;
      _loadingReplies.remove(c.id);
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);

    final target = _replyingTo;
    final res = await context.read<ReelService>().postComment(
          reelId: widget.reelId,
          text: text,
          parentId: target?.id,
        );
    if (!mounted) return;

    if (res.isSuccess && res.data != null) {
      final created = res.data!;
      setState(() {
        _input.clear();
        _replyingTo = null;
        _count++;
        if (created.parentId == null) {
          _comments = [created, ..._comments];
        } else {
          // Replies are flattened onto the root comment server-side.
          final rootId = created.parentId!;
          _replies[rootId] = [...(_replies[rootId] ?? []), created];
          _expanded.add(rootId);
          _comments = _comments
              .map((c) => c.id == rootId ? c.copyWithReplyCount(c.replyCount + 1) : c)
              .toList();
        }
        _sending = false;
      });
      widget.onCountChanged(_count);
    } else {
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.error?.message ?? 'Could not post your comment.')),
      );
    }
  }

  String _ago(String iso) {
    var s = iso.trim().replaceFirst(' ', 'T');
    if (!s.endsWith('Z') && !RegExp(r'[+-]\d\d:?\d\d$').hasMatch(s)) s = '${s}Z';
    final dt = DateTime.tryParse(s)?.toLocal();
    if (dt == null) return '';
    final d = DateTime.now().difference(dt);
    if (d.inMinutes < 1) return 'now';
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}h';
    if (d.inDays < 7) return '${d.inDays}d';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.75 + bottomInset,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text('Comments ($_count)',
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
            ),
            const Divider(height: 1, color: AppColors.borderLight),
            Expanded(child: _body()),
            _composer(),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
            TextButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_comments.isEmpty) {
      return Center(
        child: Text('No comments yet. Start the conversation.',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted)),
      );
    }
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _comments.length + (_loadingMore ? 1 : 0),
      itemBuilder: (context, i) {
        if (i >= _comments.length) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        final c = _comments[i];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tile(c, isReply: false),
            if (c.replyCount > 0)
              Padding(
                padding: const EdgeInsets.only(left: 62, bottom: 4),
                child: GestureDetector(
                  onTap: () => _toggleReplies(c),
                  child: Text(
                    _expanded.contains(c.id)
                        ? 'Hide replies'
                        : 'View ${c.replyCount} ${c.replyCount == 1 ? 'reply' : 'replies'}',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
                  ),
                ),
              ),
            if (_expanded.contains(c.id))
              if (_loadingReplies.contains(c.id))
                const Padding(
                  padding: EdgeInsets.only(left: 62, bottom: 8),
                  child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                )
              else
                ...(_replies[c.id] ?? []).map((r) => _tile(r, isReply: true, root: c)),
          ],
        );
      },
    );
  }

  Widget _tile(ReelComment c, {required bool isReply, ReelComment? root}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(isReply ? 62 : 16, 8, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AvatarWidget(
            imageUrl: c.avatarUrl,
            fallbackText: c.userName,
            size: isReply ? 26 : 34,
            onTap: () => openUserProfile(context, c.userName),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => openUserProfile(context, c.userName),
                      child: Text(c.userName,
                          style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    Text(_ago(c.createdAt),
                        style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(c.text, style: AppTextStyles.bodySmall.copyWith(height: 1.4)),
                GestureDetector(
                  onTap: () => setState(() => _replyingTo = root ?? c),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('Reply',
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _composer() {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.borderLight))),
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_replyingTo != null)
              Row(
                children: [
                  Expanded(
                    child: Text('Replying to @${_replyingTo!.userName}',
                        style: AppTextStyles.caption.copyWith(color: AppColors.primary)),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close_rounded, size: 16),
                    onPressed: () => setState(() => _replyingTo = null),
                  ),
                ],
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 3,
                    maxLength: 500,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: _replyingTo != null ? 'Write a reply…' : 'Add a comment…',
                      counterText: '',
                      filled: true,
                      fillColor: AppColors.surface,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                _sending
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : IconButton(
                        onPressed: _send,
                        icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
