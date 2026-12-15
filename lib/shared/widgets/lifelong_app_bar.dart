import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class LifelongAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? centerWidget;
  final Widget? trailingAction;

  const LifelongAppBar({
    super.key,
    this.centerWidget,
    this.trailingAction,
  });

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.cardSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: AppColors.borderLight, height: 1),
      ),
      title: Row(
        children: [
          const Icon(
            Icons.health_and_safety_rounded,
            color: AppColors.primaryTeal,
            size: 26,
          ),
          const SizedBox(width: 6),
          const Text(
            'LIFELONG',
            style: TextStyle(
              color: AppColors.primaryTeal,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          if (centerWidget != null) ...[
            const SizedBox(width: 10),
            Expanded(child: centerWidget!),
          ] else
            const Spacer(),
          if (trailingAction != null) trailingAction!,
        ],
      ),
    );
  }
}