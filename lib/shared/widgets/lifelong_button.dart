import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum LifelongButtonVariant { primary, outlined, whiteOnTeal, dangerOutlined }

class LifelongButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final LifelongButtonVariant variant;
  final IconData? trailingIcon;
  final IconData? leadingIcon;
  final bool fullWidth;
  final bool compact;

  const LifelongButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = LifelongButtonVariant.primary,
    this.trailingIcon,
    this.leadingIcon,
    this.fullWidth = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, borderColor) = switch (variant) {
      LifelongButtonVariant.primary => (
      AppColors.primaryTeal,
      Colors.white,
      Colors.transparent,
      ),
      LifelongButtonVariant.outlined => (
      AppColors.cardSurface,
      AppColors.primaryTeal,
      AppColors.primaryTeal,
      ),
      LifelongButtonVariant.whiteOnTeal => (
      Colors.white,
      AppColors.primaryTeal,
      Colors.transparent,
      ),
      LifelongButtonVariant.dangerOutlined => (
      AppColors.cardSurface,
      AppColors.dangerRed,
      AppColors.dangerRed.withValues(alpha: 0.4),
      ),
    };

    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 14 : 18,
          vertical: compact ? 10 : 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 17),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 13 : 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 6),
            Icon(trailingIcon, size: 17),
          ],
        ],
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}