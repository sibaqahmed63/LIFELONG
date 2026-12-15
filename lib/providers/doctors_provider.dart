import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/doctor_models.dart';

class DoctorsState {
  final List<DoctorProfile> doctors;
  final String selectedSpecialty;
  final String searchQuery;
  final List<SecondOpinionRequest> secondOpinions;

  const DoctorsState({
    required this.doctors,
    this.selectedSpecialty = 'All',
    this.searchQuery = '',
    required this.secondOpinions,
  });

  List<String> get specialties => const [
    'All',
    'Cardiology',
    'General Care',
    'Dermatology',
    'Pediatrics',
    'Pulmonology',
  ];

  List<DoctorProfile> get filteredDoctors {
    return doctors.where((doc) {
      final matchesSpecialty =
          selectedSpecialty == 'All' || doc.specialty == selectedSpecialty;
      final q = searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          doc.name.toLowerCase().contains(q) ||
          doc.specialty.toLowerCase().contains(q) ||
          doc.clinicName.toLowerCase().contains(q);
      return matchesSpecialty && matchesQuery;
    }).toList();
  }

  List<SecondOpinionRequest> secondOpinionsForProfile(String profileId) {
    return secondOpinions.where((req) => req.profileId == profileId).toList();
  }

  List<SecondOpinionRequest> get pendingSecondOpinions {
    return secondOpinions
        .where((req) => req.status == 'Pending Review')
        .toList();
  }

  DoctorsState copyWith({
    List<DoctorProfile>? doctors,
    String? selectedSpecialty,
    String? searchQuery,
    List<SecondOpinionRequest>? secondOpinions,
  }) {
    return DoctorsState(
      doctors: doctors ?? this.doctors,
      selectedSpecialty: selectedSpecialty ?? this.selectedSpecialty,
      searchQuery: searchQuery ?? this.searchQuery,
      secondOpinions: secondOpinions ?? this.secondOpinions,
    );
  }
}

class DoctorsNotifier extends Notifier<DoctorsState> {
  @override
  DoctorsState build() {
    return const DoctorsState(
      doctors: [
        DoctorProfile(
          id: 'doc_1',
          name: 'Dr. Sarah Jenkins',
          specialty: 'Cardiology',
          clinicName: 'Cedars Heart Center',
          experienceYears: 12,
          rating: 4.9,
          reviewCount: 214,
          nextAvailableSlot: 'Today, 2:30 PM',
          consultationFeeInr: 800,
          bio:
          'Preventive cardiologist specializing in rhythm monitoring, post-viral recovery, and wearable telemetry review.',
          availableDates: ['Today, Dec 8', 'Tomorrow, Dec 9', 'Thu, Dec 10'],
          availableTimeSlots: ['02:30 PM', '03:45 PM', '05:00 PM', '06:15 PM'],
        ),
        DoctorProfile(
          id: 'doc_2',
          name: 'Dr. Marcus Vance',
          specialty: 'General Care',
          clinicName: 'Metro Wellness Clinic',
          experienceYears: 9,
          rating: 4.8,
          reviewCount: 178,
          nextAvailableSlot: 'Today, 4:00 PM',
          consultationFeeInr: 500,
          bio:
          'Primary care physician focused on chronic metabolic wellness, fever recovery protocols, and preventive checkups.',
          availableDates: ['Today, Dec 8', 'Tomorrow, Dec 9', 'Fri, Dec 11'],
          availableTimeSlots: ['11:00 AM', '04:00 PM', '05:30 PM'],
        ),
        DoctorProfile(
          id: 'doc_3',
          name: 'Dr. Priya Nair',
          specialty: 'Pulmonology',
          clinicName: 'BreatheWell Respiratory Institute',
          experienceYears: 14,
          rating: 4.9,
          reviewCount: 196,
          nextAvailableSlot: 'Tomorrow, 10:30 AM',
          consultationFeeInr: 750,
          bio:
          'Specialist in respiratory care, nocturnal SpO₂ trend interpretation, asthma management, and post-infection lung recovery.',
          availableDates: ['Tomorrow, Dec 9', 'Thu, Dec 10', 'Sat, Dec 12'],
          availableTimeSlots: ['10:30 AM', '12:00 PM', '03:15 PM'],
        ),
        DoctorProfile(
          id: 'doc_4',
          name: 'Dr. Arjun Mehta',
          specialty: 'Dermatology',
          clinicName: 'DermaCare Skin & Laser',
          experienceYears: 8,
          rating: 4.7,
          reviewCount: 142,
          nextAvailableSlot: 'Tomorrow, 1:15 PM',
          consultationFeeInr: 650,
          bio:
          'Clinical dermatologist treating allergic skin reactions, drug-induced rashes, and chronic inflammatory skin conditions.',
          availableDates: ['Tomorrow, Dec 9', 'Thu, Dec 10', 'Fri, Dec 11'],
          availableTimeSlots: ['01:15 PM', '03:00 PM', '04:45 PM'],
        ),
        DoctorProfile(
          id: 'doc_5',
          name: 'Dr. Elena Rostova',
          specialty: 'Pediatrics',
          clinicName: 'Sunrise Children & Family Care',
          experienceYears: 11,
          rating: 4.9,
          reviewCount: 230,
          nextAvailableSlot: 'Today, 5:15 PM',
          consultationFeeInr: 600,
          bio:
          'Family pediatrician experienced in childhood respiratory tracking, fever response monitoring, and immunization care.',
          availableDates: ['Today, Dec 8', 'Tomorrow, Dec 9', 'Thu, Dec 10'],
          availableTimeSlots: ['10:00 AM', '05:15 PM', '06:30 PM'],
        ),
      ],
      secondOpinions: [
        SecondOpinionRequest(
          id: 'so_1',
          profileId: 'profile_self',
          patientName: 'Gaffh',
          patientMemberId: 'LL-84920',
          doctorId: 'doc_1',
          doctorName: 'Dr. Sarah Jenkins',
          specialty: 'Cardiology',
          attachedDocTitle: 'Cardiology Follow-Up Rx (Nov 28, 2026)',
          clinicalQuestion:
          'Should I continue Metoprolol 25 mg if my evening resting heart rate occasionally dips to 58 bpm on the ESP32 sensor?',
          includeSbarAndVitals: true,
          submittedAt: 'Dec 6, 2026',
          status: 'Completed',
          specialistResponse:
          'A resting heart rate of 58 bpm without dizziness or fatigue is acceptable on 25 mg Metoprolol. Continue current dose after dinner and hold only if resting HR falls below 55 bpm.',
        ),
      ],
    );
  }

  void setSpecialty(String specialty) {
    state = state.copyWith(selectedSpecialty: specialty);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void submitSecondOpinion(SecondOpinionRequest request) {
    state = state.copyWith(
      secondOpinions: [request, ...state.secondOpinions],
    );
  }

  void respondToSecondOpinion({
    required String requestId,
    required String responseText,
  }) {
    final updated = state.secondOpinions.map((req) {
      if (req.id != requestId) return req;
      return req.copyWith(
        status: 'Completed',
        specialistResponse: responseText.trim(),
      );
    }).toList();

    state = state.copyWith(secondOpinions: updated);
  }
}

final doctorsProvider = NotifierProvider<DoctorsNotifier, DoctorsState>(
  DoctorsNotifier.new,
);