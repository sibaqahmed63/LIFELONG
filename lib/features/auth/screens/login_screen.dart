import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/status_pill.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final VoidCallback onCreateAccountTap;

  const LoginScreen({
    super.key,
    required this.onCreateAccountTap,
  });

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _regIdController = TextEditingController();

  UserRole _selectedRole = UserRole.patient;
  String _selectedCouncil = 'State Medical Council';
  bool _obscurePassword = true;
  bool _isVerifying = false;
  String? _regIdError;

  static const _medicalCouncils = [
    'State Medical Council',
    'National Medical Commission (NMC)',
    'Madhya Pradesh Medical Council',
    'Maharashtra Medical Council',
    'Delhi Medical Council',
    'Karnataka Medical Council',
    'Tamil Nadu Medical Council',
  ];

  static final _regIdPattern = RegExp(r'^[A-Za-z0-9][A-Za-z0-9\-/ ]{3,18}[A-Za-z0-9]$');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _regIdController.dispose();
    super.dispose();
  }

  void _selectRole(UserRole role) {
    if (_isVerifying || _selectedRole == role) return;
    setState(() {
      _selectedRole = role;
      _regIdError = null;
    });
  }

  Future<void> _handleLogin() async {
    if (_isVerifying) return;

    if (_selectedRole == UserRole.patient) {
      ref.read(authProvider.notifier).login(
        email: _emailController.text,
        role: UserRole.patient,
      );
      return;
    }

    final rawReg = _regIdController.text.trim();
    if (rawReg.isNotEmpty && !_regIdPattern.hasMatch(rawReg)) {
      setState(() {
        _regIdError = 'Enter a valid Reg ID (5–20 chars, e.g., NMC-49201).';
      });
      return;
    }

    setState(() {
      _regIdError = null;
      _isVerifying = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    ref.read(authProvider.notifier).login(
      email: _emailController.text,
      role: UserRole.doctor,
      registrationNumber: rawReg.isEmpty ? 'NMC-49201' : rawReg,
      medicalCouncil: _selectedCouncil,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDoctor = _selectedRole == UserRole.doctor;

    final authCard = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Brand Mark
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.softMint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isDoctor
                  ? Icons.medical_services_rounded
                  : Icons.health_and_safety_rounded,
              color: AppColors.primaryTeal,
              size: 30,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isDoctor ? 'LIFELONG • PROVIDER' : 'LIFELONG',
            style: const TextStyle(
              color: AppColors.primaryTeal,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isDoctor ? 'Provider Portal Sign In' : 'Sign in to LIFELONG',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontSize: 22,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            isDoctor
                ? 'Verify your registration to access patient queues, AI SBAR briefs, and digital prescriptions.'
                : 'Access your appointments, records, and daily reminders.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),

          // Role Selector (Patient vs Doctor)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.subtleSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _RoleOption(
                    label: 'Patient',
                    icon: Icons.person_outline_rounded,
                    isSelected: !isDoctor,
                    onTap: () => _selectRole(UserRole.patient),
                  ),
                ),
                Expanded(
                  child: _RoleOption(
                    label: 'Doctor',
                    icon: Icons.medical_services_outlined,
                    isSelected: isDoctor,
                    onTap: () => _selectRole(UserRole.doctor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Email Input
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              isDoctor ? 'Professional Email' : 'Email',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _emailController,
            enabled: !_isVerifying,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: isDoctor
                  ? 'dr.jenkins@lifelong.health'
                  : 'gaffh@lifelong.health',
            ),
          ),
          const SizedBox(height: 14),

          // Password Input
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Password',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _passwordController,
            enabled: !_isVerifying,
            obscureText: _obscurePassword,
            textInputAction:
            isDoctor ? TextInputAction.next : TextInputAction.done,
            onSubmitted: isDoctor ? null : (_) => _handleLogin(),
            decoration: InputDecoration(
              hintText: '••••••••',
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => setState(
                      () => _obscurePassword = !_obscurePassword,
                ),
              ),
            ),
          ),

          // Doctor Verification Section (Phase 4)
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: !isDoctor
                ? const SizedBox.shrink()
                : Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softMint.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.mintBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 16,
                          color: AppColors.primaryTeal,
                        ),
                        Text(
                          'Clinical Credential Verification',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryTealDark,
                          ),
                        ),
                        StatusPill(
                          label: 'NMC Ready',
                          variant: PillVariant.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Medical Council',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _selectedCouncil,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        fillColor: AppColors.cardSurface,
                        filled: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      items: _medicalCouncils
                          .map(
                            (council) => DropdownMenuItem<String>(
                          value: council,
                          child: Text(
                            council,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      )
                          .toList(),
                      onChanged: _isVerifying
                          ? null
                          : (val) {
                        if (val != null) {
                          setState(() => _selectedCouncil = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Registration ID',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _regIdController,
                      enabled: !_isVerifying,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleLogin(),
                      onChanged: (_) {
                        if (_regIdError != null) {
                          setState(() => _regIdError = null);
                        }
                      },
                      decoration: InputDecoration(
                        fillColor: AppColors.cardSurface,
                        filled: true,
                        hintText: 'NMC-49201',
                        errorText: _regIdError,
                        prefixIcon: const Icon(
                          Icons.badge_outlined,
                          size: 19,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Leave blank for quick demo access (NMC-49201). Entered ID syncs across Rx sign-off, 2nd Opinions, and Practice Settings.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (_isVerifying) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryTeal,
                    ),
                  ),
                  SizedBox(width: 9),
                  Flexible(
                    child: Text(
                      'Verifying council registration...',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryTealDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 18),

          // Login CTA
          LifelongButton(
            label: isDoctor
                ? (_isVerifying
                ? 'Verifying Credentials...'
                : 'Verify & Enter Doctor Portal')
                : 'Login as Patient',
            leadingIcon: isDoctor
                ? Icons.verified_user_outlined
                : Icons.login_rounded,
            onPressed: _isVerifying ? null : _handleLogin,
          ),
          const SizedBox(height: 10),

          // Forgot Password
          TextButton(
            onPressed: _isVerifying
                ? null
                : () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Password reset link will be sent via backend auth.',
                  ),
                ),
              );
            },
            child: const Text(
              'Forgot Password?',
              style: TextStyle(
                color: AppColors.primaryTeal,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Divider(color: AppColors.borderLight, height: 18),

          // Create Account Trigger
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                isDoctor ? 'New clinician? ' : 'New to LIFELONG? ',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                ),
              ),
              GestureDetector(
                onTap: _isVerifying ? null : widget.onCreateAccountTap,
                child: Text(
                  isDoctor ? 'Register provider account' : 'Create an account',
                  style: const TextStyle(
                    color: AppColors.primaryTeal,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;

            return Center(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: isWide
                    ? ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 940),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 10,
                        child: _PortalHighlightsPanel(isDoctor: isDoctor),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        flex: 11,
                        child: authCard,
                      ),
                    ],
                  ),
                )
                    : ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: authCard,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PortalHighlightsPanel extends StatelessWidget {
  final bool isDoctor;

  const _PortalHighlightsPanel({required this.isDoctor});

  @override
  Widget build(BuildContext context) {
    final highlights = isDoctor
        ? const [
      (
      Icons.verified_outlined,
      'Verified Provider Identity',
      'Display NMC or State Medical Council credentials on every signed prescription and second opinion.',
      ),
      (
      Icons.analytics_outlined,
      'AI Clinical SBAR Briefs',
      'Review structured Situation, Background, Assessment & Recommendation summaries before each visit.',
      ),
      (
      Icons.monitor_heart_outlined,
      'Live ESP32 Telemetry & Rx Sync',
      'Inspect 7-day HR/SpO₂/temp trends and push medication reminders directly to the patient app.',
      ),
    ]
        : const [
      (
      Icons.event_available_outlined,
      'Seamless Appointments',
      'Book in-clinic or video consultations and keep family profiles organized in one portal.',
      ),
      (
      Icons.sensors_rounded,
      'Connected Vitals Tracking',
      'Share live ESP32 heart rate, SpO₂, and temperature trends securely with your doctor.',
      ),
      (
      Icons.medication_outlined,
      'Digital Rx & Reminders',
      'Receive signed digital prescriptions and automated daily medication schedules.',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.primaryTealDark,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryTealDark.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isDoctor ? 'CLINICIAN WORKSPACE' : 'PATIENT CARE PORTAL',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isDoctor
                ? 'One workspace for queues, SBAR reviews & signed digital Rx.'
                : 'Your vitals, records, and doctor care plans in sync.',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              height: 1.24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isDoctor
                ? 'UI-first verification uses demo council checks today and maps straight to backend RBAC + JWT role claims next.'
                : 'Built for both mobile and web with real-time updates from your connected care team.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          ...highlights.map(
                (item) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(item.$1, color: Colors.white, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$2,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.$3,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 12.5,
                            height: 1.38,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cardSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color:
              isSelected ? AppColors.primaryTeal : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.primaryTeal
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}