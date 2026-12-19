import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/doctor_portal_models.dart';
import '../models/patient_models.dart';
import 'auth_provider.dart';
import 'patient_provider.dart';

class DoctorPortalState {
  final DoctorPracticeSettings practiceSettings;
  final List<ConsultationQueueItem> queue;
  final List<PatientCaseRecord> cases;
  final List<IssuedDigitalPrescription> issuedPrescriptions;
  final String patientSearchQuery;

  const DoctorPortalState({
    required this.practiceSettings,
    required this.queue,
    required this.cases,
    this.issuedPrescriptions = const [],
    this.patientSearchQuery = '',
  });

  int get totalConsults => queue.length;

  int get completedConsults =>
      queue.where((item) => item.status == ConsultationStatus.completed).length;

  int get remainingConsults =>
      queue.where((item) => item.status != ConsultationStatus.completed).length;

  List<PatientCaseRecord> get filteredCases {
    final query = patientSearchQuery.trim().toLowerCase();
    if (query.isEmpty) return cases;

    return cases.where((record) {
      return record.fullName.toLowerCase().contains(query) ||
          record.memberId.toLowerCase().contains(query) ||
          record.primaryCondition.toLowerCase().contains(query);
    }).toList();
  }

  PatientCaseRecord? caseById(String caseId) {
    for (final record in cases) {
      if (record.id == caseId) return record;
    }
    return null;
  }

  List<IssuedDigitalPrescription> prescriptionsForCase(String caseId) {
    return issuedPrescriptions.where((rx) => rx.caseId == caseId).toList();
  }

  DoctorPortalState copyWith({
    DoctorPracticeSettings? practiceSettings,
    List<ConsultationQueueItem>? queue,
    List<PatientCaseRecord>? cases,
    List<IssuedDigitalPrescription>? issuedPrescriptions,
    String? patientSearchQuery,
  }) {
    return DoctorPortalState(
      practiceSettings: practiceSettings ?? this.practiceSettings,
      queue: queue ?? this.queue,
      cases: cases ?? this.cases,
      issuedPrescriptions: issuedPrescriptions ?? this.issuedPrescriptions,
      patientSearchQuery: patientSearchQuery ?? this.patientSearchQuery,
    );
  }
}

class DoctorPortalNotifier extends Notifier<DoctorPortalState> {
  static const _doctorName = 'Dr. Sarah Jenkins';
  static const _doctorId = 'doc_1';
  static const _clinicName = 'Cedars Heart Center';
  static const _regNumber = 'NMC-49201';

  @override
  DoctorPortalState build() {
    ref.listen<PatientDashboardState>(
      patientDashboardProvider,
          (_, next) => _syncFromPatientState(next),
    );
    ref.listen<AuthSession>(
      authProvider,
          (_, next) => _syncFromAuthSession(next),
    );

    final patientState = ref.read(patientDashboardProvider);
    final auth = ref.read(authProvider);
    final isDoctorAuth = auth.isAuthenticated && auth.role == UserRole.doctor;

    FamilyMemberProfile? findProfile(String id) {
      for (final p in patientState.familyProfiles) {
        if (p.id == id) return p;
      }
      return null;
    }

    final selfProfile = findProfile('profile_self');
    final motherProfile = findProfile('profile_mother');
    final fatherProfile = findProfile('profile_father');

    final selfVitals = patientState.vitalsByProfile['profile_self'];
    final motherVitals = patientState.vitalsByProfile['profile_mother'];
    final fatherVitals = patientState.vitalsByProfile['profile_father'];

    final selfName = selfProfile?.name ?? 'Gaffh';
    final selfMemberId = selfProfile?.memberId ?? 'LL-84920';
    final motherName = motherProfile?.name ?? 'Sarah';
    final motherMemberId = motherProfile?.memberId ?? 'LL-84921';
    final fatherName = fatherProfile?.name ?? 'David';
    final fatherMemberId = fatherProfile?.memberId ?? 'LL-84922';

    final seededCases = <PatientCaseRecord>[
      PatientCaseRecord(
        id: 'case_gaffh',
        linkedPatientProfileId: 'profile_self',
        fullName: selfName,
        age: 26,
        gender: 'M',
        memberId: selfMemberId,
        bloodType: selfProfile?.bloodType ?? 'O+',
        allergies: selfProfile?.allergies ?? 'Penicillin',
        emergencyContact:
        selfProfile?.emergencyContact ?? 'Jordan Lin (+91 98765 43210)',
        primaryCondition: 'Post-viral chest tightness follow-up',
        lastSyncLabel: 'Live • 2 mins ago',
        isIoTShared: true,
        adherencePercent: 88,
        anomaliesCount: 0,
        restingHrBpm: selfVitals?.heartRateBpm ?? 72,
        avgSpo2Percent: selfVitals?.spo2Percent ?? 98,
        bodyTempC: selfVitals?.bodyTempC ?? 36.8,
        sbarBrief: const SbarBrief(
          situation:
          '26 M post-viral routine follow-up reporting occasional mild chest tightness on exertion.',
          background:
          'Family history of HTN. Uploaded Cardiology Follow-Up Rx and Annual Wellness Lab connected via vault.',
          assessment:
          '14-day resting HR: 72 bpm (range 64–78 bpm) [IoT Log #402]. SpO₂: 98.2% avg [IoT Log #405]. Temp: 36.8°C normal. Adherence: 88% [Reminder Log]. Anomalies: 0.',
          recommendation:
          'Continue Metoprolol 25 mg daily; track post-dose IoT heart rate response [IoT Check #12]; schedule 12-lead ECG if exertional symptoms persist.',
          citations: [
            'IoT Log #402',
            'IoT Log #405',
            'Reminder Log',
            'IoT Check #12',
          ],
          generatedAt: 'Updated today, 09:45 AM',
        ),
        sevenDayTrend: const [
          IoTSevenDayPoint(
            dayLabel: 'Tue',
            avgHeartRateBpm: 74,
            minHeartRateBpm: 65,
            maxHeartRateBpm: 86,
            avgSpo2Percent: 98,
            bodyTempC: 36.8,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Wed',
            avgHeartRateBpm: 71,
            minHeartRateBpm: 63,
            maxHeartRateBpm: 83,
            avgSpo2Percent: 98,
            bodyTempC: 36.7,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Thu',
            avgHeartRateBpm: 73,
            minHeartRateBpm: 64,
            maxHeartRateBpm: 85,
            avgSpo2Percent: 99,
            bodyTempC: 36.8,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Fri',
            avgHeartRateBpm: 76,
            minHeartRateBpm: 66,
            maxHeartRateBpm: 92,
            avgSpo2Percent: 97,
            bodyTempC: 36.9,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Sat',
            avgHeartRateBpm: 70,
            minHeartRateBpm: 61,
            maxHeartRateBpm: 81,
            avgSpo2Percent: 98,
            bodyTempC: 36.8,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Sun',
            avgHeartRateBpm: 69,
            minHeartRateBpm: 60,
            maxHeartRateBpm: 79,
            avgSpo2Percent: 99,
            bodyTempC: 36.7,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Mon',
            avgHeartRateBpm: 72,
            minHeartRateBpm: 64,
            maxHeartRateBpm: 84,
            avgSpo2Percent: 98,
            bodyTempC: 36.8,
          ),
        ],
        attachedDocuments: const [
          'Cardiology Follow-Up Rx',
          'Annual Wellness Lab & Rx',
        ],
      ),
      const PatientCaseRecord(
        id: 'case_priya',
        fullName: 'Priya Sharma',
        age: 42,
        gender: 'F',
        memberId: 'LL-84931',
        bloodType: 'B+',
        allergies: 'Aspirin',
        emergencyContact: 'Rohan Sharma (+91 98261 44510)',
        primaryCondition: 'Post-op arrhythmia review',
        lastSyncLabel: 'Synced • 14 mins ago',
        isIoTShared: true,
        adherencePercent: 94,
        anomaliesCount: 1,
        restingHrBpm: 84,
        avgSpo2Percent: 97,
        bodyTempC: 36.9,
        sbarBrief: SbarBrief(
          situation:
          '42 F scheduled for video follow-up to review mild post-op palpitation episodes logged overnight.',
          background:
          'Post-ablation recovery week 3. Documented Aspirin allergy. Currently taking Bisoprolol 5 mg OD.',
          assessment:
          '7-day avg HR: 84 bpm with 1 brief nocturnal tachycardia spike (116 bpm, 4 min) [IoT Log #518]. SpO₂ stable at 97.4%.',
          recommendation:
          'Review Holter upload during video consult; reinforce hydration and avoid caffeine post 4 PM.',
          citations: ['IoT Log #518', 'Post-Op Discharge Note'],
          generatedAt: 'Updated today, 10:10 AM',
        ),
        sevenDayTrend: [
          IoTSevenDayPoint(
            dayLabel: 'Tue',
            avgHeartRateBpm: 82,
            minHeartRateBpm: 71,
            maxHeartRateBpm: 98,
            avgSpo2Percent: 97,
            bodyTempC: 36.8,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Wed',
            avgHeartRateBpm: 80,
            minHeartRateBpm: 70,
            maxHeartRateBpm: 95,
            avgSpo2Percent: 98,
            bodyTempC: 36.8,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Thu',
            avgHeartRateBpm: 85,
            minHeartRateBpm: 72,
            maxHeartRateBpm: 103,
            avgSpo2Percent: 97,
            bodyTempC: 36.9,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Fri',
            avgHeartRateBpm: 88,
            minHeartRateBpm: 73,
            maxHeartRateBpm: 116,
            avgSpo2Percent: 96,
            bodyTempC: 37.0,
            anomalyCount: 1,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Sat',
            avgHeartRateBpm: 84,
            minHeartRateBpm: 72,
            maxHeartRateBpm: 99,
            avgSpo2Percent: 97,
            bodyTempC: 36.9,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Sun',
            avgHeartRateBpm: 83,
            minHeartRateBpm: 70,
            maxHeartRateBpm: 96,
            avgSpo2Percent: 98,
            bodyTempC: 36.8,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Mon',
            avgHeartRateBpm: 84,
            minHeartRateBpm: 71,
            maxHeartRateBpm: 98,
            avgSpo2Percent: 97,
            bodyTempC: 36.9,
          ),
        ],
        attachedDocuments: ['Holter_Summary_Nov.pdf', 'Discharge_Report.pdf'],
      ),
      const PatientCaseRecord(
        id: 'case_rajesh',
        fullName: 'Rajesh Kumar',
        age: 56,
        gender: 'M',
        memberId: 'LL-84940',
        bloodType: 'A+',
        allergies: 'None reported',
        emergencyContact: 'Meera Kumar (+91 98260 99012)',
        primaryCondition: 'Hypertension tracking',
        lastSyncLabel: 'Synced • 1 hr ago',
        isIoTShared: true,
        adherencePercent: 91,
        anomaliesCount: 0,
        restingHrBpm: 75,
        avgSpo2Percent: 96,
        bodyTempC: 36.7,
        sbarBrief: SbarBrief(
          situation:
          '56 M presenting for routine hypertension review and ankle swelling check on Amlodipine 5 mg.',
          background:
          'Stage 1 HTN (2-year history). Lipid panel and ECG from Nov 15 attached in portal.',
          assessment:
          '7-day resting HR steady at 75 bpm (range 68–84 bpm). SpO₂ averaging 96.4%. No febrile or hypoxic flags.',
          recommendation:
          'Evaluate Amlodipine dose reduction to 2.5 mg vs transition to Telmisartan 40 mg; monitor morning BP log.',
          citations: ['ECG_Nov15.pdf', 'Lab_Lipid_Panel.pdf'],
          generatedAt: 'Updated today, 08:30 AM',
        ),
        sevenDayTrend: [
          IoTSevenDayPoint(
            dayLabel: 'Tue',
            avgHeartRateBpm: 76,
            minHeartRateBpm: 69,
            maxHeartRateBpm: 84,
            avgSpo2Percent: 96,
            bodyTempC: 36.7,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Wed',
            avgHeartRateBpm: 74,
            minHeartRateBpm: 68,
            maxHeartRateBpm: 82,
            avgSpo2Percent: 97,
            bodyTempC: 36.7,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Thu',
            avgHeartRateBpm: 75,
            minHeartRateBpm: 68,
            maxHeartRateBpm: 83,
            avgSpo2Percent: 96,
            bodyTempC: 36.6,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Fri',
            avgHeartRateBpm: 77,
            minHeartRateBpm: 70,
            maxHeartRateBpm: 86,
            avgSpo2Percent: 96,
            bodyTempC: 36.8,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Sat',
            avgHeartRateBpm: 74,
            minHeartRateBpm: 67,
            maxHeartRateBpm: 81,
            avgSpo2Percent: 97,
            bodyTempC: 36.7,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Sun',
            avgHeartRateBpm: 73,
            minHeartRateBpm: 66,
            maxHeartRateBpm: 80,
            avgSpo2Percent: 96,
            bodyTempC: 36.6,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Mon',
            avgHeartRateBpm: 75,
            minHeartRateBpm: 68,
            maxHeartRateBpm: 83,
            avgSpo2Percent: 96,
            bodyTempC: 36.7,
          ),
        ],
        attachedDocuments: ['ECG_Nov15.pdf', 'Lab_Lipid_Panel.pdf'],
      ),
      PatientCaseRecord(
        id: 'case_sarah',
        linkedPatientProfileId: 'profile_mother',
        fullName: motherName,
        age: 54,
        gender: 'F',
        memberId: motherMemberId,
        bloodType: motherProfile?.bloodType ?? 'A+',
        allergies: motherProfile?.allergies ?? 'Sulfa drugs',
        emergencyContact:
        motherProfile?.emergencyContact ?? 'Gaffh (+91 98260 11223)',
        primaryCondition: 'Hypertension Maintenance',
        lastSyncLabel: 'Synced • 20 mins ago',
        isIoTShared: true,
        adherencePercent: 96,
        anomaliesCount: 0,
        restingHrBpm: motherVitals?.heartRateBpm ?? 78,
        avgSpo2Percent: motherVitals?.spo2Percent ?? 97,
        bodyTempC: motherVitals?.bodyTempC ?? 36.9,
        sbarBrief: const SbarBrief(
          situation:
          '54 F scheduled check-in confirming stability on morning Telmisartan 40 mg.',
          background:
          'Documented Sulfa drug allergy. Active family caregiver oversight enabled.',
          assessment:
          'Consistent morning post-dose heart rate (78 bpm avg) and SpO₂ 97%. Zero missed doses over past 7 days.',
          recommendation:
          'Maintain current Telmisartan regimen and low-sodium meal plan; re-evaluate electrolytes in 3 months.',
          citations: ['Hypertension Maintenance Rx', 'Reminder Log'],
          generatedAt: 'Updated today, 08:15 AM',
        ),
        sevenDayTrend: const [
          IoTSevenDayPoint(
            dayLabel: 'Tue',
            avgHeartRateBpm: 77,
            minHeartRateBpm: 69,
            maxHeartRateBpm: 86,
            avgSpo2Percent: 97,
            bodyTempC: 36.8,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Wed',
            avgHeartRateBpm: 78,
            minHeartRateBpm: 70,
            maxHeartRateBpm: 87,
            avgSpo2Percent: 97,
            bodyTempC: 36.9,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Thu',
            avgHeartRateBpm: 76,
            minHeartRateBpm: 68,
            maxHeartRateBpm: 85,
            avgSpo2Percent: 98,
            bodyTempC: 36.8,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Fri',
            avgHeartRateBpm: 79,
            minHeartRateBpm: 71,
            maxHeartRateBpm: 88,
            avgSpo2Percent: 97,
            bodyTempC: 36.9,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Sat',
            avgHeartRateBpm: 77,
            minHeartRateBpm: 69,
            maxHeartRateBpm: 86,
            avgSpo2Percent: 97,
            bodyTempC: 36.8,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Sun',
            avgHeartRateBpm: 78,
            minHeartRateBpm: 70,
            maxHeartRateBpm: 85,
            avgSpo2Percent: 98,
            bodyTempC: 36.8,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Mon',
            avgHeartRateBpm: 78,
            minHeartRateBpm: 70,
            maxHeartRateBpm: 87,
            avgSpo2Percent: 97,
            bodyTempC: 36.9,
          ),
        ],
        attachedDocuments: const ['Hypertension Maintenance'],
      ),
      PatientCaseRecord(
        id: 'case_david',
        linkedPatientProfileId: 'profile_father',
        fullName: fatherName,
        age: 58,
        gender: 'M',
        memberId: fatherMemberId,
        bloodType: fatherProfile?.bloodType ?? 'O+',
        allergies: fatherProfile?.allergies ?? 'None reported',
        emergencyContact:
        fatherProfile?.emergencyContact ?? 'Gaffh (+91 98260 11223)',
        primaryCondition: 'Preventive lipid & cardiac review',
        lastSyncLabel: 'Last seen • 2 hrs ago',
        isIoTShared: false,
        adherencePercent: 82,
        anomaliesCount: 0,
        restingHrBpm: fatherVitals?.heartRateBpm ?? 68,
        avgSpo2Percent: fatherVitals?.spo2Percent ?? 96,
        bodyTempC: fatherVitals?.bodyTempC ?? 36.6,
        sbarBrief: const SbarBrief(
          situation:
          '58 M preventive registry profile tracking bedtime Atorvastatin 10 mg compliance.',
          background:
          'No known drug allergies. ESP32 sensor node currently on standby.',
          assessment:
          'Baseline resting HR 68 bpm, SpO₂ 96%, afebrile (36.6°C). Mild reminder drop-off on weekends.',
          recommendation:
          'Prompt BLE sensor recharge and reinforce nightly statin routine.',
          citations: ['Baseline Registry Profile'],
          generatedAt: 'Updated yesterday, 06:00 PM',
        ),
        sevenDayTrend: const [
          IoTSevenDayPoint(
            dayLabel: 'Tue',
            avgHeartRateBpm: 69,
            minHeartRateBpm: 61,
            maxHeartRateBpm: 77,
            avgSpo2Percent: 96,
            bodyTempC: 36.6,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Wed',
            avgHeartRateBpm: 67,
            minHeartRateBpm: 60,
            maxHeartRateBpm: 76,
            avgSpo2Percent: 97,
            bodyTempC: 36.6,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Thu',
            avgHeartRateBpm: 68,
            minHeartRateBpm: 60,
            maxHeartRateBpm: 78,
            avgSpo2Percent: 96,
            bodyTempC: 36.7,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Fri',
            avgHeartRateBpm: 70,
            minHeartRateBpm: 62,
            maxHeartRateBpm: 79,
            avgSpo2Percent: 96,
            bodyTempC: 36.6,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Sat',
            avgHeartRateBpm: 67,
            minHeartRateBpm: 59,
            maxHeartRateBpm: 75,
            avgSpo2Percent: 97,
            bodyTempC: 36.5,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Sun',
            avgHeartRateBpm: 68,
            minHeartRateBpm: 60,
            maxHeartRateBpm: 76,
            avgSpo2Percent: 96,
            bodyTempC: 36.6,
          ),
          IoTSevenDayPoint(
            dayLabel: 'Mon',
            avgHeartRateBpm: 68,
            minHeartRateBpm: 61,
            maxHeartRateBpm: 77,
            avgSpo2Percent: 96,
            bodyTempC: 36.6,
          ),
        ],
        attachedDocuments: const ['Annual Lipid Baseline'],
      ),
    ];

    final seededQueue = <ConsultationQueueItem>[
      ConsultationQueueItem(
        id: 'q_1',
        caseId: 'case_gaffh',
        linkedAppointmentId: 'apt_1',
        timeSlot: '10:30 AM',
        dateLabel: 'Mon, Dec 8',
        patientName: selfName,
        ageGender: '26 M',
        memberId: selfMemberId,
        reason: 'Post-viral chest tightness follow-up',
        visitType: 'In-Person',
        isIoTShared: true,
        hasSbarSummary: true,
        status: ConsultationStatus.pending,
      ),
      const ConsultationQueueItem(
        id: 'q_2',
        caseId: 'case_priya',
        timeSlot: '11:15 AM',
        dateLabel: 'Mon, Dec 8',
        patientName: 'Priya Sharma',
        ageGender: '42 F',
        memberId: 'LL-84931',
        reason: 'Post-op arrhythmia review',
        visitType: 'Video Visit',
        isIoTShared: true,
        hasSbarSummary: true,
        status: ConsultationStatus.pending,
      ),
      const ConsultationQueueItem(
        id: 'q_3',
        caseId: 'case_rajesh',
        timeSlot: '12:00 PM',
        dateLabel: 'Mon, Dec 8',
        patientName: 'Rajesh Kumar',
        ageGender: '56 M',
        memberId: 'LL-84940',
        reason: 'Hypertension tracking',
        visitType: 'In-Person',
        isIoTShared: true,
        hasSbarSummary: true,
        status: ConsultationStatus.pending,
      ),
      ConsultationQueueItem(
        id: 'q_4',
        caseId: 'case_sarah',
        timeSlot: '09:30 AM',
        dateLabel: 'Mon, Dec 8',
        patientName: motherName,
        ageGender: '54 F',
        memberId: motherMemberId,
        reason: 'Hypertension & Telmisartan review',
        visitType: 'Video Visit',
        isIoTShared: true,
        hasSbarSummary: true,
        status: ConsultationStatus.completed,
      ),
    ];

    return DoctorPortalState(
      practiceSettings: DoctorPracticeSettings(
        doctorId: _doctorId,
        doctorName: isDoctorAuth && auth.fullName.trim().isNotEmpty
            ? auth.fullName.trim()
            : _doctorName,
        specialty: isDoctorAuth && auth.specialty.trim().isNotEmpty
            ? auth.specialty.trim()
            : 'Cardiology',
        clinicName: isDoctorAuth && auth.clinicName.trim().isNotEmpty
            ? auth.clinicName.trim()
            : _clinicName,
        medicalRegNumber: isDoctorAuth && auth.memberId.trim().isNotEmpty
            ? auth.memberId.trim()
            : _regNumber,
        medicalCouncil: isDoctorAuth && auth.medicalCouncil.trim().isNotEmpty
            ? auth.medicalCouncil.trim()
            : 'State Medical Council',
        isVerified: isDoctorAuth ? auth.isVerified : true,
        consultationDays: 'Mon – Fri',
        morningHours: '09:00 AM – 01:00 PM',
        eveningHours: '04:00 PM – 07:00 PM',
        videoVisitsEnabled: true,
        inClinicVisitsEnabled: true,
        consultationFeeInr: 800,
        connectedPatientCount: 142,
      ),
      queue: seededQueue,
      cases: seededCases,
    );
  }

  void _syncFromAuthSession(AuthSession next) {
    if (!next.isAuthenticated || next.role != UserRole.doctor) return;

    final prev = state.practiceSettings;
    final nextName =
    next.fullName.trim().isEmpty ? prev.doctorName : next.fullName.trim();
    final nextReg = next.memberId.trim().isEmpty
        ? prev.medicalRegNumber
        : next.memberId.trim();
    final nextCouncil = next.medicalCouncil.trim().isEmpty
        ? prev.medicalCouncil
        : next.medicalCouncil.trim();
    final nextSpecialty =
    next.specialty.trim().isEmpty ? prev.specialty : next.specialty.trim();
    final nextClinic = next.clinicName.trim().isEmpty
        ? prev.clinicName
        : next.clinicName.trim();

    if (prev.doctorName == nextName &&
        prev.medicalRegNumber == nextReg &&
        prev.medicalCouncil == nextCouncil &&
        prev.specialty == nextSpecialty &&
        prev.clinicName == nextClinic &&
        prev.isVerified == next.isVerified) {
      return;
    }

    state = state.copyWith(
      practiceSettings: DoctorPracticeSettings(
        doctorId: prev.doctorId,
        doctorName: nextName,
        specialty: nextSpecialty,
        clinicName: nextClinic,
        medicalRegNumber: nextReg,
        medicalCouncil: nextCouncil,
        isVerified: next.isVerified,
        consultationDays: prev.consultationDays,
        morningHours: prev.morningHours,
        eveningHours: prev.eveningHours,
        videoVisitsEnabled: prev.videoVisitsEnabled,
        inClinicVisitsEnabled: prev.inClinicVisitsEnabled,
        consultationFeeInr: prev.consultationFeeInr,
        connectedPatientCount: prev.connectedPatientCount,
        alertThresholds: prev.alertThresholds,
      ),
    );
  }

  void _syncFromPatientState(PatientDashboardState next) {
    final doctorName = state.practiceSettings.doctorName;
    var cases = [...state.cases];
    var queue = [...state.queue];
    var changed = false;

    // 1. Mirror live vitals and profile edits for linked patient cases
    for (int i = 0; i < cases.length; i++) {
      final record = cases[i];
      final linkedId = record.linkedPatientProfileId;
      if (linkedId == null) continue;

      FamilyMemberProfile? matchedProfile;
      for (final p in next.familyProfiles) {
        if (p.id == linkedId) {
          matchedProfile = p;
          break;
        }
      }
      final liveVitals = next.vitalsByProfile[linkedId];
      if (matchedProfile == null && liveVitals == null) continue;

      final nextAllergies = matchedProfile?.allergies ?? record.allergies;
      final nextEmergency =
          matchedProfile?.emergencyContact ?? record.emergencyContact;
      final nextHr = liveVitals?.heartRateBpm ?? record.restingHrBpm;
      final nextSpo2 = liveVitals?.spo2Percent ?? record.avgSpo2Percent;
      final nextTemp = liveVitals?.bodyTempC ?? record.bodyTempC;

      if (nextAllergies != record.allergies ||
          nextEmergency != record.emergencyContact ||
          nextHr != record.restingHrBpm ||
          nextSpo2 != record.avgSpo2Percent ||
          nextTemp != record.bodyTempC) {
        cases[i] = record.copyWith(
          allergies: nextAllergies,
          emergencyContact: nextEmergency,
          restingHrBpm: nextHr,
          avgSpo2Percent: nextSpo2,
          bodyTempC: nextTemp,
        );
        changed = true;
      }
    }

    // 2. Sync newly booked appointments for this doctor into the queue
    final doctorAppointments = next.appointments
        .where((apt) => apt.doctorName == doctorName)
        .toList();
    final activeAppointmentIds =
    doctorAppointments.map((apt) => apt.id).toSet();

    for (final apt in doctorAppointments) {
      final alreadyQueued =
      queue.any((item) => item.linkedAppointmentId == apt.id);
      if (alreadyQueued) continue;

      PatientCaseRecord? matchedCase;
      for (final c in cases) {
        if (c.linkedPatientProfileId == apt.profileId) {
          matchedCase = c;
          break;
        }
      }

      if (matchedCase == null) {
        FamilyMemberProfile? profile;
        for (final p in next.familyProfiles) {
          if (p.id == apt.profileId) {
            profile = p;
            break;
          }
        }
        final vitals = next.vitalsByProfile[apt.profileId];
        final createdCase = PatientCaseRecord(
          id: 'case_${apt.profileId}',
          linkedPatientProfileId: apt.profileId,
          fullName: profile?.name ?? 'Patient',
          age: 34,
          gender: 'O',
          memberId: profile?.memberId ?? 'LL-84999',
          bloodType: profile?.bloodType ?? 'O+',
          allergies: profile?.allergies ?? 'None reported',
          emergencyContact:
          profile?.emergencyContact ?? 'Primary Account Holder',
          primaryCondition: 'Booked ${apt.specialty} Consultation',
          lastSyncLabel: 'Synced • just now',
          isIoTShared: apt.shareIoTAndSbar,
          adherencePercent: 90,
          anomaliesCount: 0,
          restingHrBpm: vitals?.heartRateBpm ?? 72,
          avgSpo2Percent: vitals?.spo2Percent ?? 98,
          bodyTempC: vitals?.bodyTempC ?? 36.8,
          sbarBrief: SbarBrief(
            situation:
            '${profile?.name ?? 'Patient'} booked ${apt.visitType} for ${apt.dateLabel} at ${apt.timeSlot}.',
            background:
            'Blood group ${profile?.bloodType ?? 'O+'}; allergies: ${profile?.allergies ?? 'None reported'}.',
            assessment:
            'Resting HR ${vitals?.heartRateBpm ?? 72} bpm, SpO₂ ${vitals?.spo2Percent ?? 98}%, Temp ${(vitals?.bodyTempC ?? 36.8).toStringAsFixed(1)}°C.',
            recommendation:
            'Review attached prescriptions and confirm care plan during visit.',
            citations: const ['Booking Sync', 'ESP32 Snapshot'],
            generatedAt: 'Synced live',
          ),
          sevenDayTrend: const [
            IoTSevenDayPoint(
              dayLabel: 'Wed',
              avgHeartRateBpm: 72,
              minHeartRateBpm: 65,
              maxHeartRateBpm: 80,
              avgSpo2Percent: 98,
              bodyTempC: 36.7,
            ),
            IoTSevenDayPoint(
              dayLabel: 'Fri',
              avgHeartRateBpm: 74,
              minHeartRateBpm: 66,
              maxHeartRateBpm: 83,
              avgSpo2Percent: 98,
              bodyTempC: 36.8,
            ),
            IoTSevenDayPoint(
              dayLabel: 'Mon',
              avgHeartRateBpm: 72,
              minHeartRateBpm: 64,
              maxHeartRateBpm: 81,
              avgSpo2Percent: 98,
              bodyTempC: 36.8,
            ),
          ],
        );
        cases.add(createdCase);
        matchedCase = createdCase;
      }

      queue.insert(
        0,
        ConsultationQueueItem(
          id: 'q_${apt.id}',
          caseId: matchedCase.id,
          linkedAppointmentId: apt.id,
          timeSlot: apt.timeSlot,
          dateLabel: apt.dateLabel,
          patientName: matchedCase.fullName,
          ageGender: matchedCase.ageGenderLabel,
          memberId: matchedCase.memberId,
          reason: '${apt.specialty} consultation booking',
          visitType: apt.visitType,
          isIoTShared: apt.shareIoTAndSbar,
          hasSbarSummary: apt.shareIoTAndSbar,
          status: ConsultationStatus.pending,
        ),
      );
      changed = true;
    }

    // 3. Remove pending queue entries if the patient cancelled the appointment
    final beforeLen = queue.length;
    queue.removeWhere(
          (item) =>
      item.linkedAppointmentId != null &&
          item.status == ConsultationStatus.pending &&
          !activeAppointmentIds.contains(item.linkedAppointmentId),
    );
    if (queue.length != beforeLen) {
      changed = true;
    }

    if (changed) {
      state = state.copyWith(cases: cases, queue: queue);
    }
  }

  void setPatientSearchQuery(String query) {
    state = state.copyWith(patientSearchQuery: query);
  }

  void updateConsultationStatus(String queueId, ConsultationStatus status) {
    final updatedQueue = state.queue.map((item) {
      if (item.id != queueId) return item;
      return item.copyWith(status: status);
    }).toList();

    state = state.copyWith(queue: updatedQueue);
  }

  void issueDigitalPrescription({
    required String caseId,
    String? queueId,
    required List<PrescriptionMedDraft> medications,
    required String recoveryInstructions,
    required String followUpLabel,
  }) {
    final targetCase = state.caseById(caseId);
    if (targetCase == null || medications.isEmpty) return;

    final now = DateTime.now();
    final nowMillis = now.millisecondsSinceEpoch;
    final issueDate = DateFormat('MMM d, y').format(now);
    final settings = state.practiceSettings;
    final rxTitle = 'Digital Rx — ${settings.specialty} ($issueDate)';

    final issued = IssuedDigitalPrescription(
      id: 'drx_$nowMillis',
      caseId: targetCase.id,
      linkedPatientProfileId: targetCase.linkedPatientProfileId,
      patientName: targetCase.fullName,
      patientMemberId: targetCase.memberId,
      medications: medications,
      recoveryInstructions: recoveryInstructions.trim(),
      followUpLabel: followUpLabel.trim(),
      doctorName: settings.doctorName,
      medicalRegNumber: settings.medicalRegNumber,
      issuedDate: issueDate,
    );

    final updatedCases = state.cases.map((record) {
      if (record.id != caseId) return record;
      final medNames = medications
          .map((m) => '${m.medicineName} ${m.dosage}'.trim())
          .join(', ');
      return record.copyWith(
        attachedDocuments: [rxTitle, ...record.attachedDocuments],
        sbarBrief: record.sbarBrief.copyWith(
          recommendation:
          'Prescribed: $medNames. ${recoveryInstructions.trim()} Follow-up: ${followUpLabel.trim()}.',
          generatedAt: 'Issued $issueDate',
        ),
      );
    }).toList();

    final updatedQueue = queueId == null
        ? state.queue
        : state.queue.map((item) {
      if (item.id != queueId) return item;
      return item.copyWith(status: ConsultationStatus.completed);
    }).toList();

    state = state.copyWith(
      cases: updatedCases,
      queue: updatedQueue,
      issuedPrescriptions: [issued, ...state.issuedPrescriptions],
    );

    // Push live to the Patient Portal when the patient case is linked
    final linkedProfileId = targetCase.linkedPatientProfileId;
    if (linkedProfileId != null) {
      final warnings = medications
          .map((m) => m.warning.trim())
          .where((w) => w.isNotEmpty)
          .join(' ');

      final rxDoc = PrescriptionDoc(
        id: 'rx_doc_$nowMillis',
        profileId: linkedProfileId,
        title: rxTitle,
        doctorName: settings.doctorName,
        clinicName: settings.clinicName,
        issueDate: issueDate,
        fileType: 'PDF',
        notes:
        '${recoveryInstructions.trim()} Follow-up: ${followUpLabel.trim()}. Signed by ${settings.doctorName} (${settings.medicalRegNumber}).',
        parsedMedications: medications.map((m) => m.toSummaryString()).toList(),
        vitalCrossCheckAlert: warnings.isNotEmpty ? warnings : null,
      );

      final reminders = <MedicineReminder>[];
      for (int i = 0; i < medications.length; i++) {
        final med = medications[i];
        reminders.add(
          MedicineReminder(
            id: 'rem_drx_${nowMillis}_$i',
            profileId: linkedProfileId,
            medicineName: med.medicineName.trim(),
            dosage: med.dosage.trim().isEmpty ? '1 dose' : med.dosage.trim(),
            instruction: '${med.frequency.trim()} • ${med.route}',
            scheduledTime: med.scheduledTime,
            isTaken: false,
            triggersPostDoseCheck: med.triggersPostDoseCheck,
            postDoseCheckNote: med.triggersPostDoseCheck
                ? 'Post-Dose IoT Check in 60 min'
                : null,
          ),
        );
      }

      ref
          .read(patientDashboardProvider.notifier)
          .addPrescription(rxDoc, reminders);
    }
  }

  void updatePracticeHours({
    required String consultationDays,
    required String morningHours,
    required String eveningHours,
  }) {
    state = state.copyWith(
      practiceSettings: state.practiceSettings.copyWith(
        consultationDays: consultationDays.trim(),
        morningHours: morningHours.trim(),
        eveningHours: eveningHours.trim(),
      ),
    );
  }

  void toggleVideoVisits(bool enabled) {
    state = state.copyWith(
      practiceSettings: state.practiceSettings.copyWith(
        videoVisitsEnabled: enabled,
      ),
    );
  }

  void toggleInClinicVisits(bool enabled) {
    state = state.copyWith(
      practiceSettings: state.practiceSettings.copyWith(
        inClinicVisitsEnabled: enabled,
      ),
    );
  }

  void updateConsultationFee(int feeInr) {
    state = state.copyWith(
      practiceSettings: state.practiceSettings.copyWith(
        consultationFeeInr: feeInr,
      ),
    );
  }

  void updateAlertThresholds(IoTAlertThresholds thresholds) {
    state = state.copyWith(
      practiceSettings: state.practiceSettings.copyWith(
        alertThresholds: thresholds,
      ),
    );
  }
}

final doctorPortalProvider =
NotifierProvider<DoctorPortalNotifier, DoctorPortalState>(
  DoctorPortalNotifier.new,
);