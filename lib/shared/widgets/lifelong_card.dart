import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class LifelongCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool isHeroTeal;
  final VoidCallback? onTap;

  const LifelongCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.isHeroTeal = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: isHeroTeal ? AppColors.primaryTeal : AppColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: isHeroTeal
            ? null
            : Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isHeroTeal ? 0.08 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return container;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: container,
    );
  }
}