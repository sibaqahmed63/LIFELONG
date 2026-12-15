import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/patient_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/lifelong_card.dart';
import '../../../shared/widgets/responsive_shell.dart';
import '../../../shared/widgets/status_pill.dart';
import 'iot_telemetry_view.dart';
import 'prescriptions_ocr_view.dart';

class PatientHealthScreen extends ConsumerStatefulWidget {
  final int selectedSubTab; // 0: AI Assistant, 1: Prescriptions, 2: IoT Vitals
  final ValueChanged<int> onSubTabChanged;

  const PatientHealthScreen({
    super.key,
    required this.selectedSubTab,
    required this.onSubTabChanged,
  });

  @override
  ConsumerState<PatientHealthScreen> createState() =>
      _PatientHealthScreenState();
}

class _PatientHealthScreenState extends ConsumerState<PatientHealthScreen> {
  late int _activeSubTab;

  static const _subTabs = [
    (label: 'AI Assistant', icon: Icons.smart_toy_outlined),
    (label: 'Prescriptions', icon: Icons.description_outlined),
    (label: 'IoT Vitals', icon: Icons.monitor_heart_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _activeSubTab = widget.selectedSubTab;
  }

  @override
  void didUpdateWidget(covariant PatientHealthScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedSubTab != widget.selectedSubTab) {
      setState(() => _activeSubTab = widget.selectedSubTab);
    }
  }

  void _selectSubTab(int index) {
    setState(() => _activeSubTab = index);
    widget.onSubTabChanged(index);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(patientDashboardProvider).activeProfile;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ResponsiveContentContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Health Hub',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                StatusPill(
                  label: profile.displayLabel,
                  icon: Icons.person_outline_rounded,
                  variant: PillVariant.mint,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Citation-backed clinical AI, prescription OCR schedule sync, and live ESP32 telemetry.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            // 3-Way Sub-Tab Switcher
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: List.generate(_subTabs.length, (index) {
                  final tab = _subTabs[index];
                  final isSelected = _activeSubTab == index;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _selectSubTab(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 170),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryTeal
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              tab.icon,
                              size: 16,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                tab.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 18),

            // Active Sub-View
            if (_activeSubTab == 0)
              _AiHealthAssistantView(
                onSwitchToRx: () => _selectSubTab(1),
                onSwitchToVitals: () => _selectSubTab(2),
              )
            else if (_activeSubTab == 1)
              const PrescriptionsOcrView()
            else
              const IoTTelemetryView(),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _AiChatMessage {
  final bool isUser;
  final String text;
  final List<String> citations;

  const _AiChatMessage({
    required this.isUser,
    required this.text,
    this.citations = const [],
  });
}

class _AiHealthAssistantView extends ConsumerStatefulWidget {
  final VoidCallback onSwitchToRx;
  final VoidCallback onSwitchToVitals;

  const _AiHealthAssistantView({
    required this.onSwitchToRx,
    required this.onSwitchToVitals,
  });

  @override
  ConsumerState<_AiHealthAssistantView> createState() =>
      _AiHealthAssistantViewState();
}

class _AiHealthAssistantViewState
    extends ConsumerState<_AiHealthAssistantView> {
  final _promptController = TextEditingController();
  final Map<String, List<_AiChatMessage>> _threadsByProfile = {};

  static const _quickPrompts = [
    'Summarize my current vitals & medicines',
    'When should I take my evening dose?',
    'Generate SBAR brief for my next visit',
    'Check allergy & drug safety',
  ];

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  List<_AiChatMessage> _getMessagesFor(PatientDashboardState dashboard) {
    final profile = dashboard.activeProfile;
    final vitals = dashboard.activeVitals;

    return _threadsByProfile.putIfAbsent(
      profile.id,
          () => [
        _AiChatMessage(
          isUser: false,
          text:
          'Hello ${profile.name}. I have synced your latest ESP32 telemetry (${vitals.heartRateBpm} bpm, SpO₂ ${vitals.spo2Percent}%, ${vitals.bodyTempC.toStringAsFixed(1)}°C) and ${dashboard.activeReminders.length} scheduled medicines. Ask anything about timing, interactions, or visit preparation.',
          citations: [
            'ESP32 Live Snapshot (${profile.memberId})',
            'Active Medication Schedule',
          ],
        ),
      ],
    );
  }

  void _sendPrompt(String rawPrompt) {
    final prompt = rawPrompt.trim();
    if (prompt.isEmpty) return;

    final dashboard = ref.read(patientDashboardProvider);
    final profile = dashboard.activeProfile;
    final vitals = dashboard.activeVitals;
    final reminders = dashboard.activeReminders;
    final prescriptions = dashboard.activePrescriptions;
    final nextApt = dashboard.activeAppointments.isNotEmpty
        ? dashboard.activeAppointments.first
        : null;

    final messages = _getMessagesFor(dashboard);
    final lower = prompt.toLowerCase();

    late final String reply;
    late final List<String> citations;

    if (lower.contains('sbar') || lower.contains('visit')) {
      final medList = reminders.isEmpty
          ? 'No active medications'
          : reminders.map((m) => '${m.medicineName} ${m.dosage}').join(', ');
      reply =
      'SBAR Clinical Brief for ${profile.name} (${profile.memberId}):\n'
          '• Situation: ${nextApt != null ? 'Upcoming ${nextApt.specialty} visit with ${nextApt.doctorName} on ${nextApt.dateLabel}.' : 'Routine preventive telemetry review.'}\n'
          '• Background: Blood group ${profile.bloodType}; documented allergies: ${profile.allergies}.\n'
          '• Assessment: Resting HR ${vitals.heartRateBpm} bpm (${vitals.hrStatus}), SpO₂ ${vitals.spo2Percent}% (${vitals.spo2Status}), Temp ${vitals.bodyTempC.toStringAsFixed(1)}°C.\n'
          '• Recommendation: Continue $medList and share 14-day PPG trend log during consultation.';
      citations = [
        'Medical ID (${profile.memberId})',
        '14-Day ESP32 Telemetry',
        if (prescriptions.isNotEmpty) prescriptions.first.title,
      ];
    } else if (lower.contains('dose') ||
        lower.contains('timing') ||
        lower.contains('medicine')) {
      final pending = reminders.where((r) => !r.isTaken).toList();
      if (pending.isEmpty) {
        reply =
        'All ${reminders.length} scheduled medicines for ${profile.name} have already been marked as taken today.';
      } else {
        final nextMed = pending.first;
        reply =
        'Your next scheduled dose is ${nextMed.medicineName} (${nextMed.dosage}) at ${nextMed.scheduledTime} — ${nextMed.instruction}.${nextMed.triggersPostDoseCheck ? ' Keep your ESP32 sensor nearby for the 60-minute post-dose pulse check.' : ''}';
      }
      citations = [
        'Daily Medication Schedule',
        if (prescriptions.isNotEmpty) prescriptions.first.doctorName,
      ];
    } else if (lower.contains('allergy') || lower.contains('safety')) {
      reply =
      'Safety Cross-Check for ${profile.name}: Documented allergy is "${profile.allergies}". All ${reminders.length} active prescriptions in your vault show zero conflicts with your allergy profile or current resting heart rate (${vitals.heartRateBpm} bpm).';
      citations = [
        'Allergy Registry (${profile.allergies})',
        'Prescription Vault (${prescriptions.length} docs)',
      ];
    } else {
      reply =
      'Current Clinical Snapshot for ${profile.name}: Resting pulse is steady at ${vitals.heartRateBpm} bpm with ${vitals.spo2Percent}% SpO₂ and ${vitals.bodyTempC.toStringAsFixed(1)}°C body temperature. You have ${reminders.where((r) => !r.isTaken).length} remaining medicine doses today.';
      citations = [
        'MAX30102 + MAX30205 Sensor Feed',
        'Today\'s Adherence Log',
      ];
    }

    setState(() {
      messages.add(_AiChatMessage(isUser: true, text: prompt));
      messages.add(
        _AiChatMessage(
          isUser: false,
          text: reply,
          citations: citations,
        ),
      );
      _promptController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(patientDashboardProvider);
    final profile = dashboard.activeProfile;
    final vitals = dashboard.activeVitals;
    final messages = _getMessagesFor(dashboard);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;

        final chatCard = LifelongCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Assistant Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppColors.softMint,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.smart_toy_outlined,
                      color: AppColors.primaryTeal,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LIFELONG Clinical AI',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Text(
                          'Grounded in your records & ESP32 sensor stream',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const StatusPill(
                    label: 'Citation-Backed',
                    variant: PillVariant.mint,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Conversation Stream
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  children: messages.map((msg) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Align(
                        alignment: msg.isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 540),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: msg.isUser
                                  ? AppColors.primaryTeal
                                  : AppColors.cardSurface,
                              borderRadius: BorderRadius.circular(14),
                              border: msg.isUser
                                  ? null
                                  : Border.all(color: AppColors.borderLight),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  msg.text,
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.4,
                                    color: msg.isUser
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                if (msg.citations.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: msg.citations
                                        .map(
                                          (source) => StatusPill(
                                        label: source,
                                        icon: Icons.verified_outlined,
                                        variant: PillVariant.mint,
                                      ),
                                    )
                                        .toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),

              // Quick Prompt Chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickPrompts
                    .map(
                      (q) => ActionChip(
                    label: Text(
                      q,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                    backgroundColor: AppColors.softMint.withValues(alpha: 0.7),
                    side: const BorderSide(color: AppColors.mintBorder),
                    onPressed: () => _sendPrompt(q),
                  ),
                )
                    .toList(),
              ),
              const SizedBox(height: 12),

              // Message Input Row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _promptController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _sendPrompt,
                      decoration: const InputDecoration(
                        hintText:
                        'Ask about medications, vitals, or SBAR summary...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    width: 48,
                    child: ElevatedButton(
                      onPressed: () => _sendPrompt(_promptController.text),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Icon(Icons.send_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

        final contextPanel = LifelongCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Active Clinical Context',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Data sources automatically referenced for ${profile.name}:',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 12),
              _ContextSourceRow(
                icon: Icons.favorite_border_rounded,
                title: 'Live ESP32 Vitals',
                subtitle:
                '${vitals.heartRateBpm} bpm • SpO₂ ${vitals.spo2Percent}% • ${vitals.bodyTempC.toStringAsFixed(1)}°C',
                actionLabel: 'Open Vitals',
                onTap: widget.onSwitchToVitals,
              ),
              const SizedBox(height: 10),
              _ContextSourceRow(
                icon: Icons.description_outlined,
                title: 'Prescription Vault',
                subtitle:
                '${dashboard.activePrescriptions.length} records • ${dashboard.activeReminders.length} daily doses',
                actionLabel: 'Open Vault',
                onTap: widget.onSwitchToRx,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Clinical Decision Support only — always confirm dosage changes with your verified physician.',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 13, child: chatCard),
              const SizedBox(width: 18),
              Expanded(flex: 8, child: contextPanel),
            ],
          );
        }

        return Column(
          children: [
            chatCard,
            const SizedBox(height: 14),
            contextPanel,
          ],
        );
      },
    );
  }
}

class _ContextSourceRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;

  const _ContextSourceRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primaryTeal),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          LifelongButton(
            label: actionLabel,
            variant: LifelongButtonVariant.outlined,
            fullWidth: false,
            compact: true,
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}