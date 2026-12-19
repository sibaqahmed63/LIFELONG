import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/patient_models.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/patient_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/lifelong_card.dart';
import '../../../shared/widgets/responsive_shell.dart';
import '../../../shared/widgets/status_pill.dart';

class PatientProfileScreen extends ConsumerWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(patientDashboardProvider);
    final auth = ref.watch(authProvider);
    final activeProfile = dashboard.activeProfile;
    final appointments = dashboard.activeAppointments;
    final vitals = dashboard.activeVitals;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ResponsiveContentContainer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;

            final headerSection = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile & Family Care',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage emergency medical IDs, linked family profiles, and clinical data sharing.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            );

            final medicalIdCard = _EmergencyMedicalIdCard(
              profile: activeProfile,
              accountEmail: auth.email,
            );

            final appointmentsCard = _UpcomingAppointmentsCard(
              appointments: appointments,
              onCancelAppointment: (id) => ref
                  .read(patientDashboardProvider.notifier)
                  .cancelAppointment(id),
            );

            final careNotificationsCard = _CareNotificationsCard(
              profileName: activeProfile.name,
              medicineRemindersEnabled: activeProfile.medicineRemindersEnabled,
              postDoseChecksEnabled: activeProfile.postDoseChecksEnabled,
              onMedicineRemindersChanged: (val) => ref
                  .read(patientDashboardProvider.notifier)
                  .updateNotificationPreferences(
                profileId: activeProfile.id,
                medicineRemindersEnabled: val,
              ),
              onPostDoseChecksChanged: (val) => ref
                  .read(patientDashboardProvider.notifier)
                  .updateNotificationPreferences(
                profileId: activeProfile.id,
                postDoseChecksEnabled: val,
              ),
            );

            final familyCard = _FamilyMembersCard(
              profiles: dashboard.familyProfiles,
              activeProfileId: activeProfile.id,
              onSelectProfile: (id) => ref
                  .read(patientDashboardProvider.notifier)
                  .selectProfile(id),
              onAddMemberTap: () => _showAddFamilyMemberSheet(context),
            );

            final deviceAndAccountCard = _HardwareAndAccountCard(
              vitals: vitals,
              accountEmail: auth.email,
              onSwitchToDoctor: () =>
                  ref.read(authProvider.notifier).switchDemoRole(),
              onSignOut: () => ref.read(authProvider.notifier).logout(),
            );

            if (isWide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  headerSection,
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 11,
                        child: Column(
                          children: [
                            medicalIdCard,
                            const SizedBox(height: 16),
                            appointmentsCard,
                            const SizedBox(height: 16),
                            careNotificationsCard,
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 10,
                        child: Column(
                          children: [
                            familyCard,
                            const SizedBox(height: 16),
                            deviceAndAccountCard,
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headerSection,
                const SizedBox(height: 16),
                medicalIdCard,
                const SizedBox(height: 14),
                familyCard,
                const SizedBox(height: 14),
                appointmentsCard,
                const SizedBox(height: 14),
                careNotificationsCard,
                const SizedBox(height: 14),
                deviceAndAccountCard,
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EmergencyMedicalIdCard extends StatelessWidget {
  final FamilyMemberProfile profile;
  final String accountEmail;

  const _EmergencyMedicalIdCard({
    required this.profile,
    required this.accountEmail,
  });

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      isHeroTeal: true,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Avatar, Name, Relationship & Verified Member ID
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                child: Text(
                  profile.name.isNotEmpty
                      ? profile.name[0].toUpperCase()
                      : 'P',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          profile.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            profile.relationship,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Medical ID: ${profile.memberId}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copy Medical ID',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: profile.memberId));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.primaryTealDark,
                      content: Text(
                        'Copied Medical ID ${profile.memberId} to clipboard.',
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.copy_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Clinical Critical Info Grid
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _MedicalIdField(
                        label: 'Blood Group',
                        value: profile.bloodType,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _MedicalIdField(
                        label: 'Documented Allergies',
                        value: profile.allergies,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.16),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.emergency_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Emergency Contact: ${profile.emergencyContact}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Consent & Primary Account Strip
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      profile.consentActive
                          ? 'Telehealth & IoT Consent Active'
                          : 'Consent Paused',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (accountEmail.isNotEmpty)
                Text(
                  accountEmail,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 11.5,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MedicalIdField extends StatelessWidget {
  final String label;
  final String value;

  const _MedicalIdField({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _FamilyMembersCard extends StatelessWidget {
  final List<FamilyMemberProfile> profiles;
  final String activeProfileId;
  final ValueChanged<String> onSelectProfile;
  final VoidCallback onAddMemberTap;

  const _FamilyMembersCard({
    required this.profiles,
    required this.activeProfileId,
    required this.onSelectProfile,
    required this.onAddMemberTap,
  });

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Family Health Profiles',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tap a profile to switch active records, vitals, and prescriptions.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              LifelongButton(
                label: 'Add Member',
                leadingIcon: Icons.person_add_alt_1_rounded,
                fullWidth: false,
                compact: true,
                onPressed: onAddMemberTap,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...profiles.map((member) {
            final isSelected = member.id == activeProfileId;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => onSelectProfile(member.id),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.softMint.withValues(alpha: 0.72)
                        : AppColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryTeal
                          : AppColors.borderLight,
                      width: isSelected ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: isSelected
                            ? AppColors.primaryTeal
                            : AppColors.softMint,
                        child: Text(
                          member.name.isNotEmpty
                              ? member.name[0].toUpperCase()
                              : 'U',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? Colors.white
                                : AppColors.primaryTeal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.displayLabel,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${member.memberId} • Blood: ${member.bloodType} • Allergies: ${member.allergies}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isSelected)
                        const StatusPill(
                          label: 'Active',
                          variant: PillVariant.success,
                          showDot: true,
                        )
                      else
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _UpcomingAppointmentsCard extends StatelessWidget {
  final List<AppointmentItem> appointments;
  final ValueChanged<String> onCancelAppointment;

  const _UpcomingAppointmentsCard({
    required this.appointments,
    required this.onCancelAppointment,
  });

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Scheduled Appointments',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusPill(
                label: '${appointments.length} booked',
                variant: PillVariant.neutral,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (appointments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No upcoming appointments for this profile.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            ...appointments.map((apt) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${apt.doctorName} • ${apt.specialty}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${apt.clinicName} • ${apt.dateLabel} at ${apt.timeSlot}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusPill(
                          label: apt.visitType,
                          variant: PillVariant.mint,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: StatusPill(
                            label: apt.shareIoTAndSbar
                                ? '14-Day IoT & SBAR Shared'
                                : 'Standard Visit',
                            icon: apt.shareIoTAndSbar
                                ? Icons.monitor_heart_outlined
                                : Icons.event_available_outlined,
                            variant: apt.shareIoTAndSbar
                                ? PillVariant.success
                                : PillVariant.neutral,
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () {
                            onCancelAppointment(apt.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Cancelled appointment with ${apt.doctorName}.',
                                ),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFDC2626),
                            padding:
                            const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _CareNotificationsCard extends StatelessWidget {
  final String profileName;
  final bool medicineRemindersEnabled;
  final bool postDoseChecksEnabled;
  final ValueChanged<bool> onMedicineRemindersChanged;
  final ValueChanged<bool> onPostDoseChecksChanged;

  const _CareNotificationsCard({
    required this.profileName,
    required this.medicineRemindersEnabled,
    required this.postDoseChecksEnabled,
    required this.onMedicineRemindersChanged,
    required this.onPostDoseChecksChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Care Notifications',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusPill(
                label: profileName,
                variant: PillVariant.mint,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _NotificationToggleRow(
            icon: Icons.medication_outlined,
            title: 'Medicine Reminders',
            subtitle: 'Alert at scheduled dose times for $profileName.',
            value: medicineRemindersEnabled,
            onChanged: onMedicineRemindersChanged,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppColors.borderLight),
          ),
          _NotificationToggleRow(
            icon: Icons.monitor_heart_outlined,
            title: 'Post-Dose Checks',
            subtitle: 'Prompt ESP32 vital check 60 mins after flagged doses.',
            value: postDoseChecksEnabled,
            onChanged: onPostDoseChecksChanged,
          ),
        ],
      ),
    );
  }
}

class _NotificationToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotificationToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.softMint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primaryTeal),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Switch(
          value: value,
          activeTrackColor: AppColors.primaryTeal,
          thumbColor: WidgetStateProperty.resolveWith<Color?>(
                (states) =>
            states.contains(WidgetState.selected) ? Colors.white : null,
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _HardwareAndAccountCard extends StatelessWidget {
  final IoTVitalsSnapshot vitals;
  final String accountEmail;
  final VoidCallback onSwitchToDoctor;
  final VoidCallback onSignOut;

  const _HardwareAndAccountCard({
    required this.vitals,
    required this.accountEmail,
    required this.onSwitchToDoctor,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Connected Hardware & Portal',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.bluetooth_connected_rounded,
                  color: AppColors.primaryTeal,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LIFELONG ESP32 Sensor Node',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'MAX30102 PPG + MAX30205 Temp • Battery ${vitals.batteryPercent}%',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusPill(
                  label: vitals.isDeviceConnected ? 'Paired' : 'Standby',
                  variant: vitals.isDeviceConnected
                      ? PillVariant.success
                      : PillVariant.neutral,
                  showDot: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LifelongButton(
            label: 'Switch to Doctor Portal (Demo)',
            variant: LifelongButtonVariant.outlined,
            leadingIcon: Icons.swap_horiz_rounded,
            onPressed: onSwitchToDoctor,
          ),
          const SizedBox(height: 10),
          LifelongButton(
            label: 'Sign Out',
            variant: LifelongButtonVariant.dangerOutlined,
            leadingIcon: Icons.logout_rounded,
            onPressed: onSignOut,
          ),
        ],
      ),
    );
  }
}

Future<void> _showAddFamilyMemberSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _AddFamilyMemberSheet(),
  );
}

class _AddFamilyMemberSheet extends ConsumerStatefulWidget {
  const _AddFamilyMemberSheet();

  @override
  ConsumerState<_AddFamilyMemberSheet> createState() =>
      _AddFamilyMemberSheetState();
}

class _AddFamilyMemberSheetState extends ConsumerState<_AddFamilyMemberSheet> {
  final _nameController = TextEditingController();
  final _allergiesController = TextEditingController(text: 'None reported');
  final _emergencyController =
  TextEditingController(text: 'Gaffh (+91 98260 11223)');
  String _relationship = 'Spouse';
  String _bloodType = 'O+';

  static const _relationships = [
    'Spouse',
    'Child',
    'Mother',
    'Father',
    'Sibling',
  ];

  static const _bloodTypes = [
    'O+',
    'O-',
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _allergiesController.dispose();
    _emergencyController.dispose();
    super.dispose();
  }

  void _saveMember() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the family member\'s name.')),
      );
      return;
    }

    final existingCount =
        ref.read(patientDashboardProvider).familyProfiles.length;
    final nowMillis = DateTime.now().millisecondsSinceEpoch;

    final newMember = FamilyMemberProfile(
      id: 'profile_$nowMillis',
      name: name,
      relationship: _relationship,
      memberId: 'LL-${84920 + existingCount}',
      bloodType: _bloodType,
      allergies: _allergiesController.text.trim().isEmpty
          ? 'None reported'
          : _allergiesController.text.trim(),
      emergencyContact: _emergencyController.text.trim().isEmpty
          ? 'Primary Account Holder'
          : _emergencyController.text.trim(),
      consentActive: true,
    );

    ref.read(patientDashboardProvider.notifier).addFamilyMember(newMember);

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text(
          'Added ${newMember.displayLabel} and switched active profile.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
          decoration: const BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Add Family Health Profile',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 18),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Creates an isolated Medical ID, prescription vault, and vitals stream.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                Text(
                  'Full Name',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'e.g., Aarav Sharma',
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Relationship',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _relationship,
                            items: _relationships
                                .map(
                                  (rel) => DropdownMenuItem(
                                value: rel,
                                child: Text(rel),
                              ),
                            )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _relationship = val);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Blood Type',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _bloodType,
                            items: _bloodTypes
                                .map(
                                  (bt) => DropdownMenuItem(
                                value: bt,
                                child: Text(bt),
                              ),
                            )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _bloodType = val);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Text(
                  'Known Allergies',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _allergiesController,
                  decoration: const InputDecoration(
                    hintText: 'e.g., Penicillin, Peanuts, or None reported',
                  ),
                ),
                const SizedBox(height: 12),

                Text(
                  'Emergency Contact',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _emergencyController,
                  decoration: const InputDecoration(
                    hintText: 'Name & Phone Number',
                  ),
                ),
                const SizedBox(height: 18),

                LifelongButton(
                  label: 'Create Profile & Switch',
                  trailingIcon: Icons.check_circle_outline_rounded,
                  onPressed: _saveMember,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}