class DoctorProfile {
  final String id;
  final String name;
  final String specialty;
  final String clinicName;
  final int experienceYears;
  final double rating;
  final int reviewCount;
  final String nextAvailableSlot;
  final int consultationFeeInr;
  final String bio;
  final List<String> availableDates;
  final List<String> availableTimeSlots;
  final bool isVerified;

  const DoctorProfile({
    required this.id,
    required this.name,
    required this.specialty,
    required this.clinicName,
    required this.experienceYears,
    required this.rating,
    required this.reviewCount,
    required this.nextAvailableSlot,
    required this.consultationFeeInr,
    required this.bio,
    required this.availableDates,
    required this.availableTimeSlots,
    this.isVerified = true,
  });

  String get initials {
    final cleaned = name.replaceFirst(RegExp(r'^Dr\.\s*'), '').trim();
    final parts = cleaned.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return cleaned.isNotEmpty ? cleaned[0].toUpperCase() : 'D';
  }
}

class SecondOpinionRequest {
  final String id;
  final String profileId;
  final String patientName;
  final String patientMemberId;
  final String doctorId;
  final String doctorName;
  final String specialty;
  final String attachedDocTitle;
  final String clinicalQuestion;
  final bool includeSbarAndVitals;
  final String submittedAt;
  final String status; // 'Pending Review' or 'Completed'
  final String? specialistResponse;

  const SecondOpinionRequest({
    required this.id,
    required this.profileId,
    required this.patientName,
    required this.patientMemberId,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.attachedDocTitle,
    required this.clinicalQuestion,
    this.includeSbarAndVitals = true,
    required this.submittedAt,
    this.status = 'Pending Review',
    this.specialistResponse,
  });

  SecondOpinionRequest copyWith({
    String? status,
    String? specialistResponse,
  }) {
    return SecondOpinionRequest(
      id: id,
      profileId: profileId,
      patientName: patientName,
      patientMemberId: patientMemberId,
      doctorId: doctorId,
      doctorName: doctorName,
      specialty: specialty,
      attachedDocTitle: attachedDocTitle,
      clinicalQuestion: clinicalQuestion,
      includeSbarAndVitals: includeSbarAndVitals,
      submittedAt: submittedAt,
      status: status ?? this.status,
      specialistResponse: specialistResponse ?? this.specialistResponse,
    );
  }
}