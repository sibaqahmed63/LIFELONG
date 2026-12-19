enum ConsultationStatus {
  pending('Pending'),
  inProgress('In Consult'),
  completed('Completed');

  final String label;
  const ConsultationStatus(this.label);
}

class SbarBrief {
  final String situation;
  final String background;
  final String assessment;
  final String recommendation;
  final List<String> citations;
  final String generatedAt;

  const SbarBrief({
    required this.situation,
    required this.background,
    required this.assessment,
    required this.recommendation,
    this.citations = const [],
    required this.generatedAt,
  });

  SbarBrief copyWith({
    String? situation,
    String? background,
    String? assessment,
    String? recommendation,
    List<String>? citations,
    String? generatedAt,
  }) {
    return SbarBrief(
      situation: situation ?? this.situation,
      background: background ?? this.background,
      assessment: assessment ?? this.assessment,
      recommendation: recommendation ?? this.recommendation,
      citations: citations ?? this.citations,
      generatedAt: generatedAt ?? this.generatedAt,
    );
  }
}

class IoTSevenDayPoint {
  final String dayLabel; // e.g., 'Mon', 'Tue'
  final int avgHeartRateBpm;
  final int minHeartRateBpm;
  final int maxHeartRateBpm;
  final int avgSpo2Percent;
  final double bodyTempC;
  final int anomalyCount;
  final bool postDoseCheckPassed;

  const IoTSevenDayPoint({
    required this.dayLabel,
    required this.avgHeartRateBpm,
    required this.minHeartRateBpm,
    required this.maxHeartRateBpm,
    required this.avgSpo2Percent,
    required this.bodyTempC,
    this.anomalyCount = 0,
    this.postDoseCheckPassed = true,
  });
}

class PatientCaseRecord {
  final String id;
  final String? linkedPatientProfileId; // Matches patientDashboardProvider ID when synced
  final String fullName;
  final int age;
  final String gender; // 'M', 'F', 'O'
  final String memberId;
  final String bloodType;
  final String allergies;
  final String emergencyContact;
  final String primaryCondition;
  final String lastSyncLabel;
  final bool isIoTShared;
  final int adherencePercent;
  final int anomaliesCount;
  final int restingHrBpm;
  final int avgSpo2Percent;
  final double bodyTempC;
  final SbarBrief sbarBrief;
  final List<IoTSevenDayPoint> sevenDayTrend;
  final List<String> attachedDocuments;

  const PatientCaseRecord({
    required this.id,
    this.linkedPatientProfileId,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.memberId,
    required this.bloodType,
    required this.allergies,
    required this.emergencyContact,
    required this.primaryCondition,
    required this.lastSyncLabel,
    this.isIoTShared = true,
    required this.adherencePercent,
    this.anomaliesCount = 0,
    required this.restingHrBpm,
    required this.avgSpo2Percent,
    required this.bodyTempC,
    required this.sbarBrief,
    required this.sevenDayTrend,
    this.attachedDocuments = const [],
  });

  String get ageGenderLabel => '$age $gender';

  String get displayHeader => '$fullName ($memberId)';

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : 'P';
  }

  PatientCaseRecord copyWith({
    String? allergies,
    String? emergencyContact,
    String? primaryCondition,
    String? lastSyncLabel,
    bool? isIoTShared,
    int? adherencePercent,
    int? anomaliesCount,
    int? restingHrBpm,
    int? avgSpo2Percent,
    double? bodyTempC,
    SbarBrief? sbarBrief,
    List<IoTSevenDayPoint>? sevenDayTrend,
    List<String>? attachedDocuments,
  }) {
    return PatientCaseRecord(
      id: id,
      linkedPatientProfileId: linkedPatientProfileId,
      fullName: fullName,
      age: age,
      gender: gender,
      memberId: memberId,
      bloodType: bloodType,
      allergies: allergies ?? this.allergies,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      primaryCondition: primaryCondition ?? this.primaryCondition,
      lastSyncLabel: lastSyncLabel ?? this.lastSyncLabel,
      isIoTShared: isIoTShared ?? this.isIoTShared,
      adherencePercent: adherencePercent ?? this.adherencePercent,
      anomaliesCount: anomaliesCount ?? this.anomaliesCount,
      restingHrBpm: restingHrBpm ?? this.restingHrBpm,
      avgSpo2Percent: avgSpo2Percent ?? this.avgSpo2Percent,
      bodyTempC: bodyTempC ?? this.bodyTempC,
      sbarBrief: sbarBrief ?? this.sbarBrief,
      sevenDayTrend: sevenDayTrend ?? this.sevenDayTrend,
      attachedDocuments: attachedDocuments ?? this.attachedDocuments,
    );
  }
}

class ConsultationQueueItem {
  final String id;
  final String caseId;
  final String? linkedAppointmentId;
  final String timeSlot;
  final String dateLabel;
  final String patientName;
  final String ageGender;
  final String memberId;
  final String reason;
  final String visitType; // 'In-Person' or 'Video Visit'
  final bool isIoTShared;
  final bool hasSbarSummary;
  final ConsultationStatus status;

  const ConsultationQueueItem({
    required this.id,
    required this.caseId,
    this.linkedAppointmentId,
    required this.timeSlot,
    required this.dateLabel,
    required this.patientName,
    required this.ageGender,
    required this.memberId,
    required this.reason,
    required this.visitType,
    this.isIoTShared = true,
    this.hasSbarSummary = true,
    this.status = ConsultationStatus.pending,
  });

  bool get isVideoVisit => visitType.toLowerCase().contains('video');

  bool get isCompleted => status == ConsultationStatus.completed;

  ConsultationQueueItem copyWith({
    ConsultationStatus? status,
    bool? isIoTShared,
    bool? hasSbarSummary,
  }) {
    return ConsultationQueueItem(
      id: id,
      caseId: caseId,
      linkedAppointmentId: linkedAppointmentId,
      timeSlot: timeSlot,
      dateLabel: dateLabel,
      patientName: patientName,
      ageGender: ageGender,
      memberId: memberId,
      reason: reason,
      visitType: visitType,
      isIoTShared: isIoTShared ?? this.isIoTShared,
      hasSbarSummary: hasSbarSummary ?? this.hasSbarSummary,
      status: status ?? this.status,
    );
  }
}

class PrescriptionMedDraft {
  final String id;
  final String medicineName;
  final String dosage;
  final String frequency; // e.g., '1 tablet daily (morning, after food)'
  final String route; // e.g., 'Oral'
  final String duration; // e.g., '30 days'
  final String scheduledTime; // e.g., '08:00 AM'
  final String purpose;
  final String warning;
  final bool triggersPostDoseCheck;

  const PrescriptionMedDraft({
    required this.id,
    required this.medicineName,
    required this.dosage,
    required this.frequency,
    this.route = 'Oral',
    required this.duration,
    required this.scheduledTime,
    this.purpose = '',
    this.warning = '',
    this.triggersPostDoseCheck = false,
  });

  String toSummaryString() {
    final dosePart = dosage.trim().isEmpty ? '' : ' ${dosage.trim()}';
    final durationPart = duration.trim().isEmpty ? '' : ' • ${duration.trim()}';
    return '${medicineName.trim()}$dosePart ($frequency$durationPart)';
  }

  PrescriptionMedDraft copyWith({
    String? medicineName,
    String? dosage,
    String? frequency,
    String? route,
    String? duration,
    String? scheduledTime,
    String? purpose,
    String? warning,
    bool? triggersPostDoseCheck,
  }) {
    return PrescriptionMedDraft(
      id: id,
      medicineName: medicineName ?? this.medicineName,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      route: route ?? this.route,
      duration: duration ?? this.duration,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      purpose: purpose ?? this.purpose,
      warning: warning ?? this.warning,
      triggersPostDoseCheck:
      triggersPostDoseCheck ?? this.triggersPostDoseCheck,
    );
  }
}

class IssuedDigitalPrescription {
  final String id;
  final String caseId;
  final String? linkedPatientProfileId;
  final String patientName;
  final String patientMemberId;
  final List<PrescriptionMedDraft> medications;
  final String recoveryInstructions;
  final String followUpLabel;
  final String doctorName;
  final String medicalRegNumber;
  final String issuedDate;

  const IssuedDigitalPrescription({
    required this.id,
    required this.caseId,
    this.linkedPatientProfileId,
    required this.patientName,
    required this.patientMemberId,
    required this.medications,
    required this.recoveryInstructions,
    required this.followUpLabel,
    required this.doctorName,
    required this.medicalRegNumber,
    required this.issuedDate,
  });
}

class IoTAlertThresholds {
  final int minHeartRateBpm;
  final int maxHeartRateBpm;
  final int minSpo2Percent;
  final double maxBodyTempC;
  final bool alertsEnabled;

  const IoTAlertThresholds({
    this.minHeartRateBpm = 55,
    this.maxHeartRateBpm = 110,
    this.minSpo2Percent = 94,
    this.maxBodyTempC = 37.8,
    this.alertsEnabled = true,
  });

  IoTAlertThresholds copyWith({
    int? minHeartRateBpm,
    int? maxHeartRateBpm,
    int? minSpo2Percent,
    double? maxBodyTempC,
    bool? alertsEnabled,
  }) {
    return IoTAlertThresholds(
      minHeartRateBpm: minHeartRateBpm ?? this.minHeartRateBpm,
      maxHeartRateBpm: maxHeartRateBpm ?? this.maxHeartRateBpm,
      minSpo2Percent: minSpo2Percent ?? this.minSpo2Percent,
      maxBodyTempC: maxBodyTempC ?? this.maxBodyTempC,
      alertsEnabled: alertsEnabled ?? this.alertsEnabled,
    );
  }
}

class DoctorPracticeSettings {
  final String doctorId;
  final String doctorName;
  final String specialty;
  final String clinicName;
  final String medicalRegNumber;
  final String medicalCouncil;
  final bool isVerified;
  final String consultationDays;
  final String morningHours;
  final String eveningHours;
  final bool videoVisitsEnabled;
  final bool inClinicVisitsEnabled;
  final int consultationFeeInr;
  final int connectedPatientCount;
  final IoTAlertThresholds alertThresholds;

  const DoctorPracticeSettings({
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.clinicName,
    required this.medicalRegNumber,
    required this.medicalCouncil,
    this.isVerified = true,
    required this.consultationDays,
    required this.morningHours,
    required this.eveningHours,
    this.videoVisitsEnabled = true,
    this.inClinicVisitsEnabled = true,
    required this.consultationFeeInr,
    required this.connectedPatientCount,
    this.alertThresholds = const IoTAlertThresholds(),
  });

  DoctorPracticeSettings copyWith({
    String? consultationDays,
    String? morningHours,
    String? eveningHours,
    bool? videoVisitsEnabled,
    bool? inClinicVisitsEnabled,
    int? consultationFeeInr,
    int? connectedPatientCount,
    IoTAlertThresholds? alertThresholds,
  }) {
    return DoctorPracticeSettings(
      doctorId: doctorId,
      doctorName: doctorName,
      specialty: specialty,
      clinicName: clinicName,
      medicalRegNumber: medicalRegNumber,
      medicalCouncil: medicalCouncil,
      isVerified: isVerified,
      consultationDays: consultationDays ?? this.consultationDays,
      morningHours: morningHours ?? this.morningHours,
      eveningHours: eveningHours ?? this.eveningHours,
      videoVisitsEnabled: videoVisitsEnabled ?? this.videoVisitsEnabled,
      inClinicVisitsEnabled:
      inClinicVisitsEnabled ?? this.inClinicVisitsEnabled,
      consultationFeeInr: consultationFeeInr ?? this.consultationFeeInr,
      connectedPatientCount:
      connectedPatientCount ?? this.connectedPatientCount,
      alertThresholds: alertThresholds ?? this.alertThresholds,
    );
  }
}