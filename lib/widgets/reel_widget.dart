import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:lagoskonnect/models/reel.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class ReelWidget extends StatefulWidget {
  final Reel reel;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;

  const ReelWidget({
    super.key,
    required this.reel,
    this.onLike,
    this.onComment,
    this.onShare,
  });

  @override
  State<ReelWidget> createState() => _ReelWidgetState();
}

class _ReelWidgetState extends State<ReelWidget> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool _initialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  void _initVideo() async {
    final videoUrl = widget.reel.videoUrl;
    if (videoUrl == null || videoUrl.isEmpty) {
      setState(() => _hasError = true);
      return;
    }

    try {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      await _videoController.initialize();
      _chewieController = ChewieController(
        videoPlayerController: _videoController,
        autoPlay: true,
        looping: true,
        aspectRatio: 9 / 16,
        materialProgressColors: ChewieProgressColors(
          playedColor: AppColors.primary,
          handleColor: AppColors.primary,
          backgroundColor: AppColors.textMuted,
          bufferedColor: AppColors.primary40,
        ),
      );
      setState(() => _initialized = true);
    } catch (e) {
      setState(() => _hasError = true);
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reel = widget.reel;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_hasError || (reel.videoUrl == null || reel.videoUrl!.isEmpty))
            _buildThumbnailFallback()
          else if (_initialized && _chewieController != null)
            Chewie(controller: _chewieController!)
          else
            Container(color: AppColors.darkSurface),
          _buildOverlay(),
        ],
      ),
    );
  }

  Widget _buildThumbnailFallback() {
    final thumbnailUrl = widget.reel.thumbnailUrl;
    if (thumbnailUrl != null && thumbnailUrl.isNotEmpty) {
      return Image.network(
        thumbnailUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildSolidColor(),
      );
    }
    return _buildSolidColor();
  }

  Widget _buildSolidColor() {
    return Container(
      color: AppColors.darkSurface,
      child: const Center(
        child: Icon(Icons.video_library, size: 64, color: AppColors.textMuted)),
    );
  }

  Widget _buildOverlay() {
    final reel = widget.reel;

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.darkBg.withOpacity(0.8), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (reel.caption != null && reel.caption!.isNotEmpty)
                    Text(reel.caption!,
                        style: AppTextStyles.bodyLarge.copyWith(color: AppColors.white)),
                  if (reel.hashtags.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(
                        spacing: 4,
                        children: reel.hashtags.map((h) => Text(h,
                            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.white70))).toList(),
                      ),
                    ),
                ],
              ),
            ),
          ),
          _buildSideActions(),
        ],
      ),
    );
  }

  Widget _buildSideActions() {
    final reel = widget.reel;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingXL, horizontal: AppDimensions.paddingM),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildAction(Icons.favorite_border, '${reel.likes}', AppColors.white, reel.isLiked, widget.onLike),
          const SizedBox(height: AppDimensions.paddingM),
          _buildAction(Icons.comment_outlined, '${reel.commentCount}', AppColors.white, false, widget.onComment),
          const SizedBox(height: AppDimensions.paddingM),
          _buildAction(Icons.share_outlined, '${reel.shares}', AppColors.white, false, widget.onShare),
          const SizedBox(height: AppDimensions.paddingM),
          _buildAction(Icons.bookmark_border, '', AppColors.white, false, () {}),
          const SizedBox(height: AppDimensions.paddingL),
          AvatarWidget(
            imageUrl: reel.authorAvatarUrl,
            size: AppDimensions.avatarL,
            fallbackText: reel.authorName ?? '',
          ),
          const SizedBox(height: AppDimensions.paddingSM),
          Text('Follow',
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.white)),
        ],
      ),
    );
  }

  Widget _buildAction(IconData icon, String label, Color color, bool isActive, VoidCallback? onTap) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, color: isActive ? AppColors.error : color, size: AppDimensions.iconL),
          onPressed: onTap,
        ),
        if (label.isNotEmpty)
          Text(label, style: AppTextStyles.bodySmall.copyWith(color: color)),
      ],
    );
  }
}
