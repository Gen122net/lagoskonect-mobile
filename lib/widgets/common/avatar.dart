import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';

class AvatarWidget extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final String? fallbackText;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;

  const AvatarWidget({
    super.key,
    this.imageUrl,
    this.size = AppDimensions.avatarM,
    this.fallbackText,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = CircleAvatar(
      radius: size / 2 + borderWidth / 2,
      backgroundColor: AppColors.surface,
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: AppColors.primary40,
        backgroundImage: imageUrl != null && imageUrl!.isNotEmpty
            ? CachedNetworkImageProvider(
                imageUrl!,
                errorListener: (_) {},
              ) as ImageProvider<Object>?
            : null,
        child: (imageUrl == null || imageUrl!.isEmpty)
            ? (fallbackText != null && fallbackText!.isNotEmpty
                ? Center(
                    child: Text(
                      fallbackText![0].toUpperCase(),
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: size * 0.4,
                      ),
                    ),
                  )
                : null)
            : null,
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: avatar);
    }
    return avatar;
  }
}
