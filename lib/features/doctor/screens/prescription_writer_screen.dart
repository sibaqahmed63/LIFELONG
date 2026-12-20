import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/doctor_portal_models.dart';
import '../../../providers/doctor_portal_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/lifelong_card.dart';
import '../../../shared/widgets/responsive_shell.dart';
import '../../../shared/widgets/status_pill.dart';

class PrescriptionWriterScreen extends ConsumerStatefulWidget {
  final String caseId;
  final String? queueId;

  const PrescriptionWriterScreen({
    super.key,
    required this.caseId,
    this.queueId,
  });

  @override
  ConsumerState<PrescriptionWriterScreen> createState() =>
      _PrescriptionWriterScreenState();
}

class _PrescriptionWriterScreenState
    extends ConsumerState<PrescriptionWriterScreen> {
  final _recoveryController = TextEditingController();
  late List<PrescriptionMedDraft> _meds;
  int _nextMedSeq = 10;

  String _followUpMode = 'In-Person';
  int _followUpWeeks = 4;
  DateTime? _customFollowUpDate;
  bool _signatureConfirmed = true;
  bool _initialized = false;

  static const _weekPresets = [1, 2, 4, 12];

  @override
  void dispose() {
    _recoveryController.dispose();
    super.dispose();
  }

  void _seedDraftForCase(PatientCaseRecord record) {
    if (_initialized) return;
    _initialized = true;

    switch (record.id) {
      case 'case_gaffh':
        _meds = const [
          PrescriptionMedDraft(
            id: 'draft_1',
            medicineName: 'Metoprolol Tartrate',
            dosage: '25 mg',
            frequency: '1 tablet daily (morning, after food)',
            route: 'Oral',
            duration: '30 days',
            scheduledTime: '08:00 AM',
            purpose: 'HR stabilization',
            warning: 'Hold dose if resting HR < 55 bpm',
            triggersPostDoseCheck: true,
          ),
          PrescriptionMedDraft(
            id: 'draft_2',
            medicineName: 'Omega-3 Fish Oil',
            dosage: '1000 mg',
            frequency: '1 softgel daily with lunch',
            route: 'Oral',
            duration: '60 days',
            scheduledTime: '01:00 PM',
            purpose: 'Cardiovascular support',
          ),
        ];
        _recoveryController.text =
        'Daily 30-min walking; record vitals via ESP32 twice daily; avoid strenuous activities if chest tightness recurs.';
        _followUpMode = 'In-Person';
        _followUpWeeks = 4;
        break;
      case 'case_priya':
        _meds = const [
          PrescriptionMedDraft(
            id: 'draft_p1',
            medicineName: 'Bisoprolol',
            dosage: '5 mg',
            frequency: '1 tablet daily after breakfast',
            route: 'Oral',
            duration: '30 days',
            scheduledTime: '08:30 AM',
            purpose: 'Post-op rhythm control',
            warning: 'Log palpitations & hold if resting HR < 55 bpm',
            triggersPostDoseCheck: true,
          ),
        ];
        _recoveryController.text =
        'Stay well hydrated, avoid caffeine after 4 PM, and review Holter summary during next follow-up.';
        _followUpMode = 'Video Visit';
        _followUpWeeks = 2;
        break;
      case 'case_rajesh':
        _meds = const [
          PrescriptionMedDraft(
            id: 'draft_r1',
            medicineName: 'Telmisartan',
            dosage: '40 mg',
            frequency: '1 tablet daily in the morning',
            route: 'Oral',
            duration: '30 days',
            scheduledTime: '08:00 AM',
            purpose: 'Blood pressure control',
            warning: 'Monitor home BP morning and evening for 14 days',
          ),
        ];
        _recoveryController.text =
        'Reduce dietary sodium (< 2g/day), elevate ankles if swelling occurs, and maintain daily morning BP log.';
        _followUpMode = 'In-Person';
        _followUpWeeks = 4;
        break;
      case 'case_sarah':
        _meds = const [
          PrescriptionMedDraft(
            id: 'draft_s1',
            medicineName: 'Telmisartan',
            dosage: '40 mg',
            frequency: '1 tablet daily after breakfast',
            route: 'Oral',
            duration: '60 days',
            scheduledTime: '08:00 AM',
            purpose: 'Hypertension maintenance',
            triggersPostDoseCheck: true,
          ),
        ];
        _recoveryController.text =
        'Continue low-sodium meals and daily morning pulse check via synced ESP32 device.';
        _followUpMode = 'Video Visit';
        _followUpWeeks = 12;
        break;
      case 'case_david':
        _meds = const [
          PrescriptionMedDraft(
            id: 'draft_d1',
            medicineName: 'Atorvastatin',
            dosage: '10 mg',
            frequency: '1 tablet nightly after dinner',
            route: 'Oral',
            duration: '90 days',
            scheduledTime: '09:00 PM',
            purpose: 'Preventive lipid control',
          ),
        ];
        _recoveryController.text =
        'Maintain 30-min brisk walk 5 days/week and keep BLE sensor charged for weekly resting HR checks.';
        _followUpMode = 'In-Person';
        _followUpWeeks = 12;
        break;
      default:
        _meds = [];
        _recoveryController.text =
        'Monitor resting vitals daily via ESP32 sensor and contact clinic if symptoms worsen.';
        _followUpMode = 'In-Person';
        _followUpWeeks = 2;
    }
  }

  String get _computedFollowUpLabel {
    final targetDate = _customFollowUpDate ??
        DateTime.now().add(Duration(days: _followUpWeeks * 7));
    final dateStr = DateFormat('MMM d, y').format(targetDate);

    if (_customFollowUpDate != null) {
      return '$_followUpMode on $dateStr';
    }
    final period = switch (_followUpWeeks) {
      1 => '1 week',
      12 => '3 months',
      _ => '$_followUpWeeks weeks',
    };
    return '$_followUpMode in $period ($dateStr)';
  }

  String? _detectAllergyConflict(String allergiesRaw) {
    final allergy = allergiesRaw.toLowerCase();
    if (allergy.isEmpty || allergy.contains('none')) return null;

    for (final med in _meds) {
      final name = med.medicineName.toLowerCase();
      if (allergy.contains('penicillin') &&
          (name.contains('penicillin') ||
              name.contains('amoxicillin') ||
              name.contains('ampicillin') ||
              name.contains('augmentin'))) {
        return '${med.medicineName} may cross-react with documented Penicillin allergy.';
      }
      if (allergy.contains('aspirin') &&
          (name.contains('aspirin') ||
              name.contains('ibuprofen') ||
              name.contains('diclofenac') ||
              name.contains('ecosprin'))) {
        return '${med.medicineName} may conflict with documented Aspirin allergy.';
      }
      if (allergy.contains('sulfa') &&
          (name.contains('sulfa') ||
              name.contains('cotrimoxazole') ||
              name.contains('bactrim'))) {
        return '${med.medicineName} may cross-react with documented Sulfa allergy.';
      }
    }
    return null;
  }

  Future<void> _openMedEditor({
    PrescriptionMedDraft? existing,
    int? index,
  }) async {
    final result = await showModalBottomSheet<PrescriptionMedDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MedDraftEditorSheet(
        existing: existing,
        generatedId: 'draft_${_nextMedSeq++}',
      ),
    );

    if (result == null || !mounted) return;
    setState(() {
      if (index != null) {
        _meds = [
          for (int i = 0; i < _meds.length; i++)
            if (i == index) result else _meds[i],
        ];
      } else {
        _meds = [..._meds, result];
      }
    });
  }

  void _removeMed(int index) {
    setState(() {
      _meds = [
        for (int i = 0; i < _meds.length; i++)
          if (i != index) _meds[i],
      ];
    });
  }

  Future<void> _pickCustomFollowUpDate() async {
    final now = DateTime.now();
    final initial =
        _customFollowUpDate ?? now.add(Duration(days: _followUpWeeks * 7));
    final picked = await showDatePicker(
      context: context,
      initialDate:
      initial.isBefore(now) ? now.add(const Duration(days: 1)) : initial,
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _customFollowUpDate = picked);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFB91C1C),
        content: Text(message),
      ),
    );
  }

  void _showMobilePreviewSheet({
    required PatientCaseRecord record,
    required DoctorPracticeSettings settings,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.9;
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              decoration: const BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Prescription Preview',
                            style: Theme.of(sheetContext)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 17),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _PrescriptionLivePreviewCard(
                      record: record,
                      settings: settings,
                      meds: _meds,
                      recoveryInstructions: _recoveryController.text.trim(),
                      followUpLabel: _computedFollowUpLabel,
                      onIssue: () {
                        Navigator.of(sheetContext).pop();
                        _issuePrescription(record);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _issuePrescription(PatientCaseRecord record) {
    if (_meds.isEmpty) {
      _showError('Add at least one medication before issuing the prescription.');
      return;
    }
    if (_recoveryController.text.trim().isEmpty) {
      _showError('Enter recovery or activity instructions for the patient.');
      return;
    }
    if (!_signatureConfirmed) {
      _showError('Confirm your digital signature before issuing.');
      return;
    }

    ref.read(doctorPortalProvider.notifier).issueDigitalPrescription(
      caseId: record.id,
      queueId: widget.queueId,
      medications: _meds,
      recoveryInstructions: _recoveryController.text.trim(),
      followUpLabel: _computedFollowUpLabel,
    );

    final isLinked = record.linkedPatientProfileId != null;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text(
          isLinked
              ? 'Digital Rx issued & pushed to ${record.fullName}\'s Patient App (${_meds.length} reminders synced).'
              : 'Digital Rx signed & saved to ${record.fullName}\'s clinical record.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final portal = ref.watch(doctorPortalProvider);
    final record = portal.caseById(widget.caseId);
    final settings = portal.practiceSettings;
    final isMobile = MediaQuery.sizeOf(context).width < 820;

    if (record == null) {
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(
          backgroundColor: AppColors.cardSurface,
          surfaceTintColor: Colors.transparent,
          title: const Text('Write Digital Prescription'),
        ),
        body: Center(
          child: LifelongButton(
            label: 'Go Back',
            fullWidth: false,
            compact: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      );
    }

    _seedDraftForCase(record);
    final allergyConflict = _detectAllergyConflict(record.allergies);
    final isLinkedPatient = record.linkedPatientProfileId != null;
    final hasAllergy = !record.allergies.toLowerCase().contains('none');

    final headerCard = LifelongCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: AppColors.softMint,
                child: Text(
                  record.initials,
                  style: const TextStyle(
                    fontSize: 14,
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
                      'Patient: ${record.displayHeader}',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontSize: 16.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${record.ageGenderLabel} • ${record.primaryCondition}',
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
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              StatusPill(
                label: 'Blood ${record.bloodType}',
                variant: PillVariant.neutral,
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: hasAllergy
                      ? const Color(0xFFDC2626).withValues(alpha: 0.08)
                      : AppColors.successGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hasAllergy
                          ? Icons.warning_amber_rounded
                          : Icons.verified_user_outlined,
                      size: 13.5,
                      color: hasAllergy
                          ? const Color(0xFFDC2626)
                          : AppColors.successGreen,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      hasAllergy
                          ? 'Allergy: ${record.allergies}'
                          : 'No known allergies',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: hasAllergy
                            ? const Color(0xFFDC2626)
                            : AppColors.successGreen,
                      ),
                    ),
                  ],
                ),
              ),
              StatusPill(
                label:
                'HR ${record.restingHrBpm} bpm • SpO₂ ${record.avgSpo2Percent}% • ${record.bodyTempC.toStringAsFixed(1)}°C',
                icon: Icons.monitor_heart_outlined,
                variant: PillVariant.mint,
              ),
            ],
          ),
        ],
      ),
    );

    final allergyAlertBanner = allergyConflict == null
        ? const SizedBox.shrink()
        : Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFDC2626).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFDC2626).withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.dangerous_outlined,
            size: 19,
            color: Color(0xFFDC2626),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Allergy Safety Alert: $allergyConflict',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF991B1B),
              ),
            ),
          ),
        ],
      ),
    );

    final medicationsCard = LifelongCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.medication_outlined,
                size: 19,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Medications (${_meds.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              LifelongButton(
                label: 'Add Med',
                leadingIcon: Icons.add_rounded,
                variant: LifelongButtonVariant.outlined,
                fullWidth: false,
                compact: true,
                onPressed: () => _openMedEditor(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_meds.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Text(
                'No medications added yet. Tap "Add Med" to prescribe.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            ...List.generate(_meds.length, (index) {
              final med = _meds[index];
              return Padding(
                padding:
                EdgeInsets.only(bottom: index < _meds.length - 1 ? 10 : 0),
                child: _EditableMedTile(
                  index: index,
                  med: med,
                  onEdit: () => _openMedEditor(existing: med, index: index),
                  onDelete: () => _removeMed(index),
                ),
              );
            }),
        ],
      ),
    );

    final recoveryCard = LifelongCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recovery & Activity Instructions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text(
            'Shown on the patient\'s prescription summary and visit recap.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _recoveryController,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText:
              'e.g., Daily 30-min walk; record vitals twice daily; report chest tightness...',
            ),
          ),
        ],
      ),
    );

    final followUpCard = LifelongCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.event_repeat_rounded,
                size: 19,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Follow-up',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: _pickCustomFollowUpDate,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryTeal,
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.calendar_month_outlined, size: 16),
                label: const Text(
                  'Pick Date',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['In-Person', 'Video Visit'].map((mode) {
              final selected = _followUpMode == mode;
              return ChoiceChip(
                label: Text(mode),
                selected: selected,
                onSelected: (_) => setState(() => _followUpMode = mode),
                selectedColor: AppColors.softMint,
                backgroundColor: AppColors.scaffoldBg,
                side: BorderSide(
                  color: selected ? AppColors.primaryTeal : AppColors.borderLight,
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
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _weekPresets.map((weeks) {
              final isSelected =
                  _customFollowUpDate == null && _followUpWeeks == weeks;
              final label = weeks == 1
                  ? '1 week'
                  : (weeks == 12 ? '3 months' : '$weeks weeks');
              return ChoiceChip(
                label: Text(label),
                selected: isSelected,
                onSelected: (_) => setState(() {
                  _customFollowUpDate = null;
                  _followUpWeeks = weeks;
                }),
                selectedColor: AppColors.softMint,
                backgroundColor: AppColors.scaffoldBg,
                side: BorderSide(
                  color:
                  isSelected ? AppColors.primaryTeal : AppColors.borderLight,
                ),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.primaryTeal
                      : AppColors.textSecondary,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Text(
              _computedFollowUpLabel,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );

    final signatureCard = LifelongCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.draw_outlined,
                size: 19,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Digital Signature',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const StatusPill(
                label: 'Verified NMC',
                icon: Icons.verified_outlined,
                variant: PillVariant.success,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 44,
                  width: 190,
                  child: CustomPaint(
                    painter: _SignaturePainter(
                      color: AppColors.primaryTealDark,
                    ),
                  ),
                ),
                const Divider(height: 10, color: AppColors.borderLight),
                Text(
                  settings.doctorName,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'Reg No: ${settings.medicalRegNumber} • ${settings.medicalCouncil}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () =>
                setState(() => _signatureConfirmed = !_signatureConfirmed),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    height: 22,
                    width: 22,
                    child: Checkbox(
                      value: _signatureConfirmed,
                      activeColor: AppColors.primaryTeal,
                      onChanged: (val) =>
                          setState(() => _signatureConfirmed = val ?? false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Confirm authorization to sign & push this digital Rx.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final livePreviewCard = _PrescriptionLivePreviewCard(
      record: record,
      settings: settings,
      meds: _meds,
      recoveryInstructions: _recoveryController.text.trim(),
      followUpLabel: _computedFollowUpLabel,
      onIssue: () => _issuePrescription(record),
    );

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
        title: const Text(
          'Write Digital Prescription',
          style: TextStyle(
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
                label: isLinkedPatient ? 'Live App Sync' : 'Clinic Record',
                variant:
                isLinkedPatient ? PillVariant.mint : PillVariant.neutral,
                showDot: isLinkedPatient,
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

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 12,
                      child: Column(
                        children: [
                          headerCard,
                          allergyAlertBanner,
                          const SizedBox(height: 16),
                          medicationsCard,
                          const SizedBox(height: 16),
                          recoveryCard,
                          const SizedBox(height: 16),
                          followUpCard,
                          const SizedBox(height: 16),
                          signatureCard,
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      flex: 9,
                      child: livePreviewCard,
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  headerCard,
                  allergyAlertBanner,
                  const SizedBox(height: 14),
                  medicationsCard,
                  const SizedBox(height: 14),
                  recoveryCard,
                  const SizedBox(height: 14),
                  followUpCard,
                  const SizedBox(height: 14),
                  signatureCard,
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
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: LifelongButton(
                    label: 'Preview Rx',
                    leadingIcon: Icons.preview_outlined,
                    variant: LifelongButtonVariant.outlined,
                    onPressed: () => _showMobilePreviewSheet(
                      record: record,
                      settings: settings,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 6,
                  child: LifelongButton(
                    label: 'Issue & Push',
                    leadingIcon: Icons.send_rounded,
                    onPressed: () => _issuePrescription(record),
                  ),
                ),
              ],
            ),
          ),
        ),
      )
          : null,
    );
  }
}

class _EditableMedTile extends StatelessWidget {
  final int index;
  final PrescriptionMedDraft med;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EditableMedTile({
    required this.index,
    required this.med,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  'Med ${index + 1}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryTeal,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              StatusPill(
                label: '${med.route} • ${med.scheduledTime}',
                variant: PillVariant.neutral,
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Edit medication',
                visualDensity: VisualDensity.compact,
                onPressed: onEdit,
                icon: const Icon(
                  Icons.edit_outlined,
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
          const SizedBox(height: 6),
          Text(
            '${med.medicineName} ${med.dosage}'.trim(),
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '• ${med.frequency}\n• ${med.duration}',
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
          if (med.purpose.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '• Purpose: ${med.purpose.trim()}',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
          if (med.warning.trim().isNotEmpty) ...[
            const SizedBox(height: 7),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.health_and_safety_outlined,
                    size: 14,
                    color: AppColors.warningAmber,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Warning: ${med.warning.trim()}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (med.triggersPostDoseCheck) ...[
            const SizedBox(height: 7),
            const StatusPill(
              label: '60-min Post-Dose ESP32 Pulse Check',
              icon: Icons.monitor_heart_outlined,
              variant: PillVariant.mint,
            ),
          ],
        ],
      ),
    );
  }
}

class _PrescriptionLivePreviewCard extends StatelessWidget {
  final PatientCaseRecord record;
  final DoctorPracticeSettings settings;
  final List<PrescriptionMedDraft> meds;
  final String recoveryInstructions;
  final String followUpLabel;
  final VoidCallback onIssue;

  const _PrescriptionLivePreviewCard({
    required this.record,
    required this.settings,
    required this.meds,
    required this.recoveryInstructions,
    required this.followUpLabel,
    required this.onIssue,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('MMM d, y').format(DateTime.now());

    return LifelongCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.preview_outlined,
                size: 19,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Live Rx Preview',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusPill(
                label: today,
                variant: PillVariant.neutral,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Simulated Digital Rx Paper
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  settings.clinicName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryTealDark,
                  ),
                ),
                Text(
                  '${settings.doctorName} • ${settings.specialty} (${settings.medicalRegNumber})',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: AppColors.borderLight),
                ),
                Text(
                  'Patient: ${record.displayHeader}  •  ${record.ageGenderLabel}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  '℞ PRESCRIPTION',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: AppColors.primaryTeal,
                  ),
                ),
                const SizedBox(height: 6),
                if (meds.isEmpty)
                  const Text(
                    'Add a medication to preview prescription lines.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  )
                else
                  ...List.generate(meds.length, (i) {
                    final m = meds[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Text(
                        '${i + 1}. ${m.medicineName} ${m.dosage}\n    ${m.frequency} • ${m.duration}'
                            '${m.warning.trim().isNotEmpty ? '\n    ⚠ ${m.warning.trim()}' : ''}',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.38,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    );
                  }),
                if (recoveryInstructions.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'Advice',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    recoveryInstructions,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Follow-up: $followUpLabel',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryTealDark,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 30,
                  width: 130,
                  child: CustomPaint(
                    painter: _SignaturePainter(
                      color: AppColors.primaryTealDark,
                    ),
                  ),
                ),
                Text(
                  '${settings.doctorName} (${settings.medicalRegNumber})',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          LifelongButton(
            label: 'Issue & Push to Patient App',
            leadingIcon: Icons.send_rounded,
            onPressed: onIssue,
          ),
          const SizedBox(height: 8),
          Text(
            record.linkedPatientProfileId != null
                ? 'Automatically creates a vault PDF record and schedules ${meds.length} daily reminder(s) in ${record.fullName}\'s app.'
                : 'Saves directly to ${record.fullName}\'s clinical record and marks the consultation completed.',
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _MedDraftEditorSheet extends StatefulWidget {
  final PrescriptionMedDraft? existing;
  final String generatedId;

  const _MedDraftEditorSheet({
    this.existing,
    required this.generatedId,
  });

  @override
  State<_MedDraftEditorSheet> createState() => _MedDraftEditorSheetState();
}

class _MedDraftEditorSheetState extends State<_MedDraftEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;
  late final TextEditingController _frequencyController;
  late final TextEditingController _durationController;
  late final TextEditingController _purposeController;
  late final TextEditingController _warningController;

  late String _route;
  late String _scheduledTime;
  late bool _triggersPostDoseCheck;
  String? _validationError;

  static const _routes = ['Oral', 'Topical', 'Inhaled', 'Drops', 'Sublingual'];
  static const _times = [
    '08:00 AM',
    '08:30 AM',
    '01:00 PM',
    '06:00 PM',
    '09:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.medicineName ?? '');
    _dosageController = TextEditingController(text: e?.dosage ?? '');
    _frequencyController = TextEditingController(
      text: e?.frequency ?? '1 tablet daily after food',
    );
    _durationController = TextEditingController(text: e?.duration ?? '30 days');
    _purposeController = TextEditingController(text: e?.purpose ?? '');
    _warningController = TextEditingController(text: e?.warning ?? '');
    _route = e?.route ?? 'Oral';
    _scheduledTime = e?.scheduledTime ?? '08:00 AM';
    _triggersPostDoseCheck = e?.triggersPostDoseCheck ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _frequencyController.dispose();
    _durationController.dispose();
    _purposeController.dispose();
    _warningController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final dosage = _dosageController.text.trim();
    final freq = _frequencyController.text.trim();
    final duration = _durationController.text.trim();

    if (name.isEmpty) {
      setState(() => _validationError = 'Enter a medicine name.');
      return;
    }
    if (freq.isEmpty) {
      setState(() => _validationError = 'Enter dosing frequency.');
      return;
    }

    Navigator.of(context).pop(
      PrescriptionMedDraft(
        id: widget.existing?.id ?? widget.generatedId,
        medicineName: name,
        dosage: dosage.isEmpty ? '1 dose' : dosage,
        frequency: freq,
        route: _route,
        duration: duration.isEmpty ? '30 days' : duration,
        scheduledTime: _scheduledTime,
        purpose: _purposeController.text.trim(),
        warning: _warningController.text.trim(),
        triggersPostDoseCheck: _triggersPostDoseCheck,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 540, maxHeight: maxHeight),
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
                          widget.existing == null
                              ? 'Add Medication'
                              : 'Edit Medication',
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
                  if (_validationError != null) ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _validationError!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF991B1B),
                        ),
                      ),
                    ),
                  ],
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Medicine Name',
                      hintText: 'e.g., Metoprolol Tartrate',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _dosageController,
                          decoration: const InputDecoration(
                            labelText: 'Dosage',
                            hintText: 'e.g., 25 mg',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _durationController,
                          decoration: const InputDecoration(
                            labelText: 'Duration',
                            hintText: 'e.g., 30 days',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _frequencyController,
                    decoration: const InputDecoration(
                      labelText: 'Frequency & Meal Timing',
                      hintText: 'e.g., 1 tablet daily (morning, after food)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Route',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _routes.map((r) {
                      final selected = _route == r;
                      return ChoiceChip(
                        label: Text(r),
                        selected: selected,
                        onSelected: (_) => setState(() => _route = r),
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
                  const SizedBox(height: 12),
                  const Text(
                    'Reminder Time',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _times.map((t) {
                      final selected = _scheduledTime == t;
                      return ChoiceChip(
                        label: Text(t),
                        selected: selected,
                        onSelected: (_) => setState(() => _scheduledTime = t),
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
                    controller: _purposeController,
                    decoration: const InputDecoration(
                      labelText: 'Purpose (optional)',
                      hintText: 'e.g., HR stabilization',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _warningController,
                    decoration: const InputDecoration(
                      labelText: 'Vital / Safety Warning (optional)',
                      hintText: 'e.g., Hold dose if resting HR < 55 bpm',
                    ),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primaryTeal,
                    title: const Text(
                      '60-min post-dose IoT pulse check',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: const Text(
                      'Prompts patient to keep ESP32 sensor on after dose',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    value: _triggersPostDoseCheck,
                    onChanged: (val) =>
                        setState(() => _triggersPostDoseCheck = val),
                  ),
                  const SizedBox(height: 12),
                  LifelongButton(
                    label: widget.existing == null
                        ? 'Add to Prescription'
                        : 'Save Changes',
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

class _SignaturePainter extends CustomPainter {
  final Color color;

  const _SignaturePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(w * 0.03, h * 0.68)
      ..cubicTo(w * 0.08, h * 0.14, w * 0.19, h * 0.16, w * 0.16, h * 0.72)
      ..cubicTo(w * 0.21, h * 0.48, w * 0.26, h * 0.36, w * 0.29, h * 0.68)
      ..cubicTo(w * 0.33, h * 0.56, w * 0.36, h * 0.42, w * 0.40, h * 0.68)
      ..moveTo(w * 0.44, h * 0.28)
      ..cubicTo(w * 0.38, h * 0.52, w * 0.52, h * 0.55, w * 0.44, h * 0.80)
      ..moveTo(w * 0.53, h * 0.66)
      ..cubicTo(w * 0.58, h * 0.25, w * 0.64, h * 0.25, w * 0.62, h * 0.72)
      ..cubicTo(w * 0.67, h * 0.50, w * 0.72, h * 0.50, w * 0.74, h * 0.68)
      ..cubicTo(w * 0.79, h * 0.42, w * 0.86, h * 0.58, w * 0.96, h * 0.52);

    canvas.drawPath(path, paint);

    // Light pen underline flourish
    final flourish = Path()
      ..moveTo(w * 0.04, h * 0.86)
      ..quadraticBezierTo(w * 0.46, h * 0.78, w * 0.92, h * 0.84);
    canvas.drawPath(
      flourish,
      Paint()
        ..color = color.withValues(alpha: 0.45)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) =>
      oldDelegate.color != color;
}