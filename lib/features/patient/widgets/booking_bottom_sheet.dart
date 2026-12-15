import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/doctor_models.dart';
import '../../../models/patient_models.dart';
import '../../../providers/patient_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/status_pill.dart';

Future<void> showBookingBottomSheet(
    BuildContext context,
    DoctorProfile doctor,
    ) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _BookingSheetContent(doctor: doctor),
  );
}

class _BookingSheetContent extends ConsumerStatefulWidget {
  final DoctorProfile doctor;

  const _BookingSheetContent({required this.doctor});

  @override
  ConsumerState<_BookingSheetContent> createState() =>
      _BookingSheetContentState();
}

class _BookingSheetContentState extends ConsumerState<_BookingSheetContent> {
  String _visitType = 'In-Person';
  late String _selectedDate;
  late String _selectedSlot;
  bool _shareIoTAndSbar = true;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.doctor.availableDates.isNotEmpty
        ? widget.doctor.availableDates.first
        : 'Tomorrow, Dec 9';
    _selectedSlot = widget.doctor.availableTimeSlots.isNotEmpty
        ? widget.doctor.availableTimeSlots.first
        : '02:30 PM';
  }

  void _confirmBooking() {
    final activeProfile = ref.read(patientDashboardProvider).activeProfile;

    final newAppointment = AppointmentItem(
      id: 'apt_${DateTime.now().millisecondsSinceEpoch}',
      profileId: activeProfile.id,
      doctorName: widget.doctor.name,
      specialty: widget.doctor.specialty,
      clinicName: widget.doctor.clinicName,
      dateLabel: _selectedDate,
      timeSlot: _selectedSlot,
      visitType: _visitType,
      shareIoTAndSbar: _shareIoTAndSbar,
    );

    ref.read(patientDashboardProvider.notifier).addAppointment(newAppointment);

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text(
          'Confirmed $_visitType with ${widget.doctor.name} for ${activeProfile.name} ($_selectedDate • $_selectedSlot)',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeProfile = ref.watch(patientDashboardProvider).activeProfile;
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

                // Title & Close
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Book with ${widget.doctor.name}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 18),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.doctor.specialty} • ${widget.doctor.clinicName}',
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

                // Patient Context Banner
                StatusPill(
                  label: 'Booking for: ${activeProfile.displayLabel}',
                  icon: Icons.person_outline_rounded,
                  variant: PillVariant.mint,
                ),
                const SizedBox(height: 16),

                // Consultation Mode Selector
                Text(
                  'Consultation Type',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _VisitModeTile(
                        label: 'In-Person',
                        subtitle: 'Clinic Visit',
                        icon: Icons.local_hospital_outlined,
                        isSelected: _visitType == 'In-Person',
                        onTap: () => setState(() => _visitType = 'In-Person'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _VisitModeTile(
                        label: 'Video Visit',
                        subtitle: 'Telehealth HD',
                        icon: Icons.videocam_outlined,
                        isSelected: _visitType == 'Video Visit',
                        onTap: () => setState(() => _visitType = 'Video Visit'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Date Selector
                Text(
                  'Select Date',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.doctor.availableDates.map((date) {
                    final selected = _selectedDate == date;
                    return ChoiceChip(
                      label: Text(date),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedDate = date),
                      selectedColor: AppColors.softMint,
                      backgroundColor: AppColors.scaffoldBg,
                      side: BorderSide(
                        color: selected
                            ? AppColors.primaryTeal
                            : AppColors.borderLight,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected
                            ? AppColors.primaryTeal
                            : AppColors.textPrimary,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Time Slot Selector
                Text(
                  'Available Time Slots',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.doctor.availableTimeSlots.map((slot) {
                    final selected = _selectedSlot == slot;
                    return ChoiceChip(
                      label: Text(slot),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedSlot = slot),
                      selectedColor: AppColors.primaryTeal,
                      backgroundColor: AppColors.scaffoldBg,
                      side: BorderSide(
                        color: selected
                            ? AppColors.primaryTeal
                            : AppColors.borderLight,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppColors.textPrimary,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Standout Clinical Consent Checkbox: 14-Day IoT & AI SBAR Share
                InkWell(
                  onTap: () =>
                      setState(() => _shareIoTAndSbar = !_shareIoTAndSbar),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _shareIoTAndSbar
                          ? AppColors.softMint.withValues(alpha: 0.7)
                          : AppColors.subtleSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _shareIoTAndSbar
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
                            value: _shareIoTAndSbar,
                            activeColor: AppColors.primaryTeal,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            onChanged: (val) => setState(
                                  () => _shareIoTAndSbar = val ?? true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Share last 14 days of ESP32 IoT vitals & AI SBAR Brief',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Pre-populates resting HR, SpO₂ trends, and active medications for your doctor before the visit.',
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

                // Fee Summary & Confirm CTA
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Consultation Fee',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          '₹${widget.doctor.consultationFeeInr}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: LifelongButton(
                        label: 'Confirm Booking',
                        trailingIcon: Icons.check_circle_outline_rounded,
                        onPressed: _confirmBooking,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VisitModeTile extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _VisitModeTile({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.softMint : AppColors.scaffoldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryTeal : AppColors.borderLight,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color:
              isSelected ? AppColors.primaryTeal : AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.primaryTeal
                          : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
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
      ),
    );
  }
}