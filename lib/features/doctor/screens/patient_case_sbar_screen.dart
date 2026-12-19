import 'dart:math' as math;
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

enum _IoTMetric { heartRate, spo2, temperature }

class PatientCaseSbarScreen extends ConsumerWidget {
  final String caseId;
  final String? queueId;
  final void Function(PatientCaseRecord record, String? queueId)?
  onWritePrescription;

  const PatientCaseSbarScreen({
    super.key,
    required this.caseId,
    this.queueId,
    this.onWritePrescription,
  });

  void _copySbarBrief(BuildContext context, PatientCaseRecord record) {
    final sbar = record.sbarBrief;
    final text = [
      'Patient Case: ${record.fullName} (${record.memberId})',
      'Demographics: ${record.ageGenderLabel} | Blood: ${record.bloodType} | Allergies: ${record.allergies}',
      'Situation: ${sbar.situation}',
      'Background: ${sbar.background}',
      'Assessment: ${sbar.assessment}',
      'Recommendation: ${sbar.recommendation}',
    ].join('\n');

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryTealDark,
        content: Text('Copied SBAR brief for ${record.fullName}.'),
      ),
    );
  }

  void _triggerWritePrescription(
      BuildContext context,
      PatientCaseRecord record,
      ) {
    final callback = onWritePrescription;
    if (callback != null) {
      callback(record, queueId);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text(
          'Prescription Writer connects in Phase 2 (File 2 of 2).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portal = ref.watch(doctorPortalProvider);
    final record = portal.caseById(caseId);
    final isMobile = MediaQuery.sizeOf(context).width < 820;

    if (record == null) {
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(
          backgroundColor: AppColors.cardSurface,
          surfaceTintColor: Colors.transparent,
          title: const Text('Patient Case'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: LifelongCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.person_search_outlined,
                    size: 36,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Patient case not found',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  LifelongButton(
                    label: 'Go Back',
                    fullWidth: false,
                    compact: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final issuedRxList = portal.prescriptionsForCase(record.id);
    final thresholds = portal.practiceSettings.alertThresholds;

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
        title: Text(
          'Patient Case',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: StatusPill(
                label:
                record.isIoTShared ? 'Shared IoT Active' : 'IoT Standby',
                variant: record.isIoTShared
                    ? PillVariant.success
                    : PillVariant.neutral,
                showDot: record.isIoTShared,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: ResponsiveContentContainer(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 820;

              final demographicsCard = _CaseDemographicsCard(record: record);
              final sbarCard = _SbarStandoutCard(
                record: record,
                onCopy: () => _copySbarBrief(context, record),
              );
              final chartCard = _SharedIoTChartCard(
                record: record,
                thresholds: thresholds,
              );
              final docsCard = _DocumentsAndHistoryCard(
                attachedDocuments: record.attachedDocuments,
                issuedPrescriptions: issuedRxList,
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 12,
                      child: Column(
                        children: [
                          demographicsCard,
                          const SizedBox(height: 16),
                          sbarCard,
                          const SizedBox(height: 16),
                          docsCard,
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      flex: 9,
                      child: Column(
                        children: [
                          chartCard,
                          const SizedBox(height: 16),
                          LifelongCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ready to Finalize Plan?',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Generate a signed digital Rx (${portal.practiceSettings.medicalRegNumber}) and push reminders directly to ${record.fullName}\'s app.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontSize: 12.5),
                                ),
                                const SizedBox(height: 14),
                                LifelongButton(
                                  label: 'Write Prescription & Care Plan',
                                  leadingIcon: Icons.edit_note_rounded,
                                  onPressed: () => _triggerWritePrescription(
                                    context,
                                    record,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  demographicsCard,
                  const SizedBox(height: 14),
                  sbarCard,
                  const SizedBox(height: 14),
                  chartCard,
                  const SizedBox(height: 14),
                  docsCard,
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: isMobile
          ? Container(
        decoration: const BoxDecoration(
          color: AppColors.cardSurface,
          border: Border(
            top: BorderSide(color: AppColors.borderLight),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: LifelongButton(
              label: 'Write Prescription & Care Plan',
              leadingIcon: Icons.edit_note_rounded,
              onPressed: () => _triggerWritePrescription(context, record),
            ),
          ),
        ),
      )
          : null,
    );
  }
}

class _CaseDemographicsCard extends StatelessWidget {
  final PatientCaseRecord record;

  const _CaseDemographicsCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final hasAllergy = !record.allergies.toLowerCase().contains('none');

    return LifelongCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: AppColors.softMint,
                child: Text(
                  record.initials,
                  style: const TextStyle(
                    fontSize: 15,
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
                      'Patient Case: ${record.displayHeader}',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      record.primaryCondition,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Critical Identity / Allergy / Emergency Badges
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill(
                label: record.ageGenderLabel,
                icon: Icons.person_outline_rounded,
                variant: PillVariant.neutral,
              ),
              _AccentInfoPill(
                icon: Icons.water_drop_outlined,
                label: 'Blood ${record.bloodType}',
                textColor: const Color(0xFFDC2626),
                bgColor: const Color(0xFFDC2626).withValues(alpha: 0.08),
              ),
              if (hasAllergy)
                _AccentInfoPill(
                  icon: Icons.warning_amber_rounded,
                  label: '${record.allergies} allergy',
                  textColor: const Color(0xFFDC2626),
                  bgColor: const Color(0xFFDC2626).withValues(alpha: 0.08),
                )
              else
                const StatusPill(
                  label: 'No known allergies',
                  icon: Icons.verified_user_outlined,
                  variant: PillVariant.success,
                ),
              StatusPill(
                label: 'Emergency: ${record.emergencyContact}',
                icon: Icons.emergency_outlined,
                variant: PillVariant.mint,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.borderLight),
          const SizedBox(height: 12),

          // Responsive Vitals Summary Tiles
          LayoutBuilder(
            builder: (context, constraints) {
              final hrTile = _QuickMetricTile(
                label: 'Resting HR',
                value: '${record.restingHrBpm} bpm',
                accent: AppColors.primaryTeal,
              );
              final spo2Tile = _QuickMetricTile(
                label: 'Avg SpO₂',
                value: '${record.avgSpo2Percent}%',
                accent: AppColors.successGreen,
              );
              final tempTile = _QuickMetricTile(
                label: 'Body Temp',
                value: '${record.bodyTempC.toStringAsFixed(1)}°C',
                accent: AppColors.primaryTealDark,
              );
              final adhTile = _QuickMetricTile(
                label: 'Adherence',
                value: '${record.adherencePercent}%',
                accent: record.adherencePercent >= 85
                    ? AppColors.successGreen
                    : AppColors.warningAmber,
              );

              if (constraints.maxWidth < 430) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: hrTile),
                        const SizedBox(width: 8),
                        Expanded(child: spo2Tile),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: tempTile),
                        const SizedBox(width: 8),
                        Expanded(child: adhTile),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: hrTile),
                  const SizedBox(width: 8),
                  Expanded(child: spo2Tile),
                  const SizedBox(width: 8),
                  Expanded(child: tempTile),
                  const SizedBox(width: 8),
                  Expanded(child: adhTile),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AccentInfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color textColor;
  final Color bgColor;

  const _AccentInfoPill({
    required this.icon,
    required this.label,
    required this.textColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: textColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _QuickMetricTile({
    required this.label,
    required this.value,
    required this.accent,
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
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _SbarStandoutCard extends StatelessWidget {
  final PatientCaseRecord record;
  final VoidCallback onCopy;

  const _SbarStandoutCard({
    required this.record,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final sbar = record.sbarBrief;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryTeal, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryTeal.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Standout Banner Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 13, 10, 13),
            decoration: const BoxDecoration(
              color: AppColors.primaryTeal,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'STANDOUT SECTION',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'AI Clinical SBAR Brief',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        sbar.generatedAt,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Copy SBAR brief',
                  onPressed: onCopy,
                  icon: const Icon(
                    Icons.copy_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ],
            ),
          ),

          // SBAR Body Rows
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SbarSectionRow(
                  letter: 'S',
                  title: 'Situation',
                  body: sbar.situation,
                  badgeBg: AppColors.softMint,
                  badgeColor: AppColors.primaryTealDark,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 11),
                  child: Divider(height: 1, color: AppColors.borderLight),
                ),
                _SbarSectionRow(
                  letter: 'B',
                  title: 'Background',
                  body: sbar.background,
                  badgeBg: AppColors.subtleSurface,
                  badgeColor: AppColors.textPrimary,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 11),
                  child: Divider(height: 1, color: AppColors.borderLight),
                ),
                _SbarSectionRow(
                  letter: 'A',
                  title: 'Assessment',
                  body: sbar.assessment,
                  badgeBg: AppColors.warningBg,
                  badgeColor: AppColors.warningAmber,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 11),
                  child: Divider(height: 1, color: AppColors.borderLight),
                ),
                _SbarSectionRow(
                  letter: 'R',
                  title: 'Recommendation',
                  body: sbar.recommendation,
                  badgeBg: AppColors.successGreen.withValues(alpha: 0.14),
                  badgeColor: AppColors.successGreen,
                ),

                if (sbar.citations.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBg,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Cited Evidence Sources',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: sbar.citations
                              .map(
                                (source) => StatusPill(
                              label: source,
                              icon: Icons.verified_outlined,
                              variant: PillVariant.mint,
                            ),
                          )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SbarSectionRow extends StatelessWidget {
  final String letter;
  final String title;
  final String body;
  final Color badgeBg;
  final Color badgeColor;

  const _SbarSectionRow({
    required this.letter,
    required this.title,
    required this.body,
    required this.badgeBg,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            letter,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: badgeColor,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                body,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.42,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SharedIoTChartCard extends StatefulWidget {
  final PatientCaseRecord record;
  final IoTAlertThresholds thresholds;

  const _SharedIoTChartCard({
    required this.record,
    required this.thresholds,
  });

  @override
  State<_SharedIoTChartCard> createState() => _SharedIoTChartCardState();
}

class _SharedIoTChartCardState extends State<_SharedIoTChartCard> {
  _IoTMetric _selectedMetric = _IoTMetric.heartRate;
  int _selectedDayIndex = 0;

  @override
  void initState() {
    super.initState();
    final len = widget.record.sevenDayTrend.length;
    _selectedDayIndex = len > 0 ? len - 1 : 0;
  }

  @override
  void didUpdateWidget(covariant _SharedIoTChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final len = widget.record.sevenDayTrend.length;
    if (_selectedDayIndex >= len) {
      _selectedDayIndex = len > 0 ? len - 1 : 0;
    }
  }

  Color get _accentColor => switch (_selectedMetric) {
    _IoTMetric.heartRate => AppColors.primaryTeal,
    _IoTMetric.spo2 => AppColors.successGreen,
    _IoTMetric.temperature => AppColors.warningAmber,
  };

  double get _thresholdValue => switch (_selectedMetric) {
    _IoTMetric.heartRate => widget.thresholds.maxHeartRateBpm.toDouble(),
    _IoTMetric.spo2 => widget.thresholds.minSpo2Percent.toDouble(),
    _IoTMetric.temperature => widget.thresholds.maxBodyTempC,
  };

  String get _thresholdLabel => switch (_selectedMetric) {
    _IoTMetric.heartRate =>
    'High HR alert ${widget.thresholds.maxHeartRateBpm} bpm',
    _IoTMetric.spo2 =>
    'Low SpO₂ alert ${widget.thresholds.minSpo2Percent}%',
    _IoTMetric.temperature =>
    'Fever alert ${widget.thresholds.maxBodyTempC.toStringAsFixed(1)}°C',
  };

  @override
  Widget build(BuildContext context) {
    final points = widget.record.sevenDayTrend;
    final hasPoints = points.isNotEmpty;
    final safeIdx =
    hasPoints ? _selectedDayIndex.clamp(0, points.length - 1) : 0;
    final activePoint = hasPoints ? points[safeIdx] : null;

    return LifelongCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.show_chart_rounded,
                size: 19,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shared 7-Day IoT',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      widget.record.lastSyncLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.record.anomaliesCount > 0)
                _AccentInfoPill(
                  icon: Icons.warning_amber_rounded,
                  label: '${widget.record.anomaliesCount} Flag',
                  textColor: AppColors.warningAmber,
                  bgColor: AppColors.warningBg,
                )
              else
                const StatusPill(
                  label: '0 Anomalies',
                  variant: PillVariant.success,
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Metric Switcher
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: [
                _MetricToggleButton(
                  label: 'HR (bpm)',
                  isSelected: _selectedMetric == _IoTMetric.heartRate,
                  onTap: () =>
                      setState(() => _selectedMetric = _IoTMetric.heartRate),
                ),
                _MetricToggleButton(
                  label: 'SpO₂ (%)',
                  isSelected: _selectedMetric == _IoTMetric.spo2,
                  onTap: () =>
                      setState(() => _selectedMetric = _IoTMetric.spo2),
                ),
                _MetricToggleButton(
                  label: 'Temp (°C)',
                  isSelected: _selectedMetric == _IoTMetric.temperature,
                  onTap: () =>
                      setState(() => _selectedMetric = _IoTMetric.temperature),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Chart Area
          if (!hasPoints)
            Container(
              height: 160,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Text(
                'No 7-day telemetry points uploaded yet.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else ...[
            Container(
              width: double.infinity,
              height: 196,
              padding: const EdgeInsets.fromLTRB(6, 10, 10, 6),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: CustomPaint(
                painter: _SevenDayIoTChartPainter(
                  points: points,
                  metric: _selectedMetric,
                  selectedIndex: safeIdx,
                  accentColor: _accentColor,
                  thresholdValue: _thresholdValue,
                  showThreshold: widget.thresholds.alertsEnabled,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Legend / Threshold Strip
            Wrap(
              spacing: 10,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 3,
                      decoration: BoxDecoration(
                        color: _accentColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _selectedMetric == _IoTMetric.heartRate
                          ? 'Daily Avg (shaded min–max)'
                          : 'Daily Average',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (widget.thresholds.alertsEnabled)
                  Text(
                    '--- $_thresholdLabel',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warningAmber,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Selectable Day Pills
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(points.length, (i) {
                  final p = points[i];
                  final isSelected = i == safeIdx;
                  final hasAnomaly = p.anomalyCount > 0;

                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _selectedDayIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _accentColor
                              : AppColors.cardSurface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? _accentColor
                                : (hasAnomaly
                                ? AppColors.warningAmber
                                : AppColors.borderLight),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              p.dayLabel,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                            if (hasAnomaly) ...[
                              const SizedBox(width: 4),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.warningAmber,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            if (activePoint != null) ...[
              const SizedBox(height: 10),
              _DayBreakdownRow(point: activePoint),
            ],
          ],
        ],
      ),
    );
  }
}

class _MetricToggleButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _MetricToggleButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.cardSurface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color:
              isSelected ? AppColors.primaryTeal : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _DayBreakdownRow extends StatelessWidget {
  final IoTSevenDayPoint point;

  const _DayBreakdownRow({required this.point});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.softMint.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.mintBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${point.dayLabel} Snapshot',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                point.anomalyCount > 0
                    ? '${point.anomalyCount} spike logged'
                    : (point.postDoseCheckPassed
                    ? 'Post-dose check passed'
                    : 'Pending check'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: point.anomalyCount > 0
                      ? AppColors.warningAmber
                      : AppColors.primaryTealDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'HR Avg ${point.avgHeartRateBpm} bpm (range ${point.minHeartRateBpm}–${point.maxHeartRateBpm})  •  SpO₂ ${point.avgSpo2Percent}%  •  Temp ${point.bodyTempC.toStringAsFixed(1)}°C',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SevenDayIoTChartPainter extends CustomPainter {
  final List<IoTSevenDayPoint> points;
  final _IoTMetric metric;
  final int selectedIndex;
  final Color accentColor;
  final double thresholdValue;
  final bool showThreshold;

  const _SevenDayIoTChartPainter({
    required this.points,
    required this.metric,
    required this.selectedIndex,
    required this.accentColor,
    required this.thresholdValue,
    required this.showThreshold,
  });

  double _avgValue(IoTSevenDayPoint p) => switch (metric) {
    _IoTMetric.heartRate => p.avgHeartRateBpm.toDouble(),
    _IoTMetric.spo2 => p.avgSpo2Percent.toDouble(),
    _IoTMetric.temperature => p.bodyTempC,
  };

  String _formatTick(double val) => switch (metric) {
    _IoTMetric.temperature => val.toStringAsFixed(1),
    _ => val.round().toString(),
  };

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const leftPad = 34.0;
    const rightPad = 10.0;
    const topPad = 10.0;
    const bottomPad = 24.0;

    final chartWidth = size.width - leftPad - rightPad;
    final chartHeight = size.height - topPad - bottomPad;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    double minVal;
    double maxVal;

    switch (metric) {
      case _IoTMetric.heartRate:
        minVal = points.map((p) => p.minHeartRateBpm.toDouble()).reduce(math.min);
        maxVal = points.map((p) => p.maxHeartRateBpm.toDouble()).reduce(math.max);
        minVal = (minVal - 6).floorToDouble();
        maxVal = (maxVal + 6).ceilToDouble();
        break;
      case _IoTMetric.spo2:
        minVal = points.map((p) => p.avgSpo2Percent.toDouble()).reduce(math.min);
        if (showThreshold) minVal = math.min(minVal, thresholdValue);
        minVal = (minVal - 2).clamp(80.0, 96.0);
        maxVal = 100.0;
        break;
      case _IoTMetric.temperature:
        minVal = points.map((p) => p.bodyTempC).reduce(math.min);
        maxVal = points.map((p) => p.bodyTempC).reduce(math.max);
        if (showThreshold) maxVal = math.max(maxVal, thresholdValue);
        minVal = minVal - 0.4;
        maxVal = maxVal + 0.4;
        break;
    }

    final range = (maxVal - minVal).abs() < 0.001 ? 1.0 : (maxVal - minVal);

    double xFor(int index) {
      if (points.length == 1) return leftPad + chartWidth / 2;
      return leftPad + (chartWidth * index / (points.length - 1));
    }

    double yFor(double value) {
      final norm = ((value - minVal) / range).clamp(0.0, 1.0);
      return topPad + chartHeight * (1 - norm);
    }

    // Horizontal grid lines + Y-axis labels
    final gridPaint = Paint()
      ..color = AppColors.borderLight
      ..strokeWidth = 1;

    const steps = 3;
    for (int i = 0; i <= steps; i++) {
      final tickVal = minVal + (range * i / steps);
      final y = yFor(tickVal);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartWidth, y),
        gridPaint,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: _formatTick(tickVal),
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(leftPad - tp.width - 6, y - tp.height / 2),
      );
    }

    // Dashed alert threshold line
    if (showThreshold &&
        thresholdValue >= minVal &&
        thresholdValue <= maxVal) {
      final ty = yFor(thresholdValue);
      final dashPaint = Paint()
        ..color = AppColors.warningAmber.withValues(alpha: 0.85)
        ..strokeWidth = 1.4;
      const dashWidth = 5.0;
      const dashGap = 4.0;
      double startX = leftPad;
      while (startX < leftPad + chartWidth) {
        final endX = math.min(startX + dashWidth, leftPad + chartWidth);
        canvas.drawLine(Offset(startX, ty), Offset(endX, ty), dashPaint);
        startX += dashWidth + dashGap;
      }
    }

    // Min-Max shaded band for Heart Rate
    if (metric == _IoTMetric.heartRate && points.length > 1) {
      final bandPath = Path();
      bandPath.moveTo(xFor(0), yFor(points[0].maxHeartRateBpm.toDouble()));
      for (int i = 1; i < points.length; i++) {
        bandPath.lineTo(xFor(i), yFor(points[i].maxHeartRateBpm.toDouble()));
      }
      for (int i = points.length - 1; i >= 0; i--) {
        bandPath.lineTo(xFor(i), yFor(points[i].minHeartRateBpm.toDouble()));
      }
      bandPath.close();
      canvas.drawPath(
        bandPath,
        Paint()..color = accentColor.withValues(alpha: 0.14),
      );
    }

    // Area fill under main line
    if (points.length > 1) {
      final fillPath = Path();
      fillPath.moveTo(xFor(0), topPad + chartHeight);
      for (int i = 0; i < points.length; i++) {
        fillPath.lineTo(xFor(i), yFor(_avgValue(points[i])));
      }
      fillPath.lineTo(xFor(points.length - 1), topPad + chartHeight);
      fillPath.close();

      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accentColor.withValues(alpha: metric == _IoTMetric.heartRate ? 0.12 : 0.24),
              accentColor.withValues(alpha: 0.01),
            ],
          ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight)),
      );
    }

    // Main trend line
    final linePath = Path();
    for (int i = 0; i < points.length; i++) {
      final x = xFor(i);
      final y = yFor(_avgValue(points[i]));
      if (i == 0) {
        linePath.moveTo(x, y);
      } else {
        linePath.lineTo(x, y);
      }
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = accentColor
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Selected vertical guide line
    final safeIdx = selectedIndex.clamp(0, points.length - 1);
    final selX = xFor(safeIdx);
    canvas.drawLine(
      Offset(selX, topPad),
      Offset(selX, topPad + chartHeight),
      Paint()
        ..color = accentColor.withValues(alpha: 0.28)
        ..strokeWidth = 1.2,
    );

    // Data points + X-axis day labels
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      final cx = xFor(i);
      final cy = yFor(_avgValue(p));
      final isSelected = i == safeIdx;
      final isAnomaly = p.anomalyCount > 0;
      final dotColor = isAnomaly ? AppColors.warningAmber : accentColor;

      if (isSelected || isAnomaly) {
        canvas.drawCircle(
          Offset(cx, cy),
          isSelected ? 7.5 : 6.0,
          Paint()..color = dotColor.withValues(alpha: 0.2),
        );
      }
      canvas.drawCircle(
        Offset(cx, cy),
        isSelected ? 4.4 : 3.2,
        Paint()..color = dotColor,
      );
      canvas.drawCircle(
        Offset(cx, cy),
        isSelected ? 2.0 : 1.3,
        Paint()..color = Colors.white,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: p.dayLabel,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(cx - tp.width / 2, topPad + chartHeight + 7),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SevenDayIoTChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.metric != metric ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.thresholdValue != thresholdValue ||
        oldDelegate.showThreshold != showThreshold;
  }
}

class _DocumentsAndHistoryCard extends StatelessWidget {
  final List<String> attachedDocuments;
  final List<IssuedDigitalPrescription> issuedPrescriptions;

  const _DocumentsAndHistoryCard({
    required this.attachedDocuments,
    required this.issuedPrescriptions,
  });

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.folder_outlined,
                size: 18,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Attached Records & Issued Rx',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusPill(
                label: '${attachedDocuments.length} docs',
                variant: PillVariant.neutral,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (attachedDocuments.isEmpty)
            const Text(
              'No attached reports linked to this patient case.',
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: attachedDocuments
                  .map(
                    (doc) => StatusPill(
                  label: doc,
                  icon: Icons.description_outlined,
                  variant: PillVariant.mint,
                ),
              )
                  .toList(),
            ),

          if (issuedPrescriptions.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppColors.borderLight),
            const SizedBox(height: 12),
            const Text(
              'Digital Prescriptions Issued This Session',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            ...issuedPrescriptions.map(
                  (rx) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text(
                          '${rx.issuedDate} • ${rx.medications.length} med(s)',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        StatusPill(
                          label: 'Signed (${rx.medicalRegNumber})',
                          icon: Icons.verified_outlined,
                          variant: PillVariant.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rx.medications
                          .map((m) => '${m.medicineName} ${m.dosage}'.trim())
                          .join(', '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (rx.followUpLabel.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Follow-up: ${rx.followUpLabel}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}