import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/doctor/doctor_shell.dart';
import 'features/patient/patient_shell.dart';
import 'providers/auth_provider.dart';

void main() {
  runApp(const ProviderScope(child: LifelongApp()));
}

class LifelongApp extends StatelessWidget {
  const LifelongApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LIFELONG',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthRoleGate(),
    );
  }
}

class AuthRoleGate extends ConsumerStatefulWidget {
  const AuthRoleGate({super.key});

  @override
  ConsumerState<AuthRoleGate> createState() => _AuthRoleGateState();
}

class _AuthRoleGateState extends ConsumerState<AuthRoleGate> {
  bool _showRegister = false;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider);

    if (!session.isAuthenticated) {
      return _showRegister
          ? RegisterScreen(
        onBackToLoginTap: () => setState(() => _showRegister = false),
      )
          : LoginScreen(
        onCreateAccountTap: () => setState(() => _showRegister = true),
      );
    }

    if (session.role == UserRole.patient) {
      return const PatientShell();
    }

    return DoctorShell(
      onSwitchToPatient: () =>
          ref.read(authProvider.notifier).switchDemoRole(),
      onLogout: () => ref.read(authProvider.notifier).logout(),
    );
  }
}