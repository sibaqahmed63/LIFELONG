import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/patient_provider.dart';
import '../../shared/widgets/lifelong_app_bar.dart';
import '../../shared/widgets/lifelong_button.dart';
import '../../shared/widgets/responsive_shell.dart';
import 'screens/patient_doctors_screen.dart';
import 'screens/patient_health_screen.dart';
import 'screens/patient_home_screen.dart';
import 'screens/patient_profile_screen.dart';

class PatientShell extends ConsumerStatefulWidget {
  const PatientShell({super.key});

  @override
  ConsumerState<PatientShell> createState() => _PatientShellState();
}

class _PatientShellState extends ConsumerState<PatientShell> {
  int _currentTabIndex = 0;
  int _healthSubTabIndex = 0; // 0: AI Assistant, 1: Prescriptions, 2: IoT Vitals

  static const _tabs = [
    NavTabItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    NavTabItem(
      label: 'Doctors',
      icon: Icons.medical_services_outlined,
      selectedIcon: Icons.medical_services_rounded,
    ),
    NavTabItem(
      label: 'Health',
      icon: Icons.favorite_border_rounded,
      selectedIcon: Icons.favorite_rounded,
    ),
    NavTabItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  void _openHealthSubTab(int subTab) {
    setState(() {
      _healthSubTabIndex = subTab;
      _currentTabIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(patientDashboardProvider);
    final activeProfile = dashboard.activeProfile;

    return ResponsiveShell(
      currentIndex: _currentTabIndex,
      onTabChanged: (index) => setState(() => _currentTabIndex = index),
      tabs: _tabs,
      appBar: LifelongAppBar(
        centerWidget: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.subtleSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: activeProfile.id,
              isExpanded: true,
              isDense: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              items: dashboard.familyProfiles.map((member) {
                return DropdownMenuItem<String>(
                  value: member.id,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: AppColors.softMint,
                        child: Text(
                          member.name.isNotEmpty
                              ? member.name[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryTeal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          member.displayLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (selectedId) {
                if (selectedId != null) {
                  ref
                      .read(patientDashboardProvider.notifier)
                      .selectProfile(selectedId);
                }
              },
            ),
          ),
        ),
        trailingAction: LifelongButton(
          label: MediaQuery.sizeOf(context).width < 430 ? 'Visit' : 'Book Visit',
          leadingIcon: Icons.add_rounded,
          fullWidth: false,
          compact: true,
          onPressed: () => setState(() => _currentTabIndex = 1),
        ),
      ),
      body: IndexedStack(
        index: _currentTabIndex,
        children: [
          PatientHomeScreen(
            onOpenDoctorsTab: () => setState(() => _currentTabIndex = 1),
            onOpenHealthSubTab: _openHealthSubTab,
          ),
          const PatientDoctorsScreen(),
          PatientHealthScreen(
            selectedSubTab: _healthSubTabIndex,
            onSubTabChanged: (subTab) =>
                setState(() => _healthSubTabIndex = subTab),
          ),
          const PatientProfileScreen(),
        ],
      ),
    );
  }
}