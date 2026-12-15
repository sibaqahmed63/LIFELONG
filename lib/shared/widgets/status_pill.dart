import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum PillVariant { mint, success, warning, danger, neutral }

class StatusPill extends StatelessWidget {
  final String label;
  final PillVariant variant;
  final IconData? icon;
  final bool showDot;

  const StatusPill({
    super.key,
    required this.label,
    this.variant = PillVariant.mint,
    this.icon,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (variant) {
      PillVariant.mint => (AppColors.softMint, AppColors.primaryTeal),
      PillVariant.success => (AppColors.successBg, AppColors.successGreen),
      PillVariant.warning => (AppColors.warningBg, AppColors.warningAmber),
      PillVariant.danger => (AppColors.dangerBg, AppColors.dangerRed),
      PillVariant.neutral => (AppColors.subtleSurface, AppColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}