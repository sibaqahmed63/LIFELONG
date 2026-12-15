import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final VoidCallback onBackToLoginTap;

  const RegisterScreen({
    super.key,
    required this.onBackToLoginTap,
  });

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  UserRole _selectedRole = UserRole.patient;
  bool _obscurePassword = true;

  // Shared Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Patient Controllers
  String _bloodType = 'O+';
  final _allergiesController = TextEditingController();
  final _emergencyContactController = TextEditingController();

  // Doctor Controllers
  final _regNumberController = TextEditingController();
  String _specialty = 'Cardiology';
  final _clinicController = TextEditingController();
  final _experienceController = TextEditingController(text: '5');

  static const _bloodTypes = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];
  static const _specialties = [
    'Cardiology',
    'General Care',
    'Dermatology',
    'Pediatrics',
    'Pulmonology',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _allergiesController.dispose();
    _emergencyContactController.dispose();
    _regNumberController.dispose();
    _clinicController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();

    if (name.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name and email.')),
      );
      return;
    }

    if (_selectedRole == UserRole.patient) {
      ref.read(authProvider.notifier).registerPatient(
        fullName: name,
        email: email,
        bloodType: _bloodType,
        allergies: _allergiesController.text,
        emergencyContact: _emergencyContactController.text.isEmpty
            ? 'Not provided'
            : _emergencyContactController.text,
      );
    } else {
      ref.read(authProvider.notifier).registerDoctor(
        fullName: name,
        email: email,
        registrationNumber: _regNumberController.text.isEmpty
            ? 'NMC-PENDING'
            : _regNumberController.text,
        specialty: _specialty,
        clinicName: _clinicController.text.isEmpty
            ? 'LIFELONG Partner Clinic'
            : _clinicController.text,
        experienceYears: int.tryParse(_experienceController.text) ?? 5,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.softMint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.health_and_safety_rounded,
                            color: AppColors.primaryTeal,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Create LIFELONG Account',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontSize: 18),
                              ),
                              Text(
                                _selectedRole == UserRole.patient
                                    ? 'Set up your digital Medical ID'
                                    : 'Apply for verified provider access',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Role Selector
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.subtleSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _RoleTab(
                              label: 'Patient Profile',
                              isSelected: _selectedRole == UserRole.patient,
                              onTap: () => setState(
                                    () => _selectedRole = UserRole.patient,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _RoleTab(
                              label: 'Doctor Portal',
                              isSelected: _selectedRole == UserRole.doctor,
                              onTap: () => setState(
                                    () => _selectedRole = UserRole.doctor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Shared Fields
                    _FieldLabel(
                      _selectedRole == UserRole.patient
                          ? 'Full Name'
                          : 'Doctor Full Name',
                    ),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: _selectedRole == UserRole.patient
                            ? 'e.g., Gaffh'
                            : 'e.g., Dr. Sarah Jenkins',
                      ),
                    ),
                    const SizedBox(height: 12),

                    const _FieldLabel('Email Address'),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'name@lifelong.health',
                      ),
                    ),
                    const SizedBox(height: 12),

                    const _FieldLabel('Password'),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: 'Create a strong password',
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
                    const SizedBox(height: 14),

                    // Role-Specific Form Fields
                    if (_selectedRole == UserRole.patient) ...[
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FieldLabel('Blood Type'),
                                DropdownButtonFormField<String>(
                                  value: _bloodType,
                                  items: _bloodTypes
                                      .map(
                                        (b) => DropdownMenuItem(
                                      value: b,
                                      child: Text(b),
                                    ),
                                  )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _bloodType = val);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FieldLabel('Known Allergies'),
                                TextField(
                                  controller: _allergiesController,
                                  decoration: const InputDecoration(
                                    hintText: 'e.g., Penicillin',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const _FieldLabel('Emergency Contact (Name & Phone)'),
                      TextField(
                        controller: _emergencyContactController,
                        decoration: const InputDecoration(
                          hintText: 'e.g., Jordan Lin (+91 98765 43210)',
                        ),
                      ),
                    ] else ...[
                      const _FieldLabel('Medical Registration Number (NMC / State)'),
                      TextField(
                        controller: _regNumberController,
                        decoration: const InputDecoration(
                          hintText: 'e.g., NMC-49201',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FieldLabel('Specialty'),
                                DropdownButtonFormField<String>(
                                  value: _specialty,
                                  items: _specialties
                                      .map(
                                        (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(
                                        s,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _specialty = val);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FieldLabel('Exp. (Yrs)'),
                                TextField(
                                  controller: _experienceController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    hintText: '12',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const _FieldLabel('Clinic / Hospital Affiliation'),
                      TextField(
                        controller: _clinicController,
                        decoration: const InputDecoration(
                          hintText: 'e.g., Cedars Heart Center',
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),

                    // Submit Button
                    LifelongButton(
                      label: _selectedRole == UserRole.patient
                          ? 'Generate Medical ID & Continue'
                          : 'Submit Credentials & Enter Portal',
                      onPressed: _handleRegister,
                    ),
                    const SizedBox(height: 14),

                    // Back to Login
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontSize: 13),
                        ),
                        GestureDetector(
                          onTap: widget.onBackToLoginTap,
                          child: const Text(
                            'Sign in',
                            style: TextStyle(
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}

class _RoleTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleTab({
    required this.label,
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
        alignment: Alignment.center,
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
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color:
            isSelected ? AppColors.primaryTeal : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}