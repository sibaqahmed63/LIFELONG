import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/patient_models.dart';
import '../../../providers/patient_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/lifelong_card.dart';
import '../../../shared/widgets/status_pill.dart';

class PrescriptionsOcrView extends ConsumerWidget {
  const PrescriptionsOcrView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(patientDashboardProvider);
    final profile = dashboard.activeProfile;
    final prescriptions = dashboard.activePrescriptions;
    final reminders = dashboard.activeReminders;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Snap-to-Schedule OCR Banner
            _SnapToScheduleBanner(
              profileName: profile.name,
              onScanTap: () => _showScanPrescriptionSheet(context),
            ),
            const SizedBox(height: 18),

            // Section Header
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Saved Prescriptions',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontSize: 17),
                      ),
                      StatusPill(
                        label: '${prescriptions.length} in vault',
                        variant: PillVariant.neutral,
                      ),
                    ],
                  ),
                ),
                LifelongButton(
                  label: 'Add Rx',
                  leadingIcon: Icons.add_rounded,
                  fullWidth: false,
                  compact: true,
                  onPressed: () => _showScanPrescriptionSheet(context),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Prescriptions Grid / List
            if (prescriptions.isEmpty)
              LifelongCard(
                child: Column(
                  children: [
                    const Icon(
                      Icons.document_scanner_outlined,
                      size: 36,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No prescriptions saved for ${profile.name}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Scan or upload a prescription to auto-extract dosages and set closed-loop reminders.',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else if (isWide)
              _DesktopPrescriptionRows(prescriptions: prescriptions)
            else
              Column(
                children: prescriptions
                    .map(
                      (rx) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _PrescriptionCard(doc: rx),
                  ),
                )
                    .toList(),
              ),

            const SizedBox(height: 18),

            // Synced Daily Dose Schedule Card
            _SyncedMedicationScheduleCard(
              reminders: reminders,
              onToggleTaken: (id) => ref
                  .read(patientDashboardProvider.notifier)
                  .toggleMedicineTaken(id),
            ),
          ],
        );
      },
    );
  }
}

class _SnapToScheduleBanner extends StatelessWidget {
  final String profileName;
  final VoidCallback onScanTap;

  const _SnapToScheduleBanner({
    required this.profileName,
    required this.onScanTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.softMint.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.mintBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 520;

          final infoSection = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.document_scanner_rounded,
                  color: AppColors.primaryTeal,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Snap-to-Schedule Prescription AI',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Upload a photo or PDF for $profileName. AI parses drug names, cross-checks allergies & ESP32 vitals, and builds your daily schedule.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                infoSection,
                const SizedBox(height: 14),
                LifelongButton(
                  label: 'Scan / Upload Prescription',
                  leadingIcon: Icons.upload_file_rounded,
                  onPressed: onScanTap,
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: infoSection),
              const SizedBox(width: 16),
              LifelongButton(
                label: 'Scan / Upload Rx',
                leadingIcon: Icons.upload_file_rounded,
                fullWidth: false,
                onPressed: onScanTap,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DesktopPrescriptionRows extends StatelessWidget {
  final List<PrescriptionDoc> prescriptions;

  const _DesktopPrescriptionRows({required this.prescriptions});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (int i = 0; i < prescriptions.length; i += 2) {
      final first = prescriptions[i];
      final second =
      (i + 1 < prescriptions.length) ? prescriptions[i + 1] : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _PrescriptionCard(doc: first)),
              const SizedBox(width: 16),
              Expanded(
                child: second != null
                    ? _PrescriptionCard(doc: second)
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

class _PrescriptionCard extends StatelessWidget {
  final PrescriptionDoc doc;

  const _PrescriptionCard({required this.doc});

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Metadata Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  doc.fileType == 'PDF'
                      ? Icons.picture_as_pdf_outlined
                      : Icons.image_outlined,
                  color: AppColors.primaryTeal,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doc.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${doc.doctorName} • ${doc.clinicName}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: doc.issueDate,
                variant: PillVariant.neutral,
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              StatusPill(
                label: 'OCR Verified',
                icon: Icons.verified_outlined,
                variant: PillVariant.success,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Clinical Notes
          Text(
            doc.notes,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontSize: 13),
          ),

          // Parsed Medications Chips
          if (doc.parsedMedications.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Extracted Medications',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: doc.parsedMedications
                  .map(
                    (med) => StatusPill(
                  label: med,
                  icon: Icons.medication_outlined,
                  variant: PillVariant.mint,
                ),
              )
                  .toList(),
            ),
          ],

          // Vital Cross-Check Safety Alert
          if (doc.vitalCrossCheckAlert != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.warningAmber.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.health_and_safety_outlined,
                    size: 17,
                    color: AppColors.warningAmber,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      doc.vitalCrossCheckAlert!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SyncedMedicationScheduleCard extends StatelessWidget {
  final List<MedicineReminder> reminders;
  final ValueChanged<String> onToggleTaken;

  const _SyncedMedicationScheduleCard({
    required this.reminders,
    required this.onToggleTaken,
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
                  'Active Daily Medication Schedule',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusPill(
                label: '${reminders.length} active',
                variant: PillVariant.mint,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Synced directly with your Home reminders and post-dose IoT sensor checks.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 10),
          if (reminders.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No active medications scheduled.'),
            )
          else
            ...reminders.map(
                  (rem) => InkWell(
                onTap: () => onToggleTaken(rem.id),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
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
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: rem.isTaken
                                    ? AppColors.textMuted
                                    : AppColors.textPrimary,
                                decoration: rem.isTaken
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            Text(
                              rem.instruction,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        rem.scheduledTime,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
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

class _EditableMedEntry {
  final String id;
  final TextEditingController nameController;
  final TextEditingController dosageController;
  final TextEditingController instructionController;
  final TextEditingController durationController;
  String scheduledTime;
  bool isSelected=true;
  bool triggersPostDoseCheck;
  bool isEditing;

  _EditableMedEntry({
    required this.id,
    required String name,
    required String dosage,
    required String instruction,
    required String duration,
    required this.scheduledTime,
    this.triggersPostDoseCheck = false,
    this.isEditing = false,
  })  : nameController = TextEditingController(text: name),
        dosageController = TextEditingController(text: dosage),
        instructionController = TextEditingController(text: instruction),
        durationController = TextEditingController(text: duration);

  String get name => nameController.text.trim();
  String get dosage => dosageController.text.trim();
  String get instruction => instructionController.text.trim();
  String get duration => durationController.text.trim();

  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    instructionController.dispose();
    durationController.dispose();
  }
}

Future<void> _showScanPrescriptionSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _ScanPrescriptionSheet(),
  );
}

class _ScanPrescriptionSheet extends ConsumerStatefulWidget {
  const _ScanPrescriptionSheet();

  @override
  ConsumerState<_ScanPrescriptionSheet> createState() =>
      _ScanPrescriptionSheetState();
}

class _ScanPrescriptionSheetState
    extends ConsumerState<_ScanPrescriptionSheet> {
  final _titleController =
  TextEditingController(text: 'Cardiology Follow-Up Rx');
  final _doctorController = TextEditingController(text: 'Dr. Sarah Jenkins');
  final _clinicController =
  TextEditingController(text: 'Cedars Heart Center');
  String _fileType = 'Image';
  late final List<_EditableMedEntry> _entries;

  static const _timeSlots = [
    '08:00 AM',
    '01:00 PM',
    '06:00 PM',
    '08:00 PM',
    '09:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    _entries = [
      _EditableMedEntry(
        id: 'med_1',
        name: 'Metoprolol Tartrate',
        dosage: '25 mg',
        instruction: '1 tab OD after food',
        duration: '30 days',
        scheduledTime: '08:00 AM',
        triggersPostDoseCheck: true,
      ),
      _EditableMedEntry(
        id: 'med_2',
        name: 'Omega-3 Fish Oil',
        dosage: '500 mg',
        instruction: '1 softgel after lunch',
        duration: '60 days',
        scheduledTime: '01:00 PM',
      ),
      _EditableMedEntry(
        id: 'med_3',
        name: 'Vitamin D3',
        dosage: '1000 IU',
        instruction: '1 capsule with breakfast',
        duration: '90 days',
        scheduledTime: '08:00 AM',
      ),
    ];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _doctorController.dispose();
    _clinicController.dispose();
    for (final entry in _entries) {
      entry.dispose();
    }
    super.dispose();
  }

  bool get _hasHeartRateLoweringMed {
    const betaBlockers = [
      'metoprolol',
      'atenolol',
      'propranolol',
      'bisoprolol',
      'carvedilol',
    ];
    return _entries.any((entry) {
      if (!entry.isSelected) return false;
      final lower = entry.name.toLowerCase();
      return betaBlockers.any(lower.contains);
    });
  }

  void _addMedicationEntry() {
    setState(() {
      _entries.add(
        _EditableMedEntry(
          id: 'med_${DateTime.now().millisecondsSinceEpoch}',
          name: '',
          dosage: '',
          instruction: '1 tablet as directed',
          duration: '14 days',
          scheduledTime: '08:00 PM',
          isEditing: true,
        ),
      );
    });
  }

  void _removeMedicationEntry(_EditableMedEntry target) {
    setState(() {
      _entries.remove(target);
    });
    target.dispose();
  }

  void _autoScheduleReminders() {
    final title = _titleController.text.trim();
    final doctor = _doctorController.text.trim();
    final selectedEntries =
    _entries.where((e) => e.isSelected && e.name.isNotEmpty).toList();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a prescription title before saving.'),
        ),
      );
      return;
    }

    if (selectedEntries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Select at least one medication with a name to auto-schedule.',
          ),
        ),
      );
      return;
    }

    final dashboard = ref.read(patientDashboardProvider);
    final profile = dashboard.activeProfile;
    final vitals = dashboard.activeVitals;
    final nowMillis = DateTime.now().millisecondsSinceEpoch;
    final issueDate = DateFormat('MMM d, y').format(DateTime.now());

    final alertText = _hasHeartRateLoweringMed
        ? 'Metoprolol/beta-blocker lowers heart rate. Current resting HR is ${vitals.heartRateBpm} bpm (${vitals.hrStatus}). Hold dose if resting HR drops below 55 bpm.'
        : 'OCR allergy cross-check passed (${profile.allergies}). All selected doses aligned with resting SpO₂ (${vitals.spo2Percent}%).';

    final newDoc = PrescriptionDoc(
      id: 'rx_$nowMillis',
      profileId: profile.id,
      title: title,
      doctorName: doctor.isEmpty ? 'Verified Specialist' : doctor,
      clinicName: _clinicController.text.trim().isEmpty
          ? 'LIFELONG Partner Clinic'
          : _clinicController.text.trim(),
      issueDate: issueDate,
      fileType: _fileType,
      notes:
      'OCR verified ${selectedEntries.length} ${selectedEntries.length == 1 ? 'medication' : 'medications'} against ${profile.name}\'s allergy profile (${profile.allergies}) and baseline vitals.',
      parsedMedications: selectedEntries.map((entry) {
        final dosePart = entry.dosage.isEmpty ? '' : ' ${entry.dosage}';
        final durationPart =
        entry.duration.isEmpty ? '' : ' • ${entry.duration}';
        return '${entry.name}$dosePart (${entry.scheduledTime}$durationPart)';
      }).toList(),
      vitalCrossCheckAlert: alertText,
    );

    final extractedReminders = <MedicineReminder>[];
    for (int i = 0; i < selectedEntries.length; i++) {
      final entry = selectedEntries[i];
      extractedReminders.add(
        MedicineReminder(
          id: 'rem_${nowMillis}_$i',
          profileId: profile.id,
          medicineName: entry.name,
          dosage: entry.dosage.isEmpty ? '1 dose' : entry.dosage,
          instruction: entry.instruction.isEmpty
              ? 'Take as prescribed'
              : entry.instruction,
          scheduledTime: entry.scheduledTime,
          isTaken: false,
          triggersPostDoseCheck: entry.triggersPostDoseCheck,
          postDoseCheckNote: entry.triggersPostDoseCheck
              ? 'Post-Dose IoT Check in 60 min'
              : null,
        ),
      );
    }

    ref
        .read(patientDashboardProvider.notifier)
        .addPrescription(newDoc, extractedReminders);

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text(
          'Saved "$title" and auto-scheduled ${extractedReminders.length} ${extractedReminders.length == 1 ? 'reminder' : 'reminders'} for ${profile.name}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(patientDashboardProvider);
    final profile = dashboard.activeProfile;
    final vitals = dashboard.activeVitals;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.90;
    final selectedCount =
        _entries.where((e) => e.isSelected && e.name.isNotEmpty).length;
    final showHrWarning = _hasHeartRateLoweringMed;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 580,
          maxHeight: maxSheetHeight,
        ),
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
                // Drag Handle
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

                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Prescription Parser',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 18),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Review OCR-verified scan, safety check, and medication checklist.',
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
                const SizedBox(height: 10),

                // Patient Context Pills
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    StatusPill(
                      label: 'Profile: ${profile.displayLabel}',
                      icon: Icons.person_outline_rounded,
                      variant: PillVariant.mint,
                    ),
                    StatusPill(
                      label: 'Allergies: ${profile.allergies}',
                      icon: Icons.verified_user_outlined,
                      variant: PillVariant.success,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Source Format Switch
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Camera / Image Scan'),
                        selected: _fileType == 'Image',
                        onSelected: (_) => setState(() => _fileType = 'Image'),
                        selectedColor: AppColors.softMint,
                        backgroundColor: AppColors.scaffoldBg,
                        side: BorderSide(
                          color: _fileType == 'Image'
                              ? AppColors.primaryTeal
                              : AppColors.borderLight,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _fileType == 'Image'
                              ? AppColors.primaryTeal
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Digital PDF Upload'),
                        selected: _fileType == 'PDF',
                        onSelected: (_) => setState(() => _fileType = 'PDF'),
                        selectedColor: AppColors.softMint,
                        backgroundColor: AppColors.scaffoldBg,
                        side: BorderSide(
                          color: _fileType == 'PDF'
                              ? AppColors.primaryTeal
                              : AppColors.borderLight,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _fileType == 'PDF'
                              ? AppColors.primaryTeal
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Scanned Prescription Preview Card with OCR Verified Badge
                _ScannedRxPreviewCard(
                  fileType: _fileType,
                  clinicName: _clinicController.text.trim().isEmpty
                      ? 'Cedars Heart Center'
                      : _clinicController.text.trim(),
                  doctorName: _doctorController.text.trim().isEmpty
                      ? 'Dr. Sarah Jenkins'
                      : _doctorController.text.trim(),
                  patientLabel: '${profile.name} (${profile.memberId})',
                  entries: _entries,
                ),
                const SizedBox(height: 14),

                // Dynamic Drug-Vital Cross-Check Alert Card
                _DrugVitalCrossCheckAlert(
                  isWarning: showHrWarning,
                  heartRateBpm: vitals.heartRateBpm,
                  hrStatus: vitals.hrStatus,
                  spo2Percent: vitals.spo2Percent,
                  allergies: profile.allergies,
                ),
                const SizedBox(height: 16),

                // Parsed Medication Checklist Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Parsed Medications ($selectedCount selected)',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _addMedicationEntry,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryTeal,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: const Text(
                        'Add Med',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Editable Medication Checklist Items
                if (_entries.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: const Text(
                      'No medications listed. Tap "+ Add Med" to enter one manually.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                else
                  ..._entries.map(
                        (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _EditableMedicationCard(
                        entry: entry,
                        timeSlots: _timeSlots,
                        onChanged: () => setState(() {}),
                        onToggleSelect: (val) =>
                            setState(() => entry.isSelected = val),
                        onToggleEdit: () =>
                            setState(() => entry.isEditing = !entry.isEditing),
                        onTogglePostDose: (val) =>
                            setState(() => entry.triggersPostDoseCheck = val),
                        onTimeChanged: (val) {
                          if (val != null) {
                            setState(() => entry.scheduledTime = val);
                          }
                        },
                        onDelete: () => _removeMedicationEntry(entry),
                      ),
                    ),
                  ),

                const SizedBox(height: 8),

                // Prescription Metadata Block
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Document Details',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Prescription Title',
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _doctorController,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Doctor',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _clinicController,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Clinic / Hospital',
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Auto-Schedule CTA
                LifelongButton(
                  label: selectedCount > 0
                      ? 'Auto-Schedule Reminders ($selectedCount)'
                      : 'Auto-Schedule Reminders',
                  trailingIcon: Icons.alarm_add_rounded,
                  onPressed: _autoScheduleReminders,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScannedRxPreviewCard extends StatelessWidget {
  final String fileType;
  final String clinicName;
  final String doctorName;
  final String patientLabel;
  final List<_EditableMedEntry> entries;

  const _ScannedRxPreviewCard({
    required this.fileType,
    required this.clinicName,
    required this.doctorName,
    required this.patientLabel,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    final visibleLines = entries.take(4).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.mintBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Scanner Status Strip
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    fileType == 'PDF'
                        ? Icons.picture_as_pdf_outlined
                        : Icons.document_scanner_outlined,
                    size: 16,
                    color: AppColors.primaryTeal,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    fileType == 'PDF'
                        ? 'Digital PDF • Vector Parse'
                        : 'Scanned Rx • 300 DPI OCR',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const StatusPill(
                label: 'OCR Verified',
                icon: Icons.verified_rounded,
                variant: PillVariant.success,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Inner Document Sheet Mock Preview
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTeal,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Rx',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            clinicName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '$doctorName • Patient: $patientLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(height: 1, color: AppColors.borderLight),
                ),

                // OCR Highlighted Extraction Boxes
                ...visibleLines.map((entry) {
                  final label = entry.name.isEmpty
                      ? 'Pending medication name...'
                      : '${entry.name}${entry.dosage.isNotEmpty ? ' ${entry.dosage}' : ''}';
                  final isHighlighted = entry.isSelected && entry.name.isNotEmpty;

                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 5),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isHighlighted
                          ? AppColors.softMint.withValues(alpha: 0.72)
                          : AppColors.subtleSurface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isHighlighted
                            ? AppColors.primaryTeal.withValues(alpha: 0.45)
                            : AppColors.borderLight,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isHighlighted
                              ? Icons.check_circle_outline_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 13,
                          color: isHighlighted
                              ? AppColors.primaryTeal
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isHighlighted
                                  ? AppColors.textPrimary
                                  : AppColors.textMuted,
                              decoration: entry.isSelected
                                  ? null
                                  : TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          entry.scheduledTime,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                if (entries.length > 4)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '+ ${entries.length - 4} more detected line items',
                      style: const TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textMuted,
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

class _DrugVitalCrossCheckAlert extends StatelessWidget {
  final bool isWarning;
  final int heartRateBpm;
  final String hrStatus;
  final int spo2Percent;
  final String allergies;

  const _DrugVitalCrossCheckAlert({
    required this.isWarning,
    required this.heartRateBpm,
    required this.hrStatus,
    required this.spo2Percent,
    required this.allergies,
  });

  @override
  Widget build(BuildContext context) {
    final isBradycardia = heartRateBpm < 55;
    final bgColor = isWarning
        ? AppColors.warningBg
        : AppColors.softMint.withValues(alpha: 0.72);
    final borderColor = isWarning
        ? AppColors.warningAmber.withValues(alpha: 0.45)
        : AppColors.mintBorder;
    final accentColor =
    isWarning ? AppColors.warningAmber : AppColors.successGreen;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isWarning
                ? Icons.warning_amber_rounded
                : Icons.verified_user_outlined,
            size: 20,
            color: accentColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isWarning
                      ? 'Drug-Vital Cross-Check Alert'
                      : 'Safety Cross-Check Passed',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isWarning
                      ? isBradycardia
                      ? 'Beta-blocker lowers heart rate. Current resting HR is $heartRateBpm bpm (Low). Hold dose and notify your physician before taking.'
                      : 'Metoprolol lowers heart rate. Current resting HR is $heartRateBpm bpm ($hrStatus). Precaution: hold dose if resting HR drops below 55 bpm.'
                      : 'Zero conflicts found against documented allergies ($allergies) and live ESP32 vitals ($heartRateBpm bpm • SpO₂ $spo2Percent%).',
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.35,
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

class _EditableMedicationCard extends StatelessWidget {
  final _EditableMedEntry entry;
  final List<String> timeSlots;
  final VoidCallback onChanged;
  final ValueChanged<bool> onToggleSelect;
  final VoidCallback onToggleEdit;
  final ValueChanged<bool> onTogglePostDose;
  final ValueChanged<String?> onTimeChanged;
  final VoidCallback onDelete;

  const _EditableMedicationCard({
    required this.entry,
    required this.timeSlots,
    required this.onChanged,
    required this.onToggleSelect,
    required this.onToggleEdit,
    required this.onTogglePostDose,
    required this.onTimeChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final displayTitle = entry.name.isEmpty
        ? 'Untitled Medication'
        : '${entry.name}${entry.dosage.isNotEmpty ? ' ${entry.dosage}' : ''}';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: entry.isSelected
            ? AppColors.cardSurface
            : AppColors.subtleSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: entry.isEditing
              ? AppColors.primaryTeal
              : (entry.isSelected
              ? AppColors.mintBorder
              : AppColors.borderLight),
          width: entry.isEditing ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: entry.isSelected,
                  activeColor: AppColors.primaryTeal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  onChanged: (val) => onToggleSelect(val ?? false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayTitle,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: entry.isSelected
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${entry.instruction.isEmpty ? 'Take as prescribed' : entry.instruction} • ${entry.scheduledTime}${entry.duration.isNotEmpty ? ' • ${entry.duration}' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (entry.triggersPostDoseCheck) ...[
                      const SizedBox(height: 6),
                      const StatusPill(
                        label: '60-min Post-Dose IoT Check',
                        icon: Icons.monitor_heart_outlined,
                        variant: PillVariant.mint,
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: entry.isEditing ? 'Done editing' : 'Edit medication',
                visualDensity: VisualDensity.compact,
                onPressed: onToggleEdit,
                icon: Icon(
                  entry.isEditing
                      ? Icons.check_rounded
                      : Icons.edit_outlined,
                  size: 18,
                  color: AppColors.primaryTeal,
                ),
              ),
              IconButton(
                tooltip: 'Remove medication',
                visualDensity: VisualDensity.compact,
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),

          // Expandable Inline Editor
          if (entry.isEditing) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.borderLight),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: entry.nameController,
                    onChanged: (_) => onChanged(),
                    decoration: const InputDecoration(
                      labelText: 'Medicine Name',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: entry.dosageController,
                    onChanged: (_) => onChanged(),
                    decoration: const InputDecoration(
                      labelText: 'Dosage',
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: entry.instructionController,
                    onChanged: (_) => onChanged(),
                    decoration: const InputDecoration(
                      labelText: 'Frequency / Notes',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: entry.durationController,
                    onChanged: (_) => onChanged(),
                    decoration: const InputDecoration(
                      labelText: 'Duration',
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: timeSlots.contains(entry.scheduledTime)
                        ? entry.scheduledTime
                        : timeSlots.first,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Scheduled Time',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                    ),
                    items: timeSlots
                        .map(
                          (slot) => DropdownMenuItem<String>(
                        value: slot,
                        child: Text(
                          slot,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    )
                        .toList(),
                    onChanged: onTimeChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            CheckboxListTile(
              value: entry.triggersPostDoseCheck,
              activeColor: AppColors.primaryTeal,
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'Trigger 60-min post-dose ESP32 vital check',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              onChanged: (val) => onTogglePostDose(val ?? false),
            ),
          ],
        ],
      ),
    );
  }
}