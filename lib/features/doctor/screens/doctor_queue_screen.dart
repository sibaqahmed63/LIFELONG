import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/doctor_portal_models.dart';
import '../../../providers/doctor_portal_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/lifelong_card.dart';
import '../../../shared/widgets/responsive_shell.dart';
import '../../../shared/widgets/status_pill.dart';

enum _QueueFilter { all, remaining, completed }

class DoctorQueueScreen extends ConsumerStatefulWidget {
  final ValueChanged<ConsultationQueueItem> onOpenCase;

  const DoctorQueueScreen({
    super.key,
    required this.onOpenCase,
  });

  @override
  ConsumerState<DoctorQueueScreen> createState() => _DoctorQueueScreenState();
}

class _DoctorQueueScreenState extends ConsumerState<DoctorQueueScreen> {
  _QueueFilter _activeFilter = _QueueFilter.all;

  List<ConsultationQueueItem> _filteredQueue(
      List<ConsultationQueueItem> items,
      ) {
    switch (_activeFilter) {
      case _QueueFilter.remaining:
        return items.where((item) => !item.isCompleted).toList();
      case _QueueFilter.completed:
        return items.where((item) => item.isCompleted).toList();
      case _QueueFilter.all:
        return items;
    }
  }

  void _toggleCompleted(ConsultationQueueItem item) {
    final nextStatus = item.isCompleted
        ? ConsultationStatus.pending
        : ConsultationStatus.completed;

    ref
        .read(doctorPortalProvider.notifier)
        .updateConsultationStatus(item.id, nextStatus);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text(
          nextStatus == ConsultationStatus.completed
              ? 'Marked ${item.patientName}\'s consultation as Completed.'
              : 'Reopened ${item.patientName}\'s consultation.',
        ),
      ),
    );
  }

  void _handleJoinVideo(ConsultationQueueItem item) {
    if (item.status == ConsultationStatus.pending) {
      ref
          .read(doctorPortalProvider.notifier)
          .updateConsultationStatus(item.id, ConsultationStatus.inProgress);
    }

    final linkedCase = ref.read(doctorPortalProvider).caseById(item.caseId);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _VideoVisitPreviewSheet(
        item: item,
        linkedCase: linkedCase,
        onOpenCase: () {
          Navigator.of(sheetContext).pop();
          widget.onOpenCase(item);
        },
        onCompleteConsult: () {
          Navigator.of(sheetContext).pop();
          ref
              .read(doctorPortalProvider.notifier)
              .updateConsultationStatus(item.id, ConsultationStatus.completed);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppColors.primaryTeal,
              content: Text(
                'Completed telehealth visit with ${item.patientName}.',
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final portal = ref.watch(doctorPortalProvider);
    final settings = portal.practiceSettings;
    final visibleQueue = _filteredQueue(portal.queue);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ResponsiveContentContainer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;
            final isNarrow = constraints.maxWidth < 460;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Provider Summary Header
                LifelongCard(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.softMint,
                            child: Text(
                              'SJ',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryTeal,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  settings.doctorName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontSize: 17),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${settings.specialty} • ${settings.clinicName}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          StatusPill(
                            label: settings.medicalRegNumber,
                            icon: Icons.badge_outlined,
                            variant: PillVariant.neutral,
                          ),
                          if (settings.isVerified)
                            const StatusPill(
                              label: 'Verified Provider',
                              icon: Icons.verified_outlined,
                              variant: PillVariant.success,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Schedule Title
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Today\'s Schedule',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const StatusPill(
                      label: 'Mon, Dec 8, 2026',
                      icon: Icons.calendar_today_outlined,
                      variant: PillVariant.mint,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Prioritize synced ESP32 cases and review AI SBAR summaries before each consult.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),

                // 3 KPI Summary Cards (Tap to filter)
                Row(
                  children: [
                    Expanded(
                      child: _QueueKpiCard(
                        label: isNarrow ? 'Total' : 'Total Consults',
                        value: '${portal.totalConsults}',
                        icon: Icons.groups_outlined,
                        accentColor: AppColors.primaryTeal,
                        tintBg: AppColors.softMint,
                        isSelected: _activeFilter == _QueueFilter.all,
                        onTap: () =>
                            setState(() => _activeFilter = _QueueFilter.all),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QueueKpiCard(
                        label: 'Completed',
                        value: '${portal.completedConsults}',
                        icon: Icons.check_circle_outline_rounded,
                        accentColor: AppColors.successGreen,
                        tintBg: AppColors.successGreen.withValues(alpha: 0.12),
                        isSelected: _activeFilter == _QueueFilter.completed,
                        onTap: () => setState(
                              () => _activeFilter = _QueueFilter.completed,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QueueKpiCard(
                        label: 'Remaining',
                        value: '${portal.remainingConsults}',
                        icon: Icons.schedule_rounded,
                        accentColor: AppColors.warningAmber,
                        tintBg: AppColors.warningBg,
                        isSelected: _activeFilter == _QueueFilter.remaining,
                        onTap: () => setState(
                              () => _activeFilter = _QueueFilter.remaining,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Queue Header & Filter Chips
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Patient Queue',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontSize: 17),
                      ),
                    ),
                    StatusPill(
                      label: '${visibleQueue.length} shown',
                      variant: PillVariant.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _QueueFilterChip(
                      label: 'All',
                      count: portal.totalConsults,
                      isSelected: _activeFilter == _QueueFilter.all,
                      onTap: () =>
                          setState(() => _activeFilter = _QueueFilter.all),
                    ),
                    _QueueFilterChip(
                      label: 'Remaining',
                      count: portal.remainingConsults,
                      isSelected: _activeFilter == _QueueFilter.remaining,
                      onTap: () => setState(
                            () => _activeFilter = _QueueFilter.remaining,
                      ),
                    ),
                    _QueueFilterChip(
                      label: 'Completed',
                      count: portal.completedConsults,
                      isSelected: _activeFilter == _QueueFilter.completed,
                      onTap: () => setState(
                            () => _activeFilter = _QueueFilter.completed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Queue List / Grid
                if (visibleQueue.isEmpty)
                  LifelongCard(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.event_available_outlined,
                          size: 36,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No consultations in this filter',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Switch filters above to view all scheduled visits for today.',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else if (isWide)
                  _DesktopQueueGrid(
                    items: visibleQueue,
                    caseLookup: portal.caseById,
                    onOpenCase: widget.onOpenCase,
                    onJoinVideo: _handleJoinVideo,
                    onToggleComplete: _toggleCompleted,
                  )
                else
                  Column(
                    children: visibleQueue
                        .map(
                          (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _QueueCard(
                          item: item,
                          linkedCase: portal.caseById(item.caseId),
                          onOpenCase: () => widget.onOpenCase(item),
                          onJoinVideo: () => _handleJoinVideo(item),
                          onToggleComplete: () => _toggleCompleted(item),
                        ),
                      ),
                    )
                        .toList(),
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

class _QueueKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final Color tintBg;
  final bool isSelected;
  final VoidCallback onTap;

  const _QueueKpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.tintBg,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? accentColor : AppColors.borderLight,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: tintBg,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 17, color: accentColor),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QueueFilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _QueueFilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.softMint,
      backgroundColor: AppColors.cardSurface,
      side: BorderSide(
        color: isSelected ? AppColors.primaryTeal : AppColors.borderLight,
      ),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: isSelected ? AppColors.primaryTeal : AppColors.textSecondary,
      ),
    );
  }
}

class _DesktopQueueGrid extends StatelessWidget {
  final List<ConsultationQueueItem> items;
  final PatientCaseRecord? Function(String caseId) caseLookup;
  final ValueChanged<ConsultationQueueItem> onOpenCase;
  final ValueChanged<ConsultationQueueItem> onJoinVideo;
  final ValueChanged<ConsultationQueueItem> onToggleComplete;

  const _DesktopQueueGrid({
    required this.items,
    required this.caseLookup,
    required this.onOpenCase,
    required this.onJoinVideo,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (int i = 0; i < items.length; i += 2) {
      final first = items[i];
      final second = (i + 1 < items.length) ? items[i + 1] : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _QueueCard(
                  item: first,
                  linkedCase: caseLookup(first.caseId),
                  onOpenCase: () => onOpenCase(first),
                  onJoinVideo: () => onJoinVideo(first),
                  onToggleComplete: () => onToggleComplete(first),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: second != null
                    ? _QueueCard(
                  item: second,
                  linkedCase: caseLookup(second.caseId),
                  onOpenCase: () => onOpenCase(second),
                  onJoinVideo: () => onJoinVideo(second),
                  onToggleComplete: () => onToggleComplete(second),
                )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(children: rows);
  }
}

class _QueueCard extends StatelessWidget {
  final ConsultationQueueItem item;
  final PatientCaseRecord? linkedCase;
  final VoidCallback onOpenCase;
  final VoidCallback onJoinVideo;
  final VoidCallback onToggleComplete;

  const _QueueCard({
    required this.item,
    required this.linkedCase,
    required this.onOpenCase,
    required this.onJoinVideo,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    final statusPill = item.status == ConsultationStatus.completed
        ? const StatusPill(
      label: 'Completed',
      icon: Icons.check_circle_outline_rounded,
      variant: PillVariant.success,
    )
        : item.status == ConsultationStatus.inProgress
        ? const StatusPill(
      label: 'In Consult',
      variant: PillVariant.mint,
      showDot: true,
    )
        : Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Pending',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppColors.warningAmber,
        ),
      ),
    );

    return LifelongCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time + Visit Type + Status Row
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softMint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.timeSlot,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  StatusPill(
                    label: item.visitType,
                    icon: item.isVideoVisit
                        ? Icons.videocam_outlined
                        : Icons.local_hospital_outlined,
                    variant: PillVariant.neutral,
                  ),
                ],
              ),
              statusPill,
            ],
          ),
          const SizedBox(height: 12),

          // Patient Name & Demographics
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.patientName,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.ageGender}, ID: ${item.memberId}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: item.isCompleted
                    ? 'Mark as pending'
                    : 'Mark as completed',
                onPressed: onToggleComplete,
                icon: Icon(
                  item.isCompleted
                      ? Icons.replay_rounded
                      : Icons.task_alt_rounded,
                  size: 20,
                  color: item.isCompleted
                      ? AppColors.textMuted
                      : AppColors.primaryTeal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Reason
          Text(
            item.reason,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          // Telemetry / SBAR / Live Snapshot Badges
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (item.isIoTShared)
                StatusPill(
                  label: item.hasSbarSummary
                      ? 'IoT Telemetry Shared • SBAR Summary'
                      : 'IoT Telemetry Shared',
                  icon: Icons.monitor_heart_outlined,
                  variant: PillVariant.mint,
                )
              else
                const StatusPill(
                  label: 'No Live IoT Shared',
                  icon: Icons.sensors_off_outlined,
                  variant: PillVariant.neutral,
                ),
              if (linkedCase != null && linkedCase!.anomaliesCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warningBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 13,
                        color: AppColors.warningAmber,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${linkedCase!.anomaliesCount} Anomaly',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warningAmber,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          if (linkedCase != null && item.isIoTShared) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Text(
                'Resting HR ${linkedCase!.restingHrBpm} bpm  •  SpO₂ ${linkedCase!.avgSpo2Percent}%  •  Temp ${linkedCase!.bodyTempC.toStringAsFixed(1)}°C',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Action Buttons
          if (item.isVideoVisit && !item.isCompleted)
            Row(
              children: [
                Expanded(
                  child: LifelongButton(
                    label: 'Join Video',
                    leadingIcon: Icons.videocam_outlined,
                    compact: true,
                    onPressed: onJoinVideo,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LifelongButton(
                    label: 'Open Case',
                    variant: LifelongButtonVariant.outlined,
                    compact: true,
                    onPressed: onOpenCase,
                  ),
                ),
              ],
            )
          else
            LifelongButton(
              label: item.isCompleted
                  ? 'Review Patient Case'
                  : 'Open Patient Case',
              variant: item.isCompleted
                  ? LifelongButtonVariant.outlined
                  : LifelongButtonVariant.primary,
              trailingIcon: Icons.arrow_forward_rounded,
              compact: true,
              onPressed: onOpenCase,
            ),
        ],
      ),
    );
  }
}

class _VideoVisitPreviewSheet extends StatelessWidget {
  final ConsultationQueueItem item;
  final PatientCaseRecord? linkedCase;
  final VoidCallback onOpenCase;
  final VoidCallback onCompleteConsult;

  const _VideoVisitPreviewSheet({
    required this.item,
    required this.linkedCase,
    required this.onOpenCase,
    required this.onCompleteConsult,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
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
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.softMint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.videocam_rounded,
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
                            'Telehealth Video Room',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 17),
                          ),
                          Text(
                            '${item.patientName} (${item.ageGender}) • ${item.timeSlot}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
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

                // Mock Encrypted Video Stage
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 28,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTealDark,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        child: Text(
                          linkedCase?.initials ??
                              (item.patientName.isNotEmpty
                                  ? item.patientName[0].toUpperCase()
                                  : 'P'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${item.patientName} — Ready to Connect',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Encrypted WebRTC link activates in backend phase',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                if (linkedCase != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickVitalChip(
                          label: 'HR',
                          value: '${linkedCase!.restingHrBpm} bpm',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _QuickVitalChip(
                          label: 'SpO₂',
                          value: '${linkedCase!.avgSpo2Percent}%',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _QuickVitalChip(
                          label: 'Temp',
                          value: '${linkedCase!.bodyTempC.toStringAsFixed(1)}°C',
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 16),
                LifelongButton(
                  label: 'Open Patient Case & AI SBAR',
                  leadingIcon: Icons.analytics_outlined,
                  onPressed: onOpenCase,
                ),
                const SizedBox(height: 8),
                LifelongButton(
                  label: 'Mark Consultation Completed',
                  variant: LifelongButtonVariant.outlined,
                  leadingIcon: Icons.check_circle_outline_rounded,
                  onPressed: onCompleteConsult,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickVitalChip extends StatelessWidget {
  final String label;
  final String value;

  const _QuickVitalChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}