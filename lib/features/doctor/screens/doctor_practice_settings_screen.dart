import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/doctor_portal_models.dart';
import '../../../providers/doctor_portal_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/lifelong_card.dart';
import '../../../shared/widgets/responsive_shell.dart';
import '../../../shared/widgets/status_pill.dart';

class DoctorPracticeSettingsScreen extends ConsumerWidget {
  final VoidCallback? onOpenPatients;
  final VoidCallback? onSwitchToPatient;
  final VoidCallback? onLogout;

  const DoctorPracticeSettingsScreen({
    super.key,
    this.onOpenPatients,
    this.onSwitchToPatient,
    this.onLogout,
  });

  String _doctorInitials(String fullName) {
    final cleaned = fullName.replaceFirst(RegExp(r'^Dr\.\s*'), '').trim();
    final parts =
    cleaned.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return cleaned.isNotEmpty ? cleaned[0].toUpperCase() : 'D';
  }

  Future<void> _openEditHoursSheet(
      BuildContext context,
      WidgetRef ref,
      DoctorPracticeSettings settings,
      ) async {
    final result =
    await showModalBottomSheet<({String days, String morning, String evening})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditHoursSheet(
        initialDays: settings.consultationDays,
        initialMorning: settings.morningHours,
        initialEvening: settings.eveningHours,
      ),
    );

    if (result == null || !context.mounted) return;
    ref.read(doctorPortalProvider.notifier).updatePracticeHours(
      consultationDays: result.days,
      morningHours: result.morning,
      eveningHours: result.evening,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text('Consultation hours updated.'),
      ),
    );
  }

  Future<void> _openEditFeeSheet(
      BuildContext context,
      WidgetRef ref,
      int currentFee,
      ) async {
    final newFee = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditFeeSheet(initialFee: currentFee),
    );

    if (newFee == null || !context.mounted) return;
    ref.read(doctorPortalProvider.notifier).updateConsultationFee(newFee);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text('Consultation fee updated to ₹$newFee.'),
      ),
    );
  }

  Future<void> _openAlertThresholdsSheet(
      BuildContext context,
      WidgetRef ref,
      IoTAlertThresholds currentThresholds,
      ) async {
    final updated = await showModalBottomSheet<IoTAlertThresholds>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AlertThresholdsSheet(initial: currentThresholds),
    );

    if (updated == null || !context.mounted) return;
    ref.read(doctorPortalProvider.notifier).updateAlertThresholds(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text('IoT telemetry alert thresholds saved.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portal = ref.watch(doctorPortalProvider);
    final settings = portal.practiceSettings;
    final thresholds = settings.alertThresholds;

    final profileCard = LifelongCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.softMint,
                child: Text(
                  _doctorInitials(settings.doctorName),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryTeal,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settings.doctorName,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${settings.specialty} • ${settings.clinicName}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.borderLight),
          const SizedBox(height: 12),
          const Text(
            'Verification Status',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              StatusPill(
                label: settings.isVerified
                    ? 'Verified Specialist Badge'
                    : 'Verification Pending',
                icon: settings.isVerified
                    ? Icons.verified_rounded
                    : Icons.hourglass_top_rounded,
                variant: settings.isVerified
                    ? PillVariant.success
                    : PillVariant.neutral,
              ),
              StatusPill(
                label: 'Reg No: ${settings.medicalRegNumber}',
                icon: Icons.badge_outlined,
                variant: PillVariant.neutral,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            settings.medicalCouncil,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );

    final hoursCard = LifelongCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 19,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Consultation Hours',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              LifelongButton(
                label: 'Edit',
                variant: LifelongButtonVariant.outlined,
                fullWidth: false,
                compact: true,
                onPressed: () => _openEditHoursSheet(context, ref, settings),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  settings.consultationDays,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.wb_sunny_outlined,
                      size: 15,
                      color: AppColors.primaryTeal,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        settings.morningHours,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.nights_stay_outlined,
                      size: 15,
                      color: AppColors.primaryTeal,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        settings.eveningHours.isEmpty
                            ? 'No evening clinic slot'
                            : settings.eveningHours,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final availabilityCard = LifelongCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.toggle_on_outlined,
                size: 20,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Availability Toggles',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppColors.primaryTeal,
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.softMint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.videocam_outlined,
                size: 18,
                color: AppColors.primaryTeal,
              ),
            ),
            title: const Text(
              'Telehealth Video Visits',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: const Text(
              'Allow patients to book remote video consults',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            value: settings.videoVisitsEnabled,
            onChanged: (val) =>
                ref.read(doctorPortalProvider.notifier).toggleVideoVisits(val),
          ),
          const Divider(height: 1, color: AppColors.borderLight),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppColors.primaryTeal,
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.softMint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.local_hospital_outlined,
                size: 18,
                color: AppColors.primaryTeal,
              ),
            ),
            title: const Text(
              'In-Clinic Visits',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Text(
              'Accept bookings at ${settings.clinicName}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            value: settings.inClinicVisitsEnabled,
            onChanged: (val) => ref
                .read(doctorPortalProvider.notifier)
                .toggleInClinicVisits(val),
          ),
        ],
      ),
    );

    final feeCard = LifelongCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.softMint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.currency_rupee_rounded,
              size: 20,
              color: AppColors.primaryTeal,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Consultation Fee Setting',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '₹${settings.consultationFeeInr} per visit',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryTealDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          LifelongButton(
            label: 'Edit Fee',
            variant: LifelongButtonVariant.outlined,
            fullWidth: false,
            compact: true,
            onPressed: () =>
                _openEditFeeSheet(context, ref, settings.consultationFeeInr),
          ),
        ],
      ),
    );

    final registryCard = LifelongCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onOpenPatients,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.groups_outlined,
                  size: 21,
                  color: AppColors.primaryTeal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connected Patient Registry',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${settings.connectedPatientCount} active synced patients • ${portal.cases.length} loaded cases',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onOpenPatients != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
            ],
          ),
        ),
      ),
    );

    final alertsCard = LifelongCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.monitor_heart_outlined,
                size: 19,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'IoT Telemetry Alerts Configuration',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusPill(
                label: thresholds.alertsEnabled ? 'Active' : 'Paused',
                variant: thresholds.alertsEnabled
                    ? PillVariant.success
                    : PillVariant.neutral,
                showDot: thresholds.alertsEnabled,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Alert threshold rules applied across connected ESP32 charts and patient case reviews.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, gridConstraints) {
              final hrLow = _ThresholdPreviewTile(
                label: 'Min HR',
                value: '${thresholds.minHeartRateBpm} bpm',
              );
              final hrHigh = _ThresholdPreviewTile(
                label: 'Max HR',
                value: '${thresholds.maxHeartRateBpm} bpm',
              );
              final spo2Low = _ThresholdPreviewTile(
                label: 'Min SpO₂',
                value: '${thresholds.minSpo2Percent}%',
              );
              final tempHigh = _ThresholdPreviewTile(
                label: 'Max Temp',
                value: '${thresholds.maxBodyTempC.toStringAsFixed(1)}°C',
              );

              if (gridConstraints.maxWidth < 400) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: hrLow),
                        const SizedBox(width: 8),
                        Expanded(child: hrHigh),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: spo2Low),
                        const SizedBox(width: 8),
                        Expanded(child: tempHigh),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: hrLow),
                  const SizedBox(width: 8),
                  Expanded(child: hrHigh),
                  const SizedBox(width: 8),
                  Expanded(child: spo2Low),
                  const SizedBox(width: 8),
                  Expanded(child: tempHigh),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          LifelongButton(
            label: 'Configure Alert Thresholds',
            leadingIcon: Icons.tune_rounded,
            variant: LifelongButtonVariant.outlined,
            compact: true,
            onPressed: () =>
                _openAlertThresholdsSheet(context, ref, thresholds),
          ),
        ],
      ),
    );

    final accountCard = (onSwitchToPatient == null && onLogout == null)
        ? null
        : LifelongCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account & Session',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (onSwitchToPatient != null) ...[
            LifelongButton(
              label: 'Switch to Patient Portal (Demo)',
              leadingIcon: Icons.swap_horiz_rounded,
              variant: LifelongButtonVariant.outlined,
              onPressed: onSwitchToPatient,
            ),
            if (onLogout != null) const SizedBox(height: 10),
          ],
          if (onLogout != null)
            LifelongButton(
              label: 'Sign Out',
              leadingIcon: Icons.logout_rounded,
              variant: LifelongButtonVariant.dangerOutlined,
              onPressed: onLogout,
            ),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ResponsiveContentContainer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Practice Settings',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage clinic hours, visit availability, fees, and ESP32 telemetry thresholds.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 11,
                        child: Column(
                          children: [
                            profileCard,
                            const SizedBox(height: 16),
                            hoursCard,
                            const SizedBox(height: 16),
                            availabilityCard,
                            const SizedBox(height: 16),
                            feeCard,
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 10,
                        child: Column(
                          children: [
                            registryCard,
                            const SizedBox(height: 16),
                            alertsCard,
                            if (accountCard != null) ...[
                              const SizedBox(height: 16),
                              accountCard,
                            ],
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      profileCard,
                      const SizedBox(height: 14),
                      hoursCard,
                      const SizedBox(height: 14),
                      availabilityCard,
                      const SizedBox(height: 14),
                      feeCard,
                      const SizedBox(height: 14),
                      registryCard,
                      const SizedBox(height: 14),
                      alertsCard,
                      if (accountCard != null) ...[
                        const SizedBox(height: 14),
                        accountCard,
                      ],
                    ],
                  ),
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ThresholdPreviewTile extends StatelessWidget {
  final String label;
  final String value;

  const _ThresholdPreviewTile({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryTealDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditHoursSheet extends StatefulWidget {
  final String initialDays;
  final String initialMorning;
  final String initialEvening;

  const _EditHoursSheet({
    required this.initialDays,
    required this.initialMorning,
    required this.initialEvening,
  });

  @override
  State<_EditHoursSheet> createState() => _EditHoursSheetState();
}

class _EditHoursSheetState extends State<_EditHoursSheet> {
  late final TextEditingController _daysController;
  late final TextEditingController _morningController;
  late final TextEditingController _eveningController;
  String? _error;

  static const _dayPresets = ['Mon – Fri', 'Mon – Sat', 'Tue – Sun', 'Daily'];

  @override
  void initState() {
    super.initState();
    _daysController = TextEditingController(text: widget.initialDays);
    _morningController = TextEditingController(text: widget.initialMorning);
    _eveningController = TextEditingController(text: widget.initialEvening);
  }

  @override
  void dispose() {
    _daysController.dispose();
    _morningController.dispose();
    _eveningController.dispose();
    super.dispose();
  }

  void _save() {
    final days = _daysController.text.trim();
    final morning = _morningController.text.trim();
    final evening = _eveningController.text.trim();

    if (days.isEmpty || morning.isEmpty) {
      setState(() => _error = 'Enter consultation days and morning hours.');
      return;
    }

    Navigator.of(context).pop((days: days, morning: morning, evening: evening));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Edit Consultation Hours',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontSize: 17),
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
                  if (_error != null) ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF991B1B),
                        ),
                      ),
                    ),
                  ],
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _dayPresets.map((preset) {
                      final selected = _daysController.text.trim() == preset;
                      return ChoiceChip(
                        label: Text(preset),
                        selected: selected,
                        onSelected: (_) => setState(() {
                          _daysController.text = preset;
                        }),
                        selectedColor: AppColors.softMint,
                        backgroundColor: AppColors.scaffoldBg,
                        side: BorderSide(
                          color: selected
                              ? AppColors.primaryTeal
                              : AppColors.borderLight,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? AppColors.primaryTeal
                              : AppColors.textSecondary,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _daysController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Consultation Days',
                      hintText: 'e.g., Mon – Fri',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _morningController,
                    decoration: const InputDecoration(
                      labelText: 'Morning Slot',
                      hintText: 'e.g., 09:00 AM – 01:00 PM',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _eveningController,
                    decoration: const InputDecoration(
                      labelText: 'Evening Slot (optional)',
                      hintText: 'e.g., 04:00 PM – 07:00 PM',
                    ),
                  ),
                  const SizedBox(height: 16),
                  LifelongButton(
                    label: 'Save Hours',
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditFeeSheet extends StatefulWidget {
  final int initialFee;

  const _EditFeeSheet({required this.initialFee});

  @override
  State<_EditFeeSheet> createState() => _EditFeeSheetState();
}

class _EditFeeSheetState extends State<_EditFeeSheet> {
  late final TextEditingController _feeController;
  String? _error;

  static const _feePresets = [500, 650, 800, 1000, 1200, 1500];

  @override
  void initState() {
    super.initState();
    _feeController = TextEditingController(text: '${widget.initialFee}');
  }

  @override
  void dispose() {
    _feeController.dispose();
    super.dispose();
  }

  void _save() {
    final parsed = int.tryParse(_feeController.text.trim());
    if (parsed == null || parsed < 100 || parsed > 10000) {
      setState(() => _error = 'Enter a valid fee between ₹100 and ₹10,000.');
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Consultation Fee Setting',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontSize: 17),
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
                  if (_error != null) ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF991B1B),
                        ),
                      ),
                    ),
                  ],
                  TextField(
                    controller: _feeController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Consultation Fee (INR)',
                      prefixText: '₹ ',
                      hintText: '800',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _feePresets.map((preset) {
                      final selected = _feeController.text.trim() == '$preset';
                      return ChoiceChip(
                        label: Text('₹$preset'),
                        selected: selected,
                        onSelected: (_) => setState(() {
                          _feeController.text = '$preset';
                          _error = null;
                        }),
                        selectedColor: AppColors.softMint,
                        backgroundColor: AppColors.scaffoldBg,
                        side: BorderSide(
                          color: selected
                              ? AppColors.primaryTeal
                              : AppColors.borderLight,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppColors.primaryTeal
                              : AppColors.textSecondary,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  LifelongButton(
                    label: 'Save Fee',
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertThresholdsSheet extends StatefulWidget {
  final IoTAlertThresholds initial;

  const _AlertThresholdsSheet({required this.initial});

  @override
  State<_AlertThresholdsSheet> createState() => _AlertThresholdsSheetState();
}

class _AlertThresholdsSheetState extends State<_AlertThresholdsSheet> {
  late bool _alertsEnabled;
  late int _minHr;
  late int _maxHr;
  late int _minSpo2;
  late double _maxTemp;

  @override
  void initState() {
    super.initState();
    _alertsEnabled = widget.initial.alertsEnabled;
    _minHr = widget.initial.minHeartRateBpm;
    _maxHr = widget.initial.maxHeartRateBpm;
    _minSpo2 = widget.initial.minSpo2Percent;
    _maxTemp = widget.initial.maxBodyTempC;
  }

  void _resetDefaults() {
    setState(() {
      _alertsEnabled = true;
      _minHr = 55;
      _maxHr = 110;
      _minSpo2 = 94;
      _maxTemp = 37.8;
    });
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 520, maxHeight: maxHeight),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'IoT Telemetry Alert Rules',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontSize: 17),
                      ),
                    ),
                    TextButton(
                      onPressed: _resetDefaults,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryTeal,
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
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
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primaryTeal,
                  title: const Text(
                    'Enable Anomaly Threshold Alerts',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: const Text(
                    'Shows dashed threshold guide on patient 7-day IoT charts',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  value: _alertsEnabled,
                  onChanged: (val) => setState(() => _alertsEnabled = val),
                ),
                const Divider(height: 16, color: AppColors.borderLight),
                _ThresholdSliderRow(
                  label: 'Minimum Resting Heart Rate',
                  valueLabel: '$_minHr bpm',
                  value: _minHr.toDouble(),
                  min: 40,
                  max: 70,
                  divisions: 30,
                  enabled: _alertsEnabled,
                  onChanged: (v) => setState(() => _minHr = v.round()),
                ),
                _ThresholdSliderRow(
                  label: 'Maximum Resting Heart Rate',
                  valueLabel: '$_maxHr bpm',
                  value: _maxHr.toDouble(),
                  min: 90,
                  max: 150,
                  divisions: 60,
                  enabled: _alertsEnabled,
                  onChanged: (v) => setState(() => _maxHr = v.round()),
                ),
                _ThresholdSliderRow(
                  label: 'Minimum SpO₂ Saturation',
                  valueLabel: '$_minSpo2%',
                  value: _minSpo2.toDouble(),
                  min: 88,
                  max: 97,
                  divisions: 9,
                  enabled: _alertsEnabled,
                  onChanged: (v) => setState(() => _minSpo2 = v.round()),
                ),
                _ThresholdSliderRow(
                  label: 'Maximum Body Temperature',
                  valueLabel: '${_maxTemp.toStringAsFixed(1)}°C',
                  value: _maxTemp,
                  min: 37.2,
                  max: 39.0,
                  divisions: 18,
                  enabled: _alertsEnabled,
                  onChanged: (v) =>
                      setState(() => _maxTemp = (v * 10).round() / 10),
                ),
                const SizedBox(height: 10),
                LifelongButton(
                  label: 'Save Threshold Rules',
                  onPressed: () {
                    Navigator.of(context).pop(
                      IoTAlertThresholds(
                        minHeartRateBpm: _minHr,
                        maxHeartRateBpm: _maxHr,
                        minSpo2Percent: _minSpo2,
                        maxBodyTempC: _maxTemp,
                        alertsEnabled: _alertsEnabled,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThresholdSliderRow extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final bool enabled;
  final ValueChanged<double> onChanged;

  const _ThresholdSliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: enabled
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                ),
              ),
            ),
            Text(
              valueLabel,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: enabled ? AppColors.primaryTeal : AppColors.textMuted,
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          activeColor: AppColors.primaryTeal,
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );
  }
}