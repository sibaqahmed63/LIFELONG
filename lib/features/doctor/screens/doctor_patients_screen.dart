import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/doctor_portal_models.dart';
import '../../../providers/doctor_portal_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/lifelong_card.dart';
import '../../../shared/widgets/responsive_shell.dart';
import '../../../shared/widgets/status_pill.dart';

enum _PatientFilter { all, iotActive, needsReview, hasAllergy }

class DoctorPatientsScreen extends ConsumerStatefulWidget {
  final ValueChanged<PatientCaseRecord> onOpenCase;
  final ValueChanged<PatientCaseRecord>? onWritePrescription;

  const DoctorPatientsScreen({
    super.key,
    required this.onOpenCase,
    this.onWritePrescription,
  });

  @override
  ConsumerState<DoctorPatientsScreen> createState() =>
      _DoctorPatientsScreenState();
}

class _DoctorPatientsScreenState extends ConsumerState<DoctorPatientsScreen> {
  late final TextEditingController _searchController;
  _PatientFilter _activeFilter = _PatientFilter.all;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(doctorPortalProvider).patientSearchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _hasAllergy(PatientCaseRecord record) =>
      !record.allergies.toLowerCase().contains('none');

  bool _needsReview(PatientCaseRecord record) =>
      record.anomaliesCount > 0 || record.adherencePercent < 85;

  List<PatientCaseRecord> _applyFilter(List<PatientCaseRecord> cases) {
    switch (_activeFilter) {
      case _PatientFilter.iotActive:
        return cases.where((c) => c.isIoTShared).toList();
      case _PatientFilter.needsReview:
        return cases.where(_needsReview).toList();
      case _PatientFilter.hasAllergy:
        return cases.where(_hasAllergy).toList();
      case _PatientFilter.all:
        return cases;
    }
  }

  void _clearSearchAndFilters() {
    _searchController.clear();
    ref.read(doctorPortalProvider.notifier).setPatientSearchQuery('');
    setState(() => _activeFilter = _PatientFilter.all);
  }

  @override
  Widget build(BuildContext context) {
    final portal = ref.watch(doctorPortalProvider);
    final settings = portal.practiceSettings;
    final allCases = portal.cases;
    final visibleCases = _applyFilter(portal.filteredCases);

    final iotActiveCount = allCases.where((c) => c.isIoTShared).length;
    final reviewCount = allCases.where(_needsReview).length;
    final allergyCount = allCases.where(_hasAllergy).length;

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
                // Header
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Patient Registry',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    StatusPill(
                      label:
                      '${settings.connectedPatientCount} Active Synced',
                      icon: Icons.sensors_rounded,
                      variant: PillVariant.mint,
                      showDot: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Search patient cases, check allergy flags, and jump directly into SBAR reviews or digital prescriptions.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),

                // 3 KPI Summary Cards (Tap to filter)
                Row(
                  children: [
                    Expanded(
                      child: _RegistryKpiCard(
                        label: isNarrow ? 'Cases' : 'Loaded Cases',
                        value: '${allCases.length}',
                        icon: Icons.folder_shared_outlined,
                        accentColor: AppColors.primaryTeal,
                        tintBg: AppColors.softMint,
                        isSelected: _activeFilter == _PatientFilter.all,
                        onTap: () =>
                            setState(() => _activeFilter = _PatientFilter.all),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _RegistryKpiCard(
                        label: 'Live IoT',
                        value: '$iotActiveCount',
                        icon: Icons.monitor_heart_outlined,
                        accentColor: AppColors.successGreen,
                        tintBg: AppColors.successGreen.withValues(alpha: 0.12),
                        isSelected: _activeFilter == _PatientFilter.iotActive,
                        onTap: () => setState(
                              () => _activeFilter = _PatientFilter.iotActive,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _RegistryKpiCard(
                        label: isNarrow ? 'Review' : 'Needs Review',
                        value: '$reviewCount',
                        icon: Icons.priority_high_rounded,
                        accentColor: AppColors.warningAmber,
                        tintBg: AppColors.warningBg,
                        isSelected: _activeFilter == _PatientFilter.needsReview,
                        onTap: () => setState(
                              () => _activeFilter = _PatientFilter.needsReview,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Search Bar + Quick Filter Chips
                LifelongCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (value) => ref
                            .read(doctorPortalProvider.notifier)
                            .setPatientSearchQuery(value),
                        decoration: InputDecoration(
                          hintText:
                          'Search by name, Member ID (e.g., LL-84920), or condition...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.textSecondary,
                          ),
                          suffixIcon: portal.patientSearchQuery.isNotEmpty
                              ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              ref
                                  .read(doctorPortalProvider.notifier)
                                  .setPatientSearchQuery('');
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textMuted,
                            ),
                          )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _RegistryFilterChip(
                            label: 'All',
                            count: allCases.length,
                            isSelected: _activeFilter == _PatientFilter.all,
                            onTap: () => setState(
                                  () => _activeFilter = _PatientFilter.all,
                            ),
                          ),
                          _RegistryFilterChip(
                            label: 'Live IoT',
                            count: iotActiveCount,
                            isSelected:
                            _activeFilter == _PatientFilter.iotActive,
                            onTap: () => setState(
                                  () => _activeFilter = _PatientFilter.iotActive,
                            ),
                          ),
                          _RegistryFilterChip(
                            label: 'Needs Review',
                            count: reviewCount,
                            isSelected:
                            _activeFilter == _PatientFilter.needsReview,
                            onTap: () => setState(
                                  () => _activeFilter = _PatientFilter.needsReview,
                            ),
                          ),
                          _RegistryFilterChip(
                            label: 'Allergy Alert',
                            count: allergyCount,
                            isSelected:
                            _activeFilter == _PatientFilter.hasAllergy,
                            onTap: () => setState(
                                  () => _activeFilter = _PatientFilter.hasAllergy,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Results Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Clinical Roster',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontSize: 17),
                      ),
                    ),
                    StatusPill(
                      label: '${visibleCases.length} shown',
                      variant: PillVariant.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Patient Cards Grid / List
                if (visibleCases.isEmpty)
                  LifelongCard(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.person_search_outlined,
                          size: 36,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No matching patient records',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Try clearing your search query or switching registry filters.',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        LifelongButton(
                          label: 'Reset Filters',
                          variant: LifelongButtonVariant.outlined,
                          fullWidth: false,
                          compact: true,
                          onPressed: _clearSearchAndFilters,
                        ),
                      ],
                    ),
                  )
                else if (isWide)
                  _DesktopPatientsGrid(
                    records: visibleCases,
                    rxCountLookup: (caseId) =>
                    portal.prescriptionsForCase(caseId).length,
                    onOpenCase: widget.onOpenCase,
                    onWritePrescription: widget.onWritePrescription,
                  )
                else
                  Column(
                    children: visibleCases
                        .map(
                          (record) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _PatientRegistryCard(
                          record: record,
                          issuedRxCount:
                          portal.prescriptionsForCase(record.id).length,
                          onOpenCase: () => widget.onOpenCase(record),
                          onWritePrescription:
                          widget.onWritePrescription != null
                              ? () =>
                              widget.onWritePrescription!(record)
                              : null,
                        ),
                      ),
                    )
                        .toList(),
                  ),

                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppColors.softMint.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.mintBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppColors.primaryTeal,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Showing ${allCases.length} detailed clinical profiles out of ${settings.connectedPatientCount} synced clinic patients (full paginated registry loads in the backend phase).',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryTealDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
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

class _RegistryKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final Color tintBg;
  final bool isSelected;
  final VoidCallback onTap;

  const _RegistryKpiCard({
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

class _RegistryFilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _RegistryFilterChip({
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
      backgroundColor: AppColors.scaffoldBg,
      side: BorderSide(
        color: isSelected ? AppColors.primaryTeal : AppColors.borderLight,
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: isSelected ? AppColors.primaryTeal : AppColors.textSecondary,
      ),
    );
  }
}

class _DesktopPatientsGrid extends StatelessWidget {
  final List<PatientCaseRecord> records;
  final int Function(String caseId) rxCountLookup;
  final ValueChanged<PatientCaseRecord> onOpenCase;
  final ValueChanged<PatientCaseRecord>? onWritePrescription;

  const _DesktopPatientsGrid({
    required this.records,
    required this.rxCountLookup,
    required this.onOpenCase,
    this.onWritePrescription,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (int i = 0; i < records.length; i += 2) {
      final first = records[i];
      final second = (i + 1 < records.length) ? records[i + 1] : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _PatientRegistryCard(
                  record: first,
                  issuedRxCount: rxCountLookup(first.id),
                  onOpenCase: () => onOpenCase(first),
                  onWritePrescription: onWritePrescription != null
                      ? () => onWritePrescription!(first)
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: second != null
                    ? _PatientRegistryCard(
                  record: second,
                  issuedRxCount: rxCountLookup(second.id),
                  onOpenCase: () => onOpenCase(second),
                  onWritePrescription: onWritePrescription != null
                      ? () => onWritePrescription!(second)
                      : null,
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

class _PatientRegistryCard extends StatelessWidget {
  final PatientCaseRecord record;
  final int issuedRxCount;
  final VoidCallback onOpenCase;
  final VoidCallback? onWritePrescription;

  const _PatientRegistryCard({
    required this.record,
    required this.issuedRxCount,
    required this.onOpenCase,
    this.onWritePrescription,
  });

  @override
  Widget build(BuildContext context) {
    final hasAllergy = !record.allergies.toLowerCase().contains('none');
    final lowAdherence = record.adherencePercent < 85;

    return LifelongCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Identity Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: AppColors.softMint,
                child: Text(
                  record.initials,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryTeal,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${record.ageGenderLabel}  •  ID: ${record.memberId}  •  ${record.bloodType}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),

          // Primary Condition
          Text(
            record.primaryCondition,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 9),

          // Status & Safety Pills
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              StatusPill(
                label: record.isIoTShared ? 'Live IoT Active' : 'IoT Standby',
                icon: record.isIoTShared
                    ? Icons.sensors_rounded
                    : Icons.sensors_off_outlined,
                variant: record.isIoTShared
                    ? PillVariant.success
                    : PillVariant.neutral,
                showDot: record.isIoTShared,
              ),
              if (hasAllergy)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC2626).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 13,
                        color: Color(0xFFDC2626),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Allergy: ${record.allergies}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (record.anomaliesCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warningBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${record.anomaliesCount} Anomaly',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warningAmber,
                    ),
                  ),
                ),
              if (record.linkedPatientProfileId != null)
                const StatusPill(
                  label: 'App Synced',
                  icon: Icons.phonelink_ring_outlined,
                  variant: PillVariant.mint,
                ),
              if (issuedRxCount > 0)
                StatusPill(
                  label: '$issuedRxCount Rx Issued',
                  icon: Icons.verified_outlined,
                  variant: PillVariant.mint,
                ),
            ],
          ),
          const SizedBox(height: 11),

          // Vitals Summary Strip (2x2 on very narrow phones)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: LayoutBuilder(
              builder: (context, stripConstraints) {
                final hr = _VitalMiniCell(
                  label: 'HR',
                  value: '${record.restingHrBpm} bpm',
                  color: AppColors.primaryTeal,
                );
                final spo2 = _VitalMiniCell(
                  label: 'SpO₂',
                  value: '${record.avgSpo2Percent}%',
                  color: AppColors.successGreen,
                );
                final temp = _VitalMiniCell(
                  label: 'Temp',
                  value: '${record.bodyTempC.toStringAsFixed(1)}°C',
                  color: AppColors.primaryTealDark,
                );
                final adh = _VitalMiniCell(
                  label: 'Adh.',
                  value: '${record.adherencePercent}%',
                  color: lowAdherence
                      ? AppColors.warningAmber
                      : AppColors.successGreen,
                );

                if (stripConstraints.maxWidth < 300) {
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: hr),
                          Expanded(child: spo2),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(child: temp),
                          Expanded(child: adh),
                        ],
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: hr),
                    Expanded(child: spo2),
                    Expanded(child: temp),
                    Expanded(child: adh),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 9),

          // Sync timestamp & Docs count
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 13.5,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  record.lastSyncLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '${record.attachedDocuments.length} docs',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),

          // Action Buttons
          if (onWritePrescription != null)
            Row(
              children: [
                Expanded(
                  child: LifelongButton(
                    label: 'Write Rx',
                    leadingIcon: Icons.edit_note_rounded,
                    variant: LifelongButtonVariant.outlined,
                    compact: true,
                    onPressed: onWritePrescription,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LifelongButton(
                    label: 'Open Case',
                    trailingIcon: Icons.arrow_forward_rounded,
                    compact: true,
                    onPressed: onOpenCase,
                  ),
                ),
              ],
            )
          else
            LifelongButton(
              label: 'Open Patient Case',
              trailingIcon: Icons.arrow_forward_rounded,
              compact: true,
              onPressed: onOpenCase,
            ),
        ],
      ),
    );
  }
}

class _VitalMiniCell extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _VitalMiniCell({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}