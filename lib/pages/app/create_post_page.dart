import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _contentController = TextEditingController();
  String _visibility = 'Public';
  String _category = 'Community';
  bool _isPosting = false;

  final _categories = const [
    'Community',
    'News',
    'Event',
    'Marketplace',
    'Jobs',
    'Opinion',
  ];

  final _visibilities = const ['Public', 'LGA Only', 'Followers'];

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (_contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Write something before posting'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isPosting = true);
    // TODO: wire to post API
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _isPosting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post published'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    final name = user?.displayName ?? 'You';
    final canPost = _contentController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Create Post', style: AppTextStyles.headlineSmall),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 10, bottom: 10),
            child: SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: (_isPosting || !canPost) ? null : _publish,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.primary40,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
                  ),
                ),
                child: _isPosting
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
                    : Text('Post', style: AppTextStyles.labelMedium.copyWith(color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.paddingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Author row
                    Row(
                      children: [
                        AvatarWidget(
                          imageUrl: user?.avatarUrl,
                          fallbackText: name,
                          size: 48,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _pillDropdown(
                                    value: _visibility,
                                    items: _visibilities,
                                    icon: Icons.public_rounded,
                                    onChanged: (v) => setState(() => _visibility = v),
                                  ),
                                  const SizedBox(width: 8),
                                  _pillDropdown(
                                    value: _category,
                                    items: _categories,
                                    icon: Icons.tag_rounded,
                                    onChanged: (v) => setState(() => _category = v),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    TextField(
                      controller: _contentController,
                      onChanged: (_) => setState(() {}),
                      maxLines: null,
                      minLines: 8,
                      style: AppTextStyles.bodyLarge.copyWith(height: 1.5),
                      decoration: InputDecoration(
                        hintText: "What's happening in your LGA?",
                        hintStyle: AppTextStyles.bodyLarge.copyWith(color: AppColors.textMuted),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Media preview placeholder
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
                        border: Border.all(color: AppColors.borderLight, style: BorderStyle.solid),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.image_outlined, size: 40, color: AppColors.textMuted),
                          const SizedBox(height: 8),
                          Text(
                            'Add photos or a video',
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () {
                              // TODO: image_picker when re-added
                            },
                            icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                            label: const Text('Choose media'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Location chip
                    InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_on_outlined, size: 18, color: AppColors.primary),
                            const SizedBox(width: 6),
                            Text('Add location', style: AppTextStyles.labelMedium),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom toolbar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.borderLight)),
                color: AppColors.bg,
              ),
              child: Row(
                children: [
                  _toolIcon(Icons.image_outlined, 'Photo', () {}),
                  _toolIcon(Icons.videocam_outlined, 'Video', () {}),
                  _toolIcon(Icons.poll_outlined, 'Poll', () {}),
                  _toolIcon(Icons.tag_rounded, 'Tag', () {}),
                  const Spacer(),
                  Text(
                    '${_contentController.text.length}/2000',
                    style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pillDropdown({
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String> onChanged,
  }) {
    return PopupMenuButton<String>(
      onSelected: onChanged,
      offset: const Offset(0, 36),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (_) => items
          .map((e) => PopupMenuItem(value: e, child: Text(e, style: AppTextStyles.bodyMedium)))
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary15,
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(value, style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  Widget _toolIcon(IconData icon, String tooltip, VoidCallback onTap) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, color: AppColors.primary),
    );
  }
}