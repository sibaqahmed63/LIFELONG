import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/patient_models.dart';
import '../../../providers/patient_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/lifelong_card.dart';
import '../../../shared/widgets/status_pill.dart';
import '../widgets/ppg_waveform_card.dart';

class IoTTelemetryView extends ConsumerStatefulWidget {
  const IoTTelemetryView({super.key});

  @override
  ConsumerState<IoTTelemetryView> createState() => _IoTTelemetryViewState();
}

class _IoTTelemetryViewState extends ConsumerState<IoTTelemetryView> {
  int _selectedRangeIndex = 0; // 0: 24 Hours, 1: 7 Days, 2: 30 Days

  static const _ranges = ['24 Hours', '7 Days', '30 Days'];

  static const List<List<double>> _hrTrendSeries = [
    [70, 68, 72, 71, 69, 75, 78, 76, 80, 74, 71, 69, 72, 70, 72],
    [73, 71, 74, 72, 70, 71, 72],
    [75, 74, 73, 72, 71, 72, 71, 72],
  ];

  static const List<List<String>> _xAxisLabels = [
    ['12 AM', '6 AM', '12 PM', '6 PM', 'Now'],
    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    ['Wk 1', 'Wk 2', 'Wk 3', 'Wk 4'],
  ];

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(patientDashboardProvider);
    final profile = dashboard.activeProfile;
    final vitals = dashboard.activeVitals;
    final nextDoctor = dashboard.activeAppointments.isNotEmpty
        ? dashboard.activeAppointments.first.doctorName
        : 'Dr. Sarah Jenkins';

    final postDoseMeds = dashboard.activeReminders
        .where((r) => r.triggersPostDoseCheck)
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;

        final deviceStrip = _DeviceHardwareStrip(
          profile: profile,
          vitals: vitals,
        );

        final waveformCard = PpgWaveformCard(
          heartRateBpm: vitals.heartRateBpm,
          isConnected: vitals.isDeviceConnected,
          motionSteady: vitals.motionSteady,
        );

        final vitalsRow = _VitalsMetricRow(vitals: vitals);

        final trendsCard = _HistoricalTrendsCard(
          ranges: _ranges,
          selectedIndex: _selectedRangeIndex,
          onSelectRange: (idx) => setState(() => _selectedRangeIndex = idx),
          series: _hrTrendSeries[_selectedRangeIndex],
          axisLabels: _xAxisLabels[_selectedRangeIndex],
        );

        final postDoseCard = _PostDoseRecoveryCard(
          postDoseMeds: postDoseMeds,
        );

        final actionButtons = _TelemetryExportActions(
          doctorName: nextDoctor,
          profileName: profile.name,
        );

        if (isWide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              deviceStrip,
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 11,
                    child: Column(
                      children: [
                        waveformCard,
                        const SizedBox(height: 14),
                        vitalsRow,
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    flex: 10,
                    child: Column(
                      children: [
                        trendsCard,
                        const SizedBox(height: 14),
                        postDoseCard,
                        const SizedBox(height: 14),
                        actionButtons,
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
            deviceStrip,
            const SizedBox(height: 14),
            waveformCard,
            const SizedBox(height: 14),
            vitalsRow,
            const SizedBox(height: 14),
            trendsCard,
            const SizedBox(height: 14),
            postDoseCard,
            const SizedBox(height: 14),
            actionButtons,
          ],
        );
      },
    );
  }
}

class _DeviceHardwareStrip extends StatelessWidget {
  final FamilyMemberProfile profile;
  final IoTVitalsSnapshot vitals;

  const _DeviceHardwareStrip({
    required this.profile,
    required this.vitals,
  });

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.softMint,
                child: Text(
                  profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'P',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryTeal,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${profile.name} (${profile.memberId})',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(
                label: vitals.isDeviceConnected
                    ? 'ESP32 BLE v5.0 • ${vitals.batteryPercent}%'
                    : 'ESP32 Offline',
                variant: vitals.isDeviceConnected
                    ? PillVariant.success
                    : PillVariant.neutral,
                showDot: true,
              ),
              const StatusPill(
                label: 'Sensor Kit v2.1',
                variant: PillVariant.mint,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VitalsMetricRow extends StatelessWidget {
  final IoTVitalsSnapshot vitals;

  const _VitalsMetricRow({required this.vitals});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TelemetryMetricCard(
            icon: Icons.favorite_border_rounded,
            label: 'Pulse Rate',
            value: '${vitals.heartRateBpm} bpm',
            subtitle: '${vitals.hrStatus} (Normal)',
            isWarning: vitals.hrStatus != 'Steady',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _TelemetryMetricCard(
            icon: Icons.air_rounded,
            label: 'Estimated SpO₂',
            value: '${vitals.spo2Percent}%',
            subtitle: '${vitals.spo2Status} (95–100%)',
            isWarning: vitals.spo2Status != 'Optimal',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _TelemetryMetricCard(
            icon: Icons.thermostat_rounded,
            label: 'Body Temp',
            value: '${vitals.bodyTempC.toStringAsFixed(1)}°C',
            subtitle: '${vitals.tempStatus} (MAX30205)',
            isWarning: vitals.tempStatus != 'Normal',
          ),
        ),
      ],
    );
  }
}

class _TelemetryMetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final bool isWarning;

  const _TelemetryMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.primaryTeal),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color:
              isWarning ? AppColors.warningAmber : AppColors.successGreen,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _HistoricalTrendsCard extends StatelessWidget {
  final List<String> ranges;
  final int selectedIndex;
  final ValueChanged<int> onSelectRange;
  final List<double> series;
  final List<String> axisLabels;

  const _HistoricalTrendsCard({
    required this.ranges,
    required this.selectedIndex,
    required this.onSelectRange,
    required this.series,
    required this.axisLabels,
  });

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Historical Trends & Alerts',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),

          // Timeframe Segmented Control
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.subtleSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: List.generate(ranges.length, (idx) {
                final selected = idx == selectedIndex;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onSelectRange(idx),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primaryTeal
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        ranges[idx],
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),

          // Trend Chart Canvas
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: _HeartRateTrendPainter(values: series),
            ),
          ),
          const SizedBox(height: 6),

          // X-Axis Time Labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: axisLabels
                .map(
                  (label) => Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
                .toList(),
          ),
          const SizedBox(height: 12),

          // Verified Anomaly Check Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  size: 16,
                  color: AppColors.primaryTeal,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Alerts Log: 0 anomalies flagged today (verified multi-reading check)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeartRateTrendPainter extends CustomPainter {
  final List<double> values;

  const _HeartRateTrendPainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    const minVal = 55.0;
    const maxVal = 100.0;

    // Safe resting zone band (60 - 85 bpm)
    final bandTop =
        size.height * (1 - ((85.0 - minVal) / (maxVal - minVal)));
    final bandBottom =
        size.height * (1 - ((60.0 - minVal) / (maxVal - minVal)));

    canvas.drawRect(
      Rect.fromLTRB(0, bandTop, size.width, bandBottom),
      Paint()..color = AppColors.softMint.withValues(alpha: 0.65),
    );

    // Grid lines
    final gridPaint = Paint()
      ..color = AppColors.borderLight
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, bandTop), Offset(size.width, bandTop), gridPaint);
    canvas.drawLine(
      Offset(0, bandBottom),
      Offset(size.width, bandBottom),
      gridPaint,
    );

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final normalized =
      ((values[i] - minVal) / (maxVal - minVal)).clamp(0.0, 1.0);
      final y = size.height * (1 - normalized);
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final midX = (points[i].dx + points[i + 1].dx) / 2;
      linePath.cubicTo(
        midX,
        points[i].dy,
        midX,
        points[i + 1].dy,
        points[i + 1].dx,
        points[i + 1].dy,
      );
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryTeal.withValues(alpha: 0.22),
            AppColors.primaryTeal.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.primaryTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HeartRateTrendPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}

class _PostDoseRecoveryCard extends StatelessWidget {
  final List<MedicineReminder> postDoseMeds;

  const _PostDoseRecoveryCard({required this.postDoseMeds});

  @override
  Widget build(BuildContext context) {
    final activeMed = postDoseMeds.isNotEmpty ? postDoseMeds.first : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.softMint.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.mintBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.medication_outlined,
              color: AppColors.primaryTeal,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Post-Dose Recovery Monitoring',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  activeMed != null
                      ? '${activeMed.medicineName} (${activeMed.dosage}) • ${activeMed.postDoseCheckNote ?? 'Scheduled at ${activeMed.scheduledTime}'}'
                      : 'No vital-linked medications active today.',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TelemetryExportActions extends StatelessWidget {
  final String doctorName;
  final String profileName;

  const _TelemetryExportActions({
    required this.doctorName,
    required this.profileName,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LifelongButton(
          label: 'Export 14-Day Health Report (PDF)',
          leadingIcon: Icons.picture_as_pdf_outlined,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: AppColors.primaryTeal,
                content: Text(
                  'Generated 14-day PPG & vitals report for $profileName.',
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        LifelongButton(
          label: 'Share Real-Time Vitals with $doctorName',
          variant: LifelongButtonVariant.outlined,
          leadingIcon: Icons.share_outlined,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: AppColors.primaryTeal,
                content: Text(
                  'Live telemetry stream linked to $doctorName\'s case brief.',
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}