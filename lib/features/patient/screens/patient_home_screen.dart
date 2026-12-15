import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifelong/core/theme/app_colors.dart';
import 'package:lifelong/models/patient_models.dart';
import 'package:lifelong/providers/patient_provider.dart';
import 'package:lifelong/shared/widgets/lifelong_button.dart';
import 'package:lifelong/shared/widgets/lifelong_card.dart';
import 'package:lifelong/shared/widgets/responsive_shell.dart';
import 'package:lifelong/shared/widgets/status_pill.dart';

class PatientHomeScreen extends ConsumerWidget {
  final VoidCallback onOpenDoctorsTab;
  final ValueChanged<int> onOpenHealthSubTab; // 0: Records/AI, 1: Rx, 2: IoT

  const PatientHomeScreen({
    super.key,
    required this.onOpenDoctorsTab,
    required this.onOpenHealthSubTab,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(patientDashboardProvider);
    final profile = dashboard.activeProfile;
    final vitals = dashboard.activeVitals;
    final reminders = dashboard.activeReminders;
    final appointments = dashboard.activeAppointments;
    final prescriptions = dashboard.activePrescriptions;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ResponsiveContentContainer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;

            final headerSection = _GreetingHeader(profile: profile);
            final prescriptionsCard = _PrescriptionsSummaryCard(
              count: prescriptions.length,
              onUploadTap: () => onOpenHealthSubTab(1),
              onOpenTap: () => onOpenHealthSubTab(1),
            );
            final appointmentHero = _NextAppointmentHeroCard(
              appointments: appointments,
              onBookTap: onOpenDoctorsTab,
            );
            final iotCard = _IoTMonitoringSummaryCard(
              vitals: vitals,
              onDetailsTap: () => onOpenHealthSubTab(2),
            );
            final remindersCard = _MedicineRemindersCard(
              reminders: reminders,
              onToggleTaken: (id) => ref
                  .read(patientDashboardProvider.notifier)
                  .toggleMedicineTaken(id),
              onScheduleTap: () => onOpenHealthSubTab(1),
            );
            final aiCard = _AiAssistantBannerCard(
              onOpenAiTap: () => onOpenHealthSubTab(0),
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
                            appointmentHero,
                            const SizedBox(height: 16),
                            iotCard,
                            const SizedBox(height: 16),
                            aiCard,
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 10,
                        child: Column(
                          children: [
                            prescriptionsCard,
                            const SizedBox(height: 16),
                            remindersCard,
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
                prescriptionsCard,
                const SizedBox(height: 14),
                appointmentHero,
                const SizedBox(height: 14),
                iotCard,
                const SizedBox(height: 14),
                remindersCard,
                const SizedBox(height: 14),
                aiCard,
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  final FamilyMemberProfile profile;

  const _GreetingHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome, ${profile.name}',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Review upcoming care, daily medicines, and live vitals at a glance.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.subtleSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Text(
            '${profile.memberId}  •  Blood Type: ${profile.bloodType}  •  Allergies: ${profile.allergies}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _PrescriptionsSummaryCard extends StatelessWidget {
  final int count;
  final VoidCallback onUploadTap;
  final VoidCallback onOpenTap;

  const _PrescriptionsSummaryCard({
    required this.count,
    required this.onUploadTap,
    required this.onOpenTap,
  });

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompactCard = constraints.maxWidth < 390;

          final titleRow = Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColors.primaryTeal,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Prescriptions',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$count saved ${count == 1 ? 'prescription' : 'prescriptions'}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isCompactCard) ...[
                LifelongButton(
                  label: 'Upload',
                  variant: LifelongButtonVariant.outlined,
                  leadingIcon: Icons.upload_file_rounded,
                  fullWidth: false,
                  compact: true,
                  onPressed: onUploadTap,
                ),
                const SizedBox(width: 8),
                LifelongButton(
                  label: 'Open',
                  trailingIcon: Icons.chevron_right_rounded,
                  fullWidth: false,
                  compact: true,
                  onPressed: onOpenTap,
                ),
              ],
            ],
          );

          if (!isCompactCard) return titleRow;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleRow,
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: LifelongButton(
                      label: 'Upload',
                      variant: LifelongButtonVariant.outlined,
                      leadingIcon: Icons.upload_file_rounded,
                      compact: true,
                      onPressed: onUploadTap,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LifelongButton(
                      label: 'Open',
                      trailingIcon: Icons.chevron_right_rounded,
                      compact: true,
                      onPressed: onOpenTap,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NextAppointmentHeroCard extends StatelessWidget {
  final List<AppointmentItem> appointments;
  final VoidCallback onBookTap;

  const _NextAppointmentHeroCard({
    required this.appointments,
    required this.onBookTap,
  });

  @override
  Widget build(BuildContext context) {
    final nextApt = appointments.isNotEmpty ? appointments.first : null;

    return LifelongCard(
      isHeroTeal: true,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_today_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nextApt != null
                          ? 'Next visit with ${nextApt.doctorName}'
                          : 'No upcoming visits scheduled',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nextApt != null
                          ? '${nextApt.specialty} • ${nextApt.clinicName} • ${nextApt.dateLabel} at ${nextApt.timeSlot}'
                          : 'Book an in-person or video consultation with verified specialists.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: Colors.white,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  '${appointments.length} confirmed ${appointments.length == 1 ? 'appointment' : 'appointments'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          LifelongButton(
            label: 'Book Appointment',
            variant: LifelongButtonVariant.whiteOnTeal,
            trailingIcon: Icons.chevron_right_rounded,
            onPressed: onBookTap,
          ),
        ],
      ),
    );
  }
}

class _IoTMonitoringSummaryCard extends StatelessWidget {
  final IoTVitalsSnapshot vitals;
  final VoidCallback onDetailsTap;

  const _IoTMonitoringSummaryCard({
    required this.vitals,
    required this.onDetailsTap,
  });

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      onTap: onDetailsTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'IoT Health Monitoring',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    StatusPill(
                      label: vitals.isDeviceConnected
                          ? 'ESP32 Connected • ${vitals.batteryPercent}%'
                          : 'ESP32 Offline',
                      variant: vitals.isDeviceConnected
                          ? PillVariant.success
                          : PillVariant.neutral,
                      showDot: true,
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onDetailsTap,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryTeal,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                icon: const Text(
                  'Details',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                label: const Icon(Icons.chevron_right_rounded, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _VitalMiniTile(
                  icon: Icons.favorite_border_rounded,
                  title: 'Heart Rate',
                  value: '${vitals.heartRateBpm} bpm',
                  status: vitals.hrStatus,
                  isWarning: vitals.hrStatus != 'Steady',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _VitalMiniTile(
                  icon: Icons.air_rounded,
                  title: 'SpO₂ (Est.)',
                  value: '${vitals.spo2Percent}%',
                  status: vitals.spo2Status,
                  isWarning: vitals.spo2Status != 'Optimal',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _VitalMiniTile(
                  icon: Icons.thermostat_rounded,
                  title: 'Body Temp',
                  value: '${vitals.bodyTempC.toStringAsFixed(1)}°C',
                  status: vitals.tempStatus,
                  isWarning: vitals.tempStatus != 'Normal',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            vitals.isDeviceConnected
                ? 'Live 50 Hz PPG Pulse Wave Streaming • Tap for Live Telemetry'
                : 'Last synced readings shown • Tap to pair ESP32 sensor kit',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _VitalMiniTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String status;
  final bool isWarning;

  const _VitalMiniTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.status,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.primaryTeal),
              const SizedBox(width: 4),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color:
              isWarning ? AppColors.warningAmber : AppColors.successGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _MedicineRemindersCard extends StatelessWidget {
  final List<MedicineReminder> reminders;
  final ValueChanged<String> onToggleTaken;
  final VoidCallback onScheduleTap;

  const _MedicineRemindersCard({
    required this.reminders,
    required this.onToggleTaken,
    required this.onScheduleTap,
  });

  @override
  Widget build(BuildContext context) {
    final takenCount = reminders.where((r) => r.isTaken).length;

    return LifelongCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Medicine Reminders',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    StatusPill(
                      label: '$takenCount of ${reminders.length} taken today',
                      variant: PillVariant.neutral,
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onScheduleTap,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryTeal,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                icon: const Text(
                  'Schedule',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                label: const Icon(Icons.chevron_right_rounded, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (reminders.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No medicines scheduled for this profile today.'),
            )
          else
            ...reminders.map(
                  (rem) => InkWell(
                onTap: () => onToggleTaken(rem.id),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: rem.isTaken,
                          activeColor: AppColors.primaryTeal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          onChanged: (_) => onToggleTaken(rem.id),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${rem.medicineName} • ${rem.dosage}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: rem.isTaken
                                    ? AppColors.textMuted
                                    : AppColors.textPrimary,
                                decoration: rem.isTaken
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              rem.instruction,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (rem.postDoseCheckNote != null) ...[
                              const SizedBox(height: 6),
                              StatusPill(
                                label: rem.postDoseCheckNote!,
                                icon: Icons.monitor_heart_outlined,
                                variant: rem.isTaken
                                    ? PillVariant.mint
                                    : PillVariant.neutral,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        rem.scheduledTime,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: rem.isTaken
                              ? AppColors.textMuted
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AiAssistantBannerCard extends StatelessWidget {
  final VoidCallback onOpenAiTap;

  const _AiAssistantBannerCard({required this.onOpenAiTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.softMint.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.mintBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.smart_toy_outlined,
              color: AppColors.primaryTeal,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Health Assistant',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Ask questions about lab values, medicine timing, or symptoms.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          LifelongButton(
            label: 'Open AI',
            trailingIcon: Icons.chevron_right_rounded,
            fullWidth: false,
            compact: true,
            onPressed: onOpenAiTap,
          ),
        ],
      ),
    );
  }
}