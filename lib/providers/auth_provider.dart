import 'package:flutter_riverpod/flutter_riverpod.dart';

enum UserRole { patient, doctor }

class AuthSession {
  final bool isAuthenticated;
  final UserRole role;
  final String fullName;
  final String email;
  final String memberId;

  // Patient-specific fields
  final String bloodType;
  final String allergies;
  final String emergencyContact;

  // Doctor-specific fields
  final String specialty;
  final String clinicName;
  final String medicalCouncil;
  final int experienceYears;
  final bool isVerified;

  const AuthSession({
    this.isAuthenticated = false,
    this.role = UserRole.patient,
    this.fullName = '',
    this.email = '',
    this.memberId = '',
    this.bloodType = 'O+',
    this.allergies = 'None reported',
    this.emergencyContact = '',
    this.specialty = 'Cardiology',
    this.clinicName = 'Cedars Heart Center',
    this.medicalCouncil = 'State Medical Council',
    this.experienceYears = 12,
    this.isVerified = true,
  });

  AuthSession copyWith({
    bool? isAuthenticated,
    UserRole? role,
    String? fullName,
    String? email,
    String? memberId,
    String? bloodType,
    String? allergies,
    String? emergencyContact,
    String? specialty,
    String? clinicName,
    String? medicalCouncil,
    int? experienceYears,
    bool? isVerified,
  }) {
    return AuthSession(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      role: role ?? this.role,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      memberId: memberId ?? this.memberId,
      bloodType: bloodType ?? this.bloodType,
      allergies: allergies ?? this.allergies,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      specialty: specialty ?? this.specialty,
      clinicName: clinicName ?? this.clinicName,
      medicalCouncil: medicalCouncil ?? this.medicalCouncil,
      experienceYears: experienceYears ?? this.experienceYears,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

class AuthNotifier extends Notifier<AuthSession> {
  @override
  AuthSession build() => const AuthSession();

  void login({
    required String email,
    required UserRole role,
    String? registrationNumber,
    String? medicalCouncil,
  }) {
    final normalizedEmail = email.trim().isEmpty
        ? (role == UserRole.patient
        ? 'gaffh@lifelong.health'
        : 'dr.jenkins@lifelong.health')
        : email.trim();

    if (role == UserRole.patient) {
      state = AuthSession(
        isAuthenticated: true,
        role: UserRole.patient,
        fullName: 'Gaffh',
        email: normalizedEmail,
        memberId: 'LL-84920',
        bloodType: 'O+',
        allergies: 'Penicillin (mild)',
        emergencyContact: 'Jordan Lin (+91 98765 43210)',
      );
    } else {
      final normalizedRegId =
      (registrationNumber == null || registrationNumber.trim().isEmpty)
          ? 'NMC-49201'
          : registrationNumber.trim().toUpperCase();
      final normalizedCouncil =
      (medicalCouncil == null || medicalCouncil.trim().isEmpty)
          ? 'State Medical Council'
          : medicalCouncil.trim();

      state = AuthSession(
        isAuthenticated: true,
        role: UserRole.doctor,
        fullName: 'Dr. Sarah Jenkins',
        email: normalizedEmail,
        memberId: normalizedRegId,
        specialty: 'Cardiology',
        clinicName: 'Cedars Heart Center',
        medicalCouncil: normalizedCouncil,
        experienceYears: 12,
        isVerified: true,
      );
    }
  }

  void registerPatient({
    required String fullName,
    required String email,
    required String bloodType,
    required String allergies,
    required String emergencyContact,
  }) {
    final generatedId =
        'LL-${10000 + (DateTime.now().millisecondsSinceEpoch % 89999)}';

    state = AuthSession(
      isAuthenticated: true,
      role: UserRole.patient,
      fullName: fullName.trim(),
      email: email.trim(),
      memberId: generatedId,
      bloodType: bloodType,
      allergies: allergies.trim().isEmpty ? 'None reported' : allergies.trim(),
      emergencyContact: emergencyContact.trim(),
    );
  }

  void registerDoctor({
    required String fullName,
    required String email,
    required String registrationNumber,
    required String specialty,
    required String clinicName,
    required int experienceYears,
    String medicalCouncil = 'State Medical Council',
  }) {
    state = AuthSession(
      isAuthenticated: true,
      role: UserRole.doctor,
      fullName: fullName.trim().startsWith('Dr.')
          ? fullName.trim()
          : 'Dr. ${fullName.trim()}',
      email: email.trim(),
      memberId: registrationNumber.trim().toUpperCase(),
      specialty: specialty,
      clinicName: clinicName.trim(),
      medicalCouncil: medicalCouncil.trim().isEmpty
          ? 'State Medical Council'
          : medicalCouncil.trim(),
      experienceYears: experienceYears,
      isVerified: true,
    );
  }

  /// Instant toggle for live viva / interview demonstrations
  void switchDemoRole() {
    final targetRole =
    state.role == UserRole.patient ? UserRole.doctor : UserRole.patient;
    login(email: state.email, role: targetRole);
  }

  void logout() {
    state = const AuthSession();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthSession>(
  AuthNotifier.new,
);