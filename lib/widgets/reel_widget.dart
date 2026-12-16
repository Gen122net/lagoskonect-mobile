import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:lagoskonnect/models/reel.dart';
import 'package:lagoskonnect/services/reel_service.dart';
import 'package:lagoskonnect/pages/app/user_profile_page.dart';
import 'package:lagoskonnect/widgets/reel_comments_sheet.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class ReelWidget extends StatefulWidget {
  final Reel reel;
  /// Whether this reel is the one actually on screen right now. Defaults to
  /// true for standalone uses (e.g. opened full-screen from a profile) where
  /// there's no feed of competing reels to silence.
  final bool active;
  const ReelWidget({super.key, required this.reel, this.active = true});

  @override
  State<ReelWidget> createState() => _ReelWidgetState();
}

class _ReelWidgetState extends State<ReelWidget> {
  VideoPlayerController? _controller;
  bool _isPlaying = true;
  late bool _isLiked;
  late int _likes;
  late int _commentCount;
  bool _liking = false;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.reel.isLiked;
    _likes = widget.reel.likes;
    _commentCount = widget.reel.commentCount;
    _initVideo();
  }

  /// Optimistic like: flip immediately, then settle on what the server says.
  Future<void> _toggleLike() async {
    if (_liking) return;
    _liking = true;
    final wasLiked = _isLiked;
    final wasCount = _likes;
    setState(() {
      _isLiked = !wasLiked;
      _likes = wasLiked ? (wasCount > 0 ? wasCount - 1 : 0) : wasCount + 1;
    });

    final res = await context.read<ReelService>().toggleLike(widget.reel.reelId);
    _liking = false;
    if (!mounted) return;

    if (res.isSuccess && res.data != null) {
      setState(() {
        _isLiked = res.data!.liked;
        _likes = res.data!.likes;
      });
    } else {
      setState(() {
        _isLiked = wasLiked;
        _likes = wasCount;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.error?.message ?? 'Could not update your like.')),
      );
    }
  }

  void _openComments() {
    showReelCommentsSheet(
      context,
      reelId: widget.reel.reelId,
      initialCount: _commentCount,
      onCountChanged: (n) {
        if (mounted) setState(() => _commentCount = n);
      },
    );
  }

  void _openAuthor() =>
      openUserProfile(context, widget.reel.authorHandle ?? widget.reel.authorName);

  void _initVideo() {
    final url = widget.reel.videoUrl;
    if (url == null || url.isEmpty) return;

    _controller = VideoPlayerController.networkUrl(Uri.parse(url))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        _controller!.setLooping(true);
        if (widget.active) {
          _controller!.play();
        } else {
          _isPlaying = false;
        }
      }).catchError((_) {});
  }

  @override
  void didUpdateWidget(covariant ReelWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active == widget.active) return;
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    if (widget.active) {
      ctrl.play();
      setState(() => _isPlaying = true);
    } else {
      ctrl.pause();
      setState(() => _isPlaying = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_controller == null || !_controller!.value.isInitialized) return;
    setState(() {
      _isPlaying = !_isPlaying;
      _isPlaying ? _controller!.play() : _controller!.pause();
    });
  }

  String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(1, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    final isReady = ctrl != null && ctrl.value.isInitialized;

    return GestureDetector(
      onTap: _togglePlay,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video or thumbnail
          if (isReady)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: ctrl.value.size.width,
                height: ctrl.value.size.height,
                child: VideoPlayer(ctrl),
              ),
            )
          else if (widget.reel.thumbnailUrl != null && widget.reel.thumbnailUrl!.isNotEmpty)
            Image.network(
              widget.reel.thumbnailUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: Colors.black),
            )
          else
            Container(color: Colors.black),

          if (!isReady && (widget.reel.videoUrl?.isNotEmpty ?? false))
            const Center(child: CircularProgressIndicator(color: Colors.white)),

          if (isReady && !_isPlaying)
            const Center(child: Icon(Icons.play_arrow_rounded, size: 80, color: Colors.white70)),

          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              height: 260,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
          ),

          // Right-side action rail
          Positioned(
            right: 12,
            bottom: 120,
            child: Column(
              children: [
                _RailAction(
                  icon: _isLiked ? Icons.favorite : Icons.favorite_border,
                  label: _formatCount(_likes),
                  color: _isLiked ? Colors.redAccent : Colors.white,
                  onTap: _toggleLike,
                ),
                const SizedBox(height: 20),
                _RailAction(
                  icon: Icons.mode_comment_outlined,
                  label: _formatCount(_commentCount),
                  onTap: _openComments,
                ),
                const SizedBox(height: 20),
                _RailAction(
                  icon: Icons.share_outlined,
                  label: _formatCount(widget.reel.shares),
                  onTap: () {},
                ),
              ],
            ),
          ),

          // Bottom user info + caption
          Positioned(
            left: 16,
            right: 90,
            bottom: 96,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start, // Align to top of text
              children: [
                AvatarWidget(
                  imageUrl: widget.reel.authorAvatarUrl, // Updated field
                  fallbackText: widget.reel.authorName ?? 'U',
                  size: 44,
                  borderWidth: 2,
                  borderColor: Colors.white,
                  onTap: _openAuthor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: _openAuthor,
                        child: Text(
                          widget.reel.authorName ?? 'Anonymous',
                          style: AppTextStyles.titleSmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (widget.reel.caption != null && widget.reel.caption!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            widget.reel.caption!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (isReady)
            Positioned(
              left: 12, right: 12, bottom: 76,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ValueListenableBuilder<VideoPlayerValue>(
                    valueListenable: ctrl,
                    builder: (context, value, _) {
                      return Text(
                        '${_formatDuration(value.position)} / ${_formatDuration(value.duration)}',
                        style: AppTextStyles.caption.copyWith(color: Colors.white70),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: VideoProgressIndicator(
                      ctrl,
                      allowScrubbing: true,
                      padding: EdgeInsets.zero,
                      colors: const VideoProgressColors(
                        playedColor: Colors.white,
                        bufferedColor: Colors.white24,
                        backgroundColor: Colors.white10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RailAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _RailAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}