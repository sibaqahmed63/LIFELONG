import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../models/doctor_portal_models.dart';
import '../../providers/doctor_portal_provider.dart';
import '../../providers/doctors_provider.dart';
import '../../shared/widgets/lifelong_button.dart';
import 'screens/doctor_patients_screen.dart';
import 'screens/doctor_practice_settings_screen.dart';
import 'screens/doctor_queue_screen.dart';
import 'screens/patient_case_sbar_screen.dart';
import 'screens/prescription_writer_screen.dart';
import 'screens/second_opinion_inbox_screen.dart';

class DoctorShell extends ConsumerStatefulWidget {
  final VoidCallback? onSwitchToPatient;
  final VoidCallback? onLogout;

  const DoctorShell({
    super.key,
    this.onSwitchToPatient,
    this.onLogout,
  });

  @override
  ConsumerState<DoctorShell> createState() => _DoctorShellState();
}

class _DoctorShellState extends ConsumerState<DoctorShell> {
  int _selectedIndex = 0;

  static const _navItems = [
    (
    label: 'Schedule',
    icon: Icons.calendar_today_outlined,
    selectedIcon: Icons.calendar_today_rounded,
    ),
    (
    label: 'Patients',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups_rounded,
    ),
    (
    label: '2nd Opinions',
    icon: Icons.mark_email_unread_outlined,
    selectedIcon: Icons.mark_email_unread_rounded,
    ),
    (
    label: 'Profile',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
    ),
  ];

  void _openCaseById(String caseId, {String? queueId}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PatientCaseSbarScreen(
          caseId: caseId,
          queueId: queueId,
          onWritePrescription: (record, linkedQueueId) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PrescriptionWriterScreen(
                  caseId: record.id,
                  queueId: linkedQueueId,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _handleOpenCase(ConsultationQueueItem item) {
    _openCaseById(item.caseId, queueId: item.id);
  }

  void _handleOpenCaseRecord(PatientCaseRecord record) {
    _openCaseById(record.id);
  }

  void _handleWritePrescriptionForRecord(PatientCaseRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PrescriptionWriterScreen(caseId: record.id),
      ),
    );
  }

  Widget _buildActiveBody() {
    switch (_selectedIndex) {
      case 0:
        return DoctorQueueScreen(onOpenCase: _handleOpenCase);
      case 1:
        return DoctorPatientsScreen(
          onOpenCase: _handleOpenCaseRecord,
          onWritePrescription: _handleWritePrescriptionForRecord,
        );
      case 2:
        return SecondOpinionInboxScreen(
          onOpenCase: _handleOpenCaseRecord,
        );
      default:
        return DoctorPracticeSettingsScreen(
          onOpenPatients: () => setState(() => _selectedIndex = 1),
          onSwitchToPatient: widget.onSwitchToPatient,
          onLogout: widget.onLogout,
        );
    }
  }

  Widget _buildNavIcon({
    required IconData icon,
    required int index,
    required int pendingCount,
  }) {
    final iconWidget = Icon(icon, size: 21);
    if (index != 2 || pendingCount <= 0) return iconWidget;
    return Badge.count(
      count: pendingCount,
      child: iconWidget,
    );
  }

  @override
  Widget build(BuildContext context) {
    final portal = ref.watch(doctorPortalProvider);
    final doctorsState = ref.watch(doctorsProvider);
    final pendingCount = doctorsState.pendingSecondOpinions.length;
    final body = _buildActiveBody();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;

        if (isWide) {
          return Scaffold(
            backgroundColor: AppColors.scaffoldBg,
            body: Row(
              children: [
                _DoctorSidebar(
                  doctorName: portal.practiceSettings.doctorName,
                  specialty: portal.practiceSettings.specialty,
                  selectedIndex: _selectedIndex,
                  pendingOpinionsCount: pendingCount,
                  navItems: _navItems,
                  onSelectTab: (idx) => setState(() => _selectedIndex = idx),
                  onSwitchToPatient: widget.onSwitchToPatient,
                  onLogout: widget.onLogout,
                ),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          appBar: AppBar(
            backgroundColor: AppColors.cardSurface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: AppColors.borderLight),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.softMint,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.medical_services_outlined,
                    size: 18,
                    color: AppColors.primaryTeal,
                  ),
                ),
                const SizedBox(width: 10),
                const Flexible(
                  child: Text(
                    'LIFELONG • Doctor',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              if (widget.onSwitchToPatient != null)
                IconButton(
                  tooltip: 'Switch to Patient Portal',
                  onPressed: widget.onSwitchToPatient,
                  icon: const Icon(
                    Icons.swap_horiz_rounded,
                    color: AppColors.primaryTeal,
                  ),
                ),
              if (widget.onLogout != null)
                IconButton(
                  tooltip: 'Sign Out',
                  onPressed: widget.onLogout,
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          body: body,
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.borderLight),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              backgroundColor: AppColors.cardSurface,
              indicatorColor: AppColors.softMint,
              onDestinationSelected: (idx) =>
                  setState(() => _selectedIndex = idx),
              destinations: List.generate(_navItems.length, (idx) {
                final item = _navItems[idx];
                return NavigationDestination(
                  icon: _buildNavIcon(
                    icon: item.icon,
                    index: idx,
                    pendingCount: pendingCount,
                  ),
                  selectedIcon: _buildNavIcon(
                    icon: item.selectedIcon,
                    index: idx,
                    pendingCount: pendingCount,
                  ),
                  label: item.label,
                );
              }),
            ),
          ),
        );
      },
    );
  }
}

class _DoctorSidebar extends StatelessWidget {
  final String doctorName;
  final String specialty;
  final int selectedIndex;
  final int pendingOpinionsCount;
  final List<({String label, IconData icon, IconData selectedIcon})> navItems;
  final ValueChanged<int> onSelectTab;
  final VoidCallback? onSwitchToPatient;
  final VoidCallback? onLogout;

  const _DoctorSidebar({
    required this.doctorName,
    required this.specialty,
    required this.selectedIndex,
    required this.pendingOpinionsCount,
    required this.navItems,
    required this.onSelectTab,
    this.onSwitchToPatient,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: AppColors.cardSurface,
        border: Border(
          right: BorderSide(color: AppColors.borderLight),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Brand Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.medical_services_outlined,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LIFELONG',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Doctor Portal',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryTeal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Nav Items
              ...List.generate(navItems.length, (idx) {
                final item = navItems[idx];
                final isSelected = selectedIndex == idx;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => onSelectTab(idx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.softMint
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.mintBorder
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? item.selectedIcon : item.icon,
                              size: 19,
                              color: isSelected
                                  ? AppColors.primaryTeal
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.label,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? AppColors.primaryTeal
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            if (idx == 2 && pendingOpinionsCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.warningBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '$pendingOpinionsCount',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.warningAmber,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),

              const Spacer(),
              const Divider(height: 20, color: AppColors.borderLight),

              // Provider Footer
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      specialty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              if (onSwitchToPatient != null) ...[
                const SizedBox(height: 12),
                LifelongButton(
                  label: 'Patient Portal',
                  leadingIcon: Icons.swap_horiz_rounded,
                  variant: LifelongButtonVariant.outlined,
                  compact: true,
                  onPressed: onSwitchToPatient,
                ),
              ],
              if (onLogout != null) ...[
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: onLogout,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    minimumSize: const Size(double.infinity, 38),
                    alignment: Alignment.centerLeft,
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 17),
                  label: const Text(
                    'Sign Out',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}