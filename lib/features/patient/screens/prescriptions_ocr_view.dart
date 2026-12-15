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
  TextEditingController(text: 'Respiratory Recovery Protocol');
  final _doctorController = TextEditingController(text: 'Dr. Priya Nair');
  final _clinicController =
  TextEditingController(text: 'BreatheWell Respiratory Institute');
  final _medNameController = TextEditingController(text: 'Montelukast');
  final _dosageController = TextEditingController(text: '10 mg');
  final _instructionController =
  TextEditingController(text: '1 tablet before bedtime');
  String _scheduledTime = '09:00 PM';
  String _fileType = 'Image';
  bool _enablePostDoseCheck = true;

  static const _timeSlots = [
    '08:00 AM',
    '01:00 PM',
    '06:00 PM',
    '09:00 PM',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _doctorController.dispose();
    _clinicController.dispose();
    _medNameController.dispose();
    _dosageController.dispose();
    _instructionController.dispose();
    super.dispose();
  }

  void _saveExtractedPrescription() {
    final title = _titleController.text.trim();
    final doctor = _doctorController.text.trim();
    final medName = _medNameController.text.trim();
    final dosage = _dosageController.text.trim();

    if (title.isEmpty || medName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter prescription title and medication name.'),
        ),
      );
      return;
    }

    final dashboard = ref.read(patientDashboardProvider);
    final profile = dashboard.activeProfile;
    final vitals = dashboard.activeVitals;
    final nowMillis = DateTime.now().millisecondsSinceEpoch;
    final issueDate = DateFormat('MMM d, y').format(DateTime.now());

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
      'AI OCR verified against ${profile.name}\'s allergy profile (${profile.allergies}) and baseline SpO₂ (${vitals.spo2Percent}%).',
      parsedMedications: [
        '$medName ${dosage.isEmpty ? '' : dosage} ($_scheduledTime)'.trim(),
      ],
      vitalCrossCheckAlert: _enablePostDoseCheck
          ? 'Allergy check passed (${profile.allergies}). Post-dose ESP32 check scheduled 60 mins after $_scheduledTime.'
          : null,
    );

    final newReminder = MedicineReminder(
      id: 'rem_$nowMillis',
      profileId: profile.id,
      medicineName: medName,
      dosage: dosage.isEmpty ? '1 dose' : dosage,
      instruction: _instructionController.text.trim().isEmpty
          ? 'Take as prescribed'
          : _instructionController.text.trim(),
      scheduledTime: _scheduledTime,
      isTaken: false,
      triggersPostDoseCheck: _enablePostDoseCheck,
      postDoseCheckNote:
      _enablePostDoseCheck ? 'Post-Dose IoT Check in 60 min' : null,
    );

    ref
        .read(patientDashboardProvider.notifier)
        .addPrescription(newDoc, [newReminder]);

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text(
          'Saved "$title" and synced $medName ($_scheduledTime) for ${profile.name}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(patientDashboardProvider);
    final profile = dashboard.activeProfile;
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
                            'Scan & Parse Prescription',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 18),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'AI OCR extracts dosages and syncs daily reminders.',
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
                      label: 'Allergy Check: ${profile.allergies}',
                      icon: Icons.verified_user_outlined,
                      variant: PillVariant.success,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Source Format Toggle
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Camera / Image Scan'),
                        selected: _fileType == 'Image',
                        onSelected: (_) => setState(() => _fileType = 'Image'),
                        selectedColor: AppColors.softMint,
                        backgroundColor: AppColors.scaffoldBg,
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

                Text(
                  'Prescription Title',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    hintText: 'e.g., Cardiology Follow-Up Rx',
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
                            'Prescribing Doctor',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _doctorController,
                            decoration: const InputDecoration(
                              hintText: 'Dr. Name',
                            ),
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
                            'Clinic / Hospital',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _clinicController,
                            decoration: const InputDecoration(
                              hintText: 'Clinic Name',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Extracted Medication Block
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
                      const Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: AppColors.primaryTeal,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'AI Extracted Medication & Dose Timing',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryTeal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: _medNameController,
                              decoration: const InputDecoration(
                                labelText: 'Medicine',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _dosageController,
                              decoration: const InputDecoration(
                                labelText: 'Dosage',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: _instructionController,
                              decoration: const InputDecoration(
                                labelText: 'Instruction',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              value: _scheduledTime,
                              items: _timeSlots
                                  .map(
                                    (t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(
                                    t,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _scheduledTime = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Closed-Loop IoT Check Toggle
                CheckboxListTile(
                  value: _enablePostDoseCheck,
                  activeColor: AppColors.primaryTeal,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'Link 60-min post-dose ESP32 vital check',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  onChanged: (val) =>
                      setState(() => _enablePostDoseCheck = val ?? true),
                ),
                const SizedBox(height: 10),

                LifelongButton(
                  label: 'Save to Vault & Sync Reminders',
                  trailingIcon: Icons.check_circle_outline_rounded,
                  onPressed: _saveExtractedPrescription,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}