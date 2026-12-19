class FamilyMemberProfile {
  final String id;
  final String name;
  final String relationship; // e.g., 'Self', 'Mother', 'Father'
  final String memberId;
  final String bloodType;
  final String allergies;
  final String emergencyContact;
  final bool consentActive;
  final bool medicineRemindersEnabled;
  final bool postDoseChecksEnabled;

  const FamilyMemberProfile({
    required this.id,
    required this.name,
    required this.relationship,
    required this.memberId,
    required this.bloodType,
    required this.allergies,
    required this.emergencyContact,
    this.consentActive = true,
    this.medicineRemindersEnabled = true,
    this.postDoseChecksEnabled = true,
  });

  String get displayLabel => '$name ($relationship)';

  FamilyMemberProfile copyWith({
    bool? consentActive,
    bool? medicineRemindersEnabled,
    bool? postDoseChecksEnabled,
  }) {
    return FamilyMemberProfile(
      id: id,
      name: name,
      relationship: relationship,
      memberId: memberId,
      bloodType: bloodType,
      allergies: allergies,
      emergencyContact: emergencyContact,
      consentActive: consentActive ?? this.consentActive,
      medicineRemindersEnabled:
      medicineRemindersEnabled ?? this.medicineRemindersEnabled,
      postDoseChecksEnabled:
      postDoseChecksEnabled ?? this.postDoseChecksEnabled,
    );
  }
}

class IoTVitalsSnapshot {
  final int heartRateBpm;
  final int spo2Percent;
  final double bodyTempC;
  final bool isDeviceConnected;
  final int batteryPercent;
  final bool motionSteady;
  final DateTime recordedAt;

  const IoTVitalsSnapshot({
    required this.heartRateBpm,
    required this.spo2Percent,
    required this.bodyTempC,
    this.isDeviceConnected = true,
    this.batteryPercent = 86,
    this.motionSteady = true,
    required this.recordedAt,
  });

  String get hrStatus {
    if (heartRateBpm < 55) return 'Low';
    if (heartRateBpm > 100) return 'Elevated';
    return 'Steady';
  }

  String get spo2Status => spo2Percent >= 95 ? 'Optimal' : 'Recheck';

  String get tempStatus {
    if (bodyTempC > 37.5) return 'Elevated';
    if (bodyTempC < 36.0) return 'Low';
    return 'Normal';
  }
}

class MedicineReminder {
  final String id;
  final String profileId;
  final String medicineName;
  final String dosage;
  final String instruction;
  final String scheduledTime;
  final bool isTaken;
  final bool triggersPostDoseCheck;
  final String? postDoseCheckNote;

  const MedicineReminder({
    required this.id,
    required this.profileId,
    required this.medicineName,
    required this.dosage,
    required this.instruction,
    required this.scheduledTime,
    this.isTaken = false,
    this.triggersPostDoseCheck = false,
    this.postDoseCheckNote,
  });

  MedicineReminder copyWith({
    bool? isTaken,
    String? postDoseCheckNote,
  }) {
    return MedicineReminder(
      id: id,
      profileId: profileId,
      medicineName: medicineName,
      dosage: dosage,
      instruction: instruction,
      scheduledTime: scheduledTime,
      isTaken: isTaken ?? this.isTaken,
      triggersPostDoseCheck: triggersPostDoseCheck,
      postDoseCheckNote: postDoseCheckNote ?? this.postDoseCheckNote,
    );
  }
}

class AppointmentItem {
  final String id;
  final String profileId;
  final String doctorName;
  final String specialty;
  final String clinicName;
  final String dateLabel;
  final String timeSlot;
  final String visitType; // 'In-Person' or 'Video Visit'
  final bool shareIoTAndSbar;

  const AppointmentItem({
    required this.id,
    required this.profileId,
    required this.doctorName,
    required this.specialty,
    required this.clinicName,
    required this.dateLabel,
    required this.timeSlot,
    required this.visitType,
    this.shareIoTAndSbar = true,
  });
}

class PrescriptionDoc {
  final String id;
  final String profileId;
  final String title;
  final String doctorName;
  final String clinicName;
  final String issueDate;
  final String fileType; // 'PDF' or 'Image'
  final String notes;
  final List<String> parsedMedications;
  final String? vitalCrossCheckAlert;

  const PrescriptionDoc({
    required this.id,
    required this.profileId,
    required this.title,
    required this.doctorName,
    required this.clinicName,
    required this.issueDate,
    required this.fileType,
    required this.notes,
    this.parsedMedications = const [],
    this.vitalCrossCheckAlert,
  });
}