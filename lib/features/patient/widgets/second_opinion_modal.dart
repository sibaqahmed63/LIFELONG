import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/doctor_models.dart';
import '../../../providers/doctors_provider.dart';
import '../../../providers/patient_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/status_pill.dart';

Future<void> showSecondOpinionModal(
    BuildContext context,
    DoctorProfile doctor,
    ) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _SecondOpinionSheetContent(doctor: doctor),
  );
}

class _SecondOpinionSheetContent extends ConsumerStatefulWidget {
  final DoctorProfile doctor;

  const _SecondOpinionSheetContent({required this.doctor});

  @override
  ConsumerState<_SecondOpinionSheetContent> createState() =>
      _SecondOpinionSheetContentState();
}

class _SecondOpinionSheetContentState
    extends ConsumerState<_SecondOpinionSheetContent> {
  final _questionController = TextEditingController();
  late String _selectedDocTitle;
  bool _includeSbarAndVitals = true;

  @override
  void initState() {
    super.initState();
    final prescriptions =
        ref.read(patientDashboardProvider).activePrescriptions;
    _selectedDocTitle = prescriptions.isNotEmpty
        ? '${prescriptions.first.title} (${prescriptions.first.issueDate})'
        : '14-Day ESP32 IoT Telemetry Summary';
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  void _submitRequest() {
    final question = _questionController.text.trim();
    if (question.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your question for the specialist.'),
        ),
      );
      return;
    }

    final activeProfile = ref.read(patientDashboardProvider).activeProfile;
    final formattedDate = DateFormat('MMM d, y').format(DateTime.now());

    final request = SecondOpinionRequest(
      id: 'so_${DateTime.now().millisecondsSinceEpoch}',
      profileId: activeProfile.id,
      patientName: activeProfile.name,
      patientMemberId: activeProfile.memberId,
      doctorId: widget.doctor.id,
      doctorName: widget.doctor.name,
      specialty: widget.doctor.specialty,
      attachedDocTitle: _selectedDocTitle,
      clinicalQuestion: question,
      includeSbarAndVitals: _includeSbarAndVitals,
      submittedAt: formattedDate,
      status: 'Pending Review',
    );

    ref.read(doctorsProvider.notifier).submitSecondOpinion(request);

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text(
          'Second opinion request sent to ${widget.doctor.name} for ${activeProfile.name}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(patientDashboardProvider);
    final activeProfile = dashboard.activeProfile;
    final prescriptions = dashboard.activePrescriptions;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final docOptions = <String>[
      ...prescriptions.map((p) => '${p.title} (${p.issueDate})'),
      '14-Day ESP32 IoT Telemetry Summary',
    ];

    if (!docOptions.contains(_selectedDocTitle)) {
      _selectedDocTitle = docOptions.first;
    }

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
                            'Request Second Opinion',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 18),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.doctor.name} • ${widget.doctor.specialty}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontSize: 13),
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
                StatusPill(
                  label: 'Patient: ${activeProfile.displayLabel}',
                  icon: Icons.person_outline_rounded,
                  variant: PillVariant.mint,
                ),
                const SizedBox(height: 16),
                Text(
                  'Attach Record or Prescription',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedDocTitle,
                  isExpanded: true,
                  items: docOptions
                      .map(
                        (title) => DropdownMenuItem<String>(
                      value: title,
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5),
                      ),
                    ),
                  )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedDocTitle = val);
                    }
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Your Question for the Specialist',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _questionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText:
                    'Describe your symptoms, current dosage, or lab value you want reviewed...',
                  ),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () => setState(
                        () => _includeSbarAndVitals = !_includeSbarAndVitals,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _includeSbarAndVitals
                          ? AppColors.softMint.withValues(alpha: 0.7)
                          : AppColors.subtleSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _includeSbarAndVitals
                            ? AppColors.mintBorder
                            : AppColors.borderLight,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _includeSbarAndVitals,
                            activeColor: AppColors.primaryTeal,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            onChanged: (val) => setState(
                                  () => _includeSbarAndVitals = val ?? true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Include AI SBAR Brief & 14-Day IoT Vitals',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Gives the reviewing specialist verified resting HR, SpO₂, and temperature context.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                LifelongButton(
                  label: 'Submit Second Opinion Request',
                  trailingIcon: Icons.send_rounded,
                  onPressed: _submitRequest,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}