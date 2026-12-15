import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/patient/patient_shell.dart';
import 'providers/auth_provider.dart';
import 'shared/widgets/lifelong_app_bar.dart';
import 'shared/widgets/lifelong_button.dart';
import 'shared/widgets/lifelong_card.dart';
import 'shared/widgets/status_pill.dart';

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

    return _DoctorPlaceholderShell(session: session);
  }
}

/// Temporary Doctor placeholder—replaced by full DoctorShell in Step 7
class _DoctorPlaceholderShell extends ConsumerWidget {
  final AuthSession session;

  const _DoctorPlaceholderShell({required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const LifelongAppBar(
        trailingAction: StatusPill(
          label: 'Doctor Portal',
          variant: PillVariant.success,
          showDot: true,
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: LifelongCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Signed in as ${session.fullName}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Reg ID: ${session.memberId} • ${session.specialty} • ${session.clinicName}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    session.email,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  LifelongButton(
                    label: 'Switch to Patient Side (Demo)',
                    variant: LifelongButtonVariant.outlined,
                    leadingIcon: Icons.swap_horiz_rounded,
                    onPressed: () =>
                        ref.read(authProvider.notifier).switchDemoRole(),
                  ),
                  const SizedBox(height: 10),
                  LifelongButton(
                    label: 'Sign Out',
                    variant: LifelongButtonVariant.dangerOutlined,
                    leadingIcon: Icons.logout_rounded,
                    onPressed: () => ref.read(authProvider.notifier).logout(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}