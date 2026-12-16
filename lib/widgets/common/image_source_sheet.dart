import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

/// Shows a "Take Photo / Choose from Gallery" bottom sheet and returns the
/// picked file, or null if the user cancelled or the pick failed.
Future<File?> pickImageFromSheet(
  BuildContext context, {
  int imageQuality = 85,
}) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: AppColors.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.borderRadiusLG)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
            title: const Text('Take Photo', style: AppTextStyles.bodyMedium),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
            title: const Text('Choose from Gallery', style: AppTextStyles.bodyMedium),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (source == null) return null;

  try {
    final picked = await ImagePicker().pickImage(source: source, imageQuality: imageQuality);
    return picked == null ? null : File(picked.path);
  } catch (_) {
    return null;
  }
}

/// Same idea for a video pick — always from the gallery, since a full camera
/// video-recording UI is a bigger feature than this needs right now.
Future<File?> pickVideoFromGallery(BuildContext context, {Duration? maxDuration}) async {
  try {
    final picked = await ImagePicker().pickVideo(source: ImageSource.gallery, maxDuration: maxDuration);
    return picked == null ? null : File(picked.path);
  } catch (_) {
    return null;
  }
}
