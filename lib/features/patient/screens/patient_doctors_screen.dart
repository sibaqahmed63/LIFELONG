import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/doctor_models.dart';
import '../../../providers/doctors_provider.dart';
import '../../../providers/patient_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/lifelong_card.dart';
import '../../../shared/widgets/responsive_shell.dart';
import '../../../shared/widgets/status_pill.dart';
import '../widgets/booking_bottom_sheet.dart';
import '../widgets/second_opinion_modal.dart';

class PatientDoctorsScreen extends ConsumerStatefulWidget {
  const PatientDoctorsScreen({super.key});

  @override
  ConsumerState<PatientDoctorsScreen> createState() =>
      _PatientDoctorsScreenState();
}

class _PatientDoctorsScreenState extends ConsumerState<PatientDoctorsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final doctorsState = ref.watch(doctorsProvider);
    final dashboardState = ref.watch(patientDashboardProvider);
    final activeProfile = dashboardState.activeProfile;
    final filteredDoctors = doctorsState.filteredDoctors;
    final profileSecondOpinions =
    doctorsState.secondOpinionsForProfile(activeProfile.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ResponsiveContentContainer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Find a Doctor',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    StatusPill(
                      label: 'Consults for: ${activeProfile.displayLabel}',
                      icon: Icons.person_outline_rounded,
                      variant: PillVariant.mint,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Book in-person or video visits with verified specialists, or request an asynchronous second opinion.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),

                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (value) => ref
                      .read(doctorsProvider.notifier)
                      .setSearchQuery(value),
                  decoration: InputDecoration(
                    hintText: 'Search by doctor name, specialty, or clinic...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    suffixIcon: doctorsState.searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        ref
                            .read(doctorsProvider.notifier)
                            .setSearchQuery('');
                      },
                    )
                        : null,
                  ),
                ),
                const SizedBox(height: 14),

                // Specialty Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: doctorsState.specialties.map((specialty) {
                      final isSelected =
                          doctorsState.selectedSpecialty == specialty;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(specialty),
                          selected: isSelected,
                          onSelected: (_) => ref
                              .read(doctorsProvider.notifier)
                              .setSpecialty(specialty),
                          selectedColor: AppColors.primaryTeal,
                          backgroundColor: AppColors.cardSurface,
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primaryTeal
                                : AppColors.borderLight,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 18),

                // Results Count
                Text(
                  '${filteredDoctors.length} verified ${filteredDoctors.length == 1 ? 'specialist' : 'specialists'} available',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),

                // Specialist Cards (2-Column on Web, 1-Column on Mobile)
                if (filteredDoctors.isEmpty)
                  LifelongCard(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.search_off_rounded,
                          size: 36,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No specialists match your filter',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Try clearing the search query or selecting "All" specialties.',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else if (isWide)
                  _DesktopDoctorRows(doctors: filteredDoctors)
                else
                  Column(
                    children: filteredDoctors
                        .map(
                          (doc) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _DoctorCard(doctor: doc),
                      ),
                    )
                        .toList(),
                  ),

                // Second Opinion Requests Section
                if (profileSecondOpinions.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Text(
                        'Second Opinion Requests',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontSize: 17),
                      ),
                      const SizedBox(width: 8),
                      StatusPill(
                        label: '${profileSecondOpinions.length}',
                        variant: PillVariant.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...profileSecondOpinions.map(
                        (req) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _SecondOpinionCard(request: req),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DesktopDoctorRows extends StatelessWidget {
  final List<DoctorProfile> doctors;

  const _DesktopDoctorRows({required this.doctors});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (int i = 0; i < doctors.length; i += 2) {
      final first = doctors[i];
      final second = (i + 1 < doctors.length) ? doctors[i + 1] : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _DoctorCard(doctor: first)),
              const SizedBox(width: 16),
              Expanded(
                child: second != null
                    ? _DoctorCard(doctor: second)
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

class _DoctorCard extends StatelessWidget {
  final DoctorProfile doctor;

  const _DoctorCard({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return LifelongCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Avatar, Name, Verified Pill & Rating
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.softMint,
                child: Text(
                  doctor.initials,
                  style: const TextStyle(
                    color: AppColors.primaryTeal,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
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
                            doctor.name,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (doctor.isVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: AppColors.primaryTeal,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${doctor.specialty} • ${doctor.experienceYears} yrs exp.',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doctor.clinicName,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 15,
                      color: AppColors.warningAmber,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      doctor.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Short Bio
          Text(
            doctor.bio,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),

          // Availability & Fee Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 15,
                  color: AppColors.primaryTeal,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Next: ${doctor.nextAvailableSlot}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '₹${doctor.consultationFeeInr}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Dual Action Buttons: Book Slot + 2nd Opinion
          Row(
            children: [
              Expanded(
                child: LifelongButton(
                  label: 'Book Slot',
                  leadingIcon: Icons.calendar_month_outlined,
                  compact: true,
                  onPressed: () => showBookingBottomSheet(context, doctor),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LifelongButton(
                  label: '2nd Opinion',
                  variant: LifelongButtonVariant.outlined,
                  compact: true,
                  onPressed: () => showSecondOpinionModal(context, doctor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SecondOpinionCard extends StatelessWidget {
  final SecondOpinionRequest request;

  const _SecondOpinionCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final isCompleted = request.status == 'Completed';

    return LifelongCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${request.doctorName} • ${request.specialty}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusPill(
                label: request.status,
                variant: isCompleted ? PillVariant.success : PillVariant.warning,
                showDot: true,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Submitted ${request.submittedAt} • Attached: ${request.attachedDocTitle}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Q: ${request.clinicalQuestion}',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (request.specialistResponse != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.softMint.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.mintBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Specialist Clinical Opinion',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryTeal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    request.specialistResponse!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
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