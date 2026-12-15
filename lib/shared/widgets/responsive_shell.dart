import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class NavTabItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const NavTabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}

/// Shared adaptive navigation wrapper:
/// - Mobile (< 840px): Bottom NavigationBar
/// - Tablet/Web (>= 840px): Left NavigationRail
class ResponsiveShell extends StatelessWidget {
  final PreferredSizeWidget appBar;
  final int currentIndex;
  final ValueChanged<int> onTabChanged;
  final List<NavTabItem> tabs;
  final Widget body;

  const ResponsiveShell({
    super.key,
    required this.appBar,
    required this.currentIndex,
    required this.onTabChanged,
    required this.tabs,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 840;
    final isWideDesktop = width >= 1120;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: appBar,
      body: isDesktop
          ? Row(
        children: [
          NavigationRail(
            selectedIndex: currentIndex,
            onDestinationSelected: onTabChanged,
            extended: isWideDesktop,
            minExtendedWidth: 200,
            backgroundColor: AppColors.cardSurface,
            indicatorColor: AppColors.softMint,
            selectedIconTheme: const IconThemeData(
              color: AppColors.primaryTeal,
            ),
            unselectedIconTheme: const IconThemeData(
              color: AppColors.textSecondary,
            ),
            selectedLabelTextStyle: const TextStyle(
              color: AppColors.primaryTeal,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            unselectedLabelTextStyle: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            labelType: isWideDesktop
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            destinations: tabs
                .map(
                  (tab) => NavigationRailDestination(
                icon: Icon(tab.icon),
                selectedIcon: Icon(tab.selectedIcon),
                label: Text(tab.label),
              ),
            )
                .toList(),
          ),
          const VerticalDivider(
            width: 1,
            thickness: 1,
            color: AppColors.borderLight,
          ),
          Expanded(child: body),
        ],
      )
          : body,
      bottomNavigationBar: isDesktop
          ? null
          : Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.borderLight, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: onTabChanged,
          elevation: 0,
          height: 66,
          destinations: tabs
              .map(
                (tab) => NavigationDestination(
              icon: Icon(tab.icon, color: AppColors.textSecondary),
              selectedIcon: Icon(
                tab.selectedIcon,
                color: AppColors.primaryTeal,
              ),
              label: tab.label,
            ),
          )
              .toList(),
        ),
      ),
    );
  }
}

/// Keeps page content centered and well-proportioned on wide web monitors
class ResponsiveContentContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveContentContainer({
    super.key,
    required this.child,
    this.maxWidth = 1120,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}