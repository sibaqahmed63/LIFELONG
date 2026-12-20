import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/patient_models.dart';
import 'auth_provider.dart';

class PatientDashboardState {
  final List<FamilyMemberProfile> familyProfiles;
  final String activeProfileId;
  final Map<String, IoTVitalsSnapshot> vitalsByProfile;
  final List<MedicineReminder> reminders;
  final List<AppointmentItem> appointments;
  final List<PrescriptionDoc> prescriptions;

  const PatientDashboardState({
    required this.familyProfiles,
    required this.activeProfileId,
    required this.vitalsByProfile,
    required this.reminders,
    required this.appointments,
    required this.prescriptions,
  });

  FamilyMemberProfile get activeProfile {
    return familyProfiles.firstWhere(
          (p) => p.id == activeProfileId,
      orElse: () => familyProfiles.first,
    );
  }

  IoTVitalsSnapshot get activeVitals {
    return vitalsByProfile[activeProfileId] ??
        IoTVitalsSnapshot(
          heartRateBpm: 72,
          spo2Percent: 98,
          bodyTempC: 36.8,
          recordedAt: DateTime.now(),
        );
  }

  List<MedicineReminder> get activeReminders =>
      reminders.where((r) => r.profileId == activeProfileId).toList();

  List<AppointmentItem> get activeAppointments =>
      appointments.where((a) => a.profileId == activeProfileId).toList();

  List<PrescriptionDoc> get activePrescriptions =>
      prescriptions.where((p) => p.profileId == activeProfileId).toList();

  PatientDashboardState copyWith({
    List<FamilyMemberProfile>? familyProfiles,
    String? activeProfileId,
    Map<String, IoTVitalsSnapshot>? vitalsByProfile,
    List<MedicineReminder>? reminders,
    List<AppointmentItem>? appointments,
    List<PrescriptionDoc>? prescriptions,
  }) {
    return PatientDashboardState(
      familyProfiles: familyProfiles ?? this.familyProfiles,
      activeProfileId: activeProfileId ?? this.activeProfileId,
      vitalsByProfile: vitalsByProfile ?? this.vitalsByProfile,
      reminders: reminders ?? this.reminders,
      appointments: appointments ?? this.appointments,
      prescriptions: prescriptions ?? this.prescriptions,
    );
  }
}

class PatientDashboardNotifier extends Notifier<PatientDashboardState> {
  @override
  PatientDashboardState build() {
    ref.listen<AuthSession>(
      authProvider,
          (_, next) => _syncFromAuthSession(next),
    );

    final auth = ref.read(authProvider);
    final isPatientAuth = auth.isAuthenticated && auth.role == UserRole.patient;
    final selfName = isPatientAuth && auth.fullName.trim().isNotEmpty
        ? auth.fullName.trim()
        : 'Gaffh';
    final selfMemberId = isPatientAuth && auth.memberId.trim().isNotEmpty
        ? auth.memberId.trim()
        : 'LL-84920';
    final selfBloodType = isPatientAuth && auth.bloodType.trim().isNotEmpty
        ? auth.bloodType.trim()
        : 'O+';
    final selfAllergies = isPatientAuth && auth.allergies.trim().isNotEmpty
        ? auth.allergies.trim()
        : 'Penicillin';
    final selfEmergencyContact =
    isPatientAuth && auth.emergencyContact.trim().isNotEmpty
        ? auth.emergencyContact.trim()
        : 'Jordan Lin (+91 98765 43210)';

    const selfId = 'profile_self';
    const motherId = 'profile_mother';
    const fatherId = 'profile_father';

    return PatientDashboardState(
      activeProfileId: selfId,
      familyProfiles: [
        FamilyMemberProfile(
          id: selfId,
          name: selfName,
          relationship: 'Self',
          memberId: selfMemberId,
          bloodType: selfBloodType,
          allergies: selfAllergies,
          emergencyContact: selfEmergencyContact,
          consentActive: true,
        ),
        const FamilyMemberProfile(
          id: motherId,
          name: 'Sarah',
          relationship: 'Mother',
          memberId: 'LL-84921',
          bloodType: 'A+',
          allergies: 'Sulfa drugs',
          emergencyContact: 'Gaffh (+91 98260 11223)',
          consentActive: true,
        ),
        const FamilyMemberProfile(
          id: fatherId,
          name: 'David',
          relationship: 'Father',
          memberId: 'LL-84922',
          bloodType: 'O+',
          allergies: 'None reported',
          emergencyContact: 'Gaffh (+91 98260 11223)',
          consentActive: true,
        ),
      ],
      vitalsByProfile: {
        selfId: IoTVitalsSnapshot(
          heartRateBpm: 72,
          spo2Percent: 98,
          bodyTempC: 36.8,
          isDeviceConnected: true,
          batteryPercent: 86,
          motionSteady: true,
          recordedAt: DateTime.now(),
        ),
        motherId: IoTVitalsSnapshot(
          heartRateBpm: 78,
          spo2Percent: 97,
          bodyTempC: 36.9,
          isDeviceConnected: true,
          batteryPercent: 74,
          motionSteady: true,
          recordedAt: DateTime.now(),
        ),
        fatherId: IoTVitalsSnapshot(
          heartRateBpm: 68,
          spo2Percent: 96,
          bodyTempC: 36.6,
          isDeviceConnected: false,
          batteryPercent: 42,
          motionSteady: true,
          recordedAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      },
      reminders: const [
        MedicineReminder(
          id: 'rem_1',
          profileId: selfId,
          medicineName: 'Vitamin D3',
          dosage: '1000 IU',
          instruction: '1 capsule with breakfast',
          scheduledTime: '08:00 AM',
          isTaken: true,
        ),
        MedicineReminder(
          id: 'rem_2',
          profileId: selfId,
          medicineName: 'Omega-3 Fish Oil',
          dosage: '500 mg',
          instruction: '1 softgel with lunch',
          scheduledTime: '01:00 PM',
          isTaken: false,
        ),
        MedicineReminder(
          id: 'rem_3',
          profileId: selfId,
          medicineName: 'Metoprolol Tartrate',
          dosage: '25 mg',
          instruction: '1 tablet after dinner',
          scheduledTime: '08:00 PM',
          isTaken: false,
          triggersPostDoseCheck: true,
          postDoseCheckNote: 'Post-Dose IoT Check in 60 min',
        ),
        MedicineReminder(
          id: 'rem_4',
          profileId: motherId,
          medicineName: 'Telmisartan',
          dosage: '40 mg',
          instruction: '1 tablet every morning',
          scheduledTime: '08:30 AM',
          isTaken: true,
          triggersPostDoseCheck: true,
          postDoseCheckNote: '60-min post-dose check completed (78 bpm)',
        ),
        MedicineReminder(
          id: 'rem_5',
          profileId: fatherId,
          medicineName: 'Atorvastatin',
          dosage: '10 mg',
          instruction: '1 tablet at bedtime',
          scheduledTime: '09:30 PM',
          isTaken: false,
        ),
      ],
      appointments: const [
        AppointmentItem(
          id: 'apt_1',
          profileId: selfId,
          doctorName: 'Dr. Sarah Jenkins',
          specialty: 'Cardiology',
          clinicName: 'Cedars Heart Center',
          dateLabel: 'Mon, Dec 8',
          timeSlot: '10:30 AM',
          visitType: 'In-Person',
          shareIoTAndSbar: true,
        ),
        AppointmentItem(
          id: 'apt_2',
          profileId: motherId,
          doctorName: 'Dr. Marcus Vance',
          specialty: 'General Care',
          clinicName: 'Metro Wellness Clinic',
          dateLabel: 'Wed, Dec 10',
          timeSlot: '04:00 PM',
          visitType: 'Video Visit',
          shareIoTAndSbar: true,
        ),
      ],
      prescriptions: const [
        PrescriptionDoc(
          id: 'rx_1',
          profileId: selfId,
          title: 'Cardiology Follow-Up Rx',
          doctorName: 'Dr. Sarah Jenkins',
          clinicName: 'Cedars Heart Center',
          issueDate: 'Nov 28, 2026',
          fileType: 'PDF',
          notes:
          'Continue Metoprolol 25mg daily after evening meal. Record resting vitals 60 mins post-dose.',
          parsedMedications: [
            'Metoprolol Tartrate 25 mg (1x Daily)',
            'Omega-3 Fish Oil 500 mg (1x Daily)',
            'Vitamin D3 1000 IU (1x Daily)',
          ],
          vitalCrossCheckAlert:
          'Metoprolol lowers resting heart rate. Hold dose and consult Dr. Jenkins if resting HR drops below 55 bpm.',
        ),
        PrescriptionDoc(
          id: 'rx_2',
          profileId: selfId,
          title: 'Annual Wellness Lab & Rx',
          doctorName: 'Dr. Marcus Vance',
          clinicName: 'Metro Wellness Clinic',
          issueDate: 'Oct 14, 2026',
          fileType: 'Image',
          notes: 'Mild Vitamin D deficiency. Supplement for 90 days.',
          parsedMedications: ['Vitamin D3 1000 IU (1x Daily)'],
        ),
        PrescriptionDoc(
          id: 'rx_3',
          profileId: motherId,
          title: 'Hypertension Maintenance',
          doctorName: 'Dr. Sarah Jenkins',
          clinicName: 'Cedars Heart Center',
          issueDate: 'Nov 19, 2026',
          fileType: 'PDF',
          notes: 'Maintain morning Telmisartan schedule and low-sodium diet.',
          parsedMedications: ['Telmisartan 40 mg (1x Morning)'],
        ),
      ],
    );
  }

  void _syncFromAuthSession(AuthSession next) {
    if (!next.isAuthenticated || next.role != UserRole.patient) return;

    final index =
    state.familyProfiles.indexWhere((p) => p.id == 'profile_self');
    if (index == -1) return;

    final current = state.familyProfiles[index];
    final nextName =
    next.fullName.trim().isNotEmpty ? next.fullName.trim() : current.name;
    final nextMemberId = next.memberId.trim().isNotEmpty
        ? next.memberId.trim()
        : current.memberId;
    final nextBloodType = next.bloodType.trim().isNotEmpty
        ? next.bloodType.trim()
        : current.bloodType;
    final nextAllergies = next.allergies.trim().isNotEmpty
        ? next.allergies.trim()
        : current.allergies;
    final nextEmergency = next.emergencyContact.trim().isNotEmpty
        ? next.emergencyContact.trim()
        : current.emergencyContact;

    if (current.name == nextName &&
        current.memberId == nextMemberId &&
        current.bloodType == nextBloodType &&
        current.allergies == nextAllergies &&
        current.emergencyContact == nextEmergency) {
      return;
    }

    final updatedProfiles = [...state.familyProfiles];
    updatedProfiles[index] = FamilyMemberProfile(
      id: current.id,
      name: nextName,
      relationship: current.relationship,
      memberId: nextMemberId,
      bloodType: nextBloodType,
      allergies: nextAllergies,
      emergencyContact: nextEmergency,
      consentActive: current.consentActive,
      medicineRemindersEnabled: current.medicineRemindersEnabled,
      postDoseChecksEnabled: current.postDoseChecksEnabled,
    );

    state = state.copyWith(familyProfiles: updatedProfiles);
  }

  void selectProfile(String profileId) {
    state = state.copyWith(activeProfileId: profileId);
  }

  void addFamilyMember(FamilyMemberProfile member) {
    state = state.copyWith(
      familyProfiles: [...state.familyProfiles, member],
      activeProfileId: member.id,
    );
  }

  void updateNotificationPreferences({
    required String profileId,
    bool? medicineRemindersEnabled,
    bool? postDoseChecksEnabled,
  }) {
    final updatedProfiles = state.familyProfiles.map((member) {
      if (member.id != profileId) return member;
      return member.copyWith(
        medicineRemindersEnabled: medicineRemindersEnabled,
        postDoseChecksEnabled: postDoseChecksEnabled,
      );
    }).toList();

    state = state.copyWith(familyProfiles: updatedProfiles);
  }

  void toggleMedicineTaken(String reminderId) {
    final updated = state.reminders.map((item) {
      if (item.id != reminderId) return item;
      final nextTaken = !item.isTaken;
      return item.copyWith(
        isTaken: nextTaken,
        postDoseCheckNote: item.triggersPostDoseCheck
            ? (nextTaken
            ? 'Active: Post-dose IoT check in 60 min'
            : 'Post-Dose IoT Check in 60 min')
            : null,
      );
    }).toList();

    state = state.copyWith(reminders: updated);
  }

  void addAppointment(AppointmentItem appointment) {
    state = state.copyWith(
      appointments: [appointment, ...state.appointments],
    );
  }

  void cancelAppointment(String appointmentId) {
    state = state.copyWith(
      appointments:
      state.appointments.where((a) => a.id != appointmentId).toList(),
    );
  }

  void addPrescription(
      PrescriptionDoc doc,
      List<MedicineReminder> extractedReminders,
      ) {
    state = state.copyWith(
      prescriptions: [doc, ...state.prescriptions],
      reminders: [...state.reminders, ...extractedReminders],
    );
  }
}

final patientDashboardProvider =
NotifierProvider<PatientDashboardNotifier, PatientDashboardState>(
  PatientDashboardNotifier.new,
);