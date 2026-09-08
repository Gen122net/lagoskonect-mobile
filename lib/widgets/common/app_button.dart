import 'package:flutter/material.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class AppButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final bool isLoading;
  final bool expand;
  final Color? backgroundColor;
  final Color? textColor;
  final double? height;
  final double? width;
  final double borderWidth;
  final Color? borderColor;
  final TextStyle? textStyle;
  final Widget? icon;

  const AppButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.isLoading = false,
    this.expand = true,
    this.backgroundColor,
    this.textColor,
    this.height,
    this.width,
    this.borderWidth = 0,
    this.borderColor,
    this.textStyle,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isOutlined = borderWidth > 0;
    final bg = isOutlined
        ? Colors.transparent
        : (backgroundColor ?? AppColors.primary);
    final fg = isOutlined
        ? (textColor ?? AppColors.primary)
        : (textColor ?? AppColors.white);

    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        padding: EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
        minimumSize: Size(width ?? (expand ? double.infinity : null), height ?? 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          side: isOutlined
              ? BorderSide(color: borderColor ?? bg, width: borderWidth)
              : BorderSide.none,
        ),
        elevation: isOutlined ? 0 : 2,
      ),
      child: isLoading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: fg,
              ),
            )
          : Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: expand ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                if (icon != null) ...[icon!, const SizedBox(width: 8)],
                Text(text, style: textStyle ?? AppTextStyles.labelLarge.copyWith(color: fg)),
              ],
            ),
    );

    return button;
  }
}
