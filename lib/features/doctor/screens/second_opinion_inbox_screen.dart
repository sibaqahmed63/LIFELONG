import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/doctor_models.dart';
import '../../../models/doctor_portal_models.dart';
import '../../../providers/doctor_portal_provider.dart';
import '../../../providers/doctors_provider.dart';
import '../../../shared/widgets/lifelong_button.dart';
import '../../../shared/widgets/lifelong_card.dart';
import '../../../shared/widgets/responsive_shell.dart';
import '../../../shared/widgets/status_pill.dart';

enum _OpinionFilter { all, pending, completed }

class SecondOpinionInboxScreen extends ConsumerStatefulWidget {
  final ValueChanged<PatientCaseRecord>? onOpenCase;

  const SecondOpinionInboxScreen({
    super.key,
    this.onOpenCase,
  });

  @override
  ConsumerState<SecondOpinionInboxScreen> createState() =>
      _SecondOpinionInboxScreenState();
}

class _SecondOpinionInboxScreenState
    extends ConsumerState<SecondOpinionInboxScreen> {
  _OpinionFilter _activeFilter = _OpinionFilter.all;
  String? _selectedRequestId;

  List<SecondOpinionRequest> _applyFilter(List<SecondOpinionRequest> items) {
    switch (_activeFilter) {
      case _OpinionFilter.pending:
        return items.where((r) => r.status == 'Pending Review').toList();
      case _OpinionFilter.completed:
        return items.where((r) => r.status != 'Pending Review').toList();
      case _OpinionFilter.all:
        return items;
    }
  }

  PatientCaseRecord? _findMatchingCase(
      List<PatientCaseRecord> cases,
      SecondOpinionRequest req,
      ) {
    for (final c in cases) {
      if (c.memberId == req.patientMemberId) return c;
    }
    for (final c in cases) {
      if (c.linkedPatientProfileId != null &&
          c.linkedPatientProfileId == req.profileId) {
        return c;
      }
    }
    return null;
  }

  void _openMobileDetail(SecondOpinionRequest req) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _SecondOpinionDetailPage(
          requestId: req.id,
          onOpenCase: widget.onOpenCase,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctorsState = ref.watch(doctorsProvider);
    final portal = ref.watch(doctorPortalProvider);
    final allRequests = doctorsState.secondOpinions;
    final pendingCount = doctorsState.pendingSecondOpinions.length;
    final completedCount = allRequests.length - pendingCount;
    final visibleRequests = _applyFilter(allRequests);

    SecondOpinionRequest? activeRequest;
    if (visibleRequests.isNotEmpty) {
      activeRequest = visibleRequests.firstWhere(
            (r) => r.id == _selectedRequestId,
        orElse: () => visibleRequests.first,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ResponsiveContentContainer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Second Opinion Inbox',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    if (pendingCount > 0)
                      _InboxWarningPill(
                        icon: Icons.mark_email_unread_outlined,
                        label: '$pendingCount Pending',
                      )
                    else
                      const StatusPill(
                        label: 'All Caught Up',
                        icon: Icons.check_circle_outline_rounded,
                        variant: PillVariant.success,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Review attached diagnostic records and submit verified specialist opinions straight to the Patient App.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),

                // Filter Chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _OpinionFilterChip(
                      label: 'All',
                      count: allRequests.length,
                      isSelected: _activeFilter == _OpinionFilter.all,
                      onTap: () =>
                          setState(() => _activeFilter = _OpinionFilter.all),
                    ),
                    _OpinionFilterChip(
                      label: 'Pending Review',
                      count: pendingCount,
                      isSelected: _activeFilter == _OpinionFilter.pending,
                      onTap: () => setState(
                            () => _activeFilter = _OpinionFilter.pending,
                      ),
                    ),
                    _OpinionFilterChip(
                      label: 'Completed',
                      count: completedCount,
                      isSelected: _activeFilter == _OpinionFilter.completed,
                      onTap: () => setState(
                            () => _activeFilter = _OpinionFilter.completed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Body
                if (visibleRequests.isEmpty)
                  LifelongCard(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.inbox_outlined,
                          size: 38,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No second opinion requests here',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _activeFilter == _OpinionFilter.pending
                              ? 'Every incoming specialist request has been answered.'
                              : 'Requests submitted from the Patient Portal appear here live.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        if (_activeFilter != _OpinionFilter.all) ...[
                          const SizedBox(height: 12),
                          LifelongButton(
                            label: 'Show All Requests',
                            variant: LifelongButtonVariant.outlined,
                            fullWidth: false,
                            compact: true,
                            onPressed: () => setState(
                                  () => _activeFilter = _OpinionFilter.all,
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                else if (isWide && activeRequest != null)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Master List
                      Expanded(
                        flex: 9,
                        child: Column(
                          children: visibleRequests.map((req) {
                            final isSelected = req.id == activeRequest!.id;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _OpinionQueueCard(
                                request: req,
                                isSelected: isSelected,
                                onTap: () =>
                                    setState(() => _selectedRequestId = req.id),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(width: 18),
                      // Detail Assessment Panel
                      Expanded(
                        flex: 13,
                        child: _SecondOpinionDetailContent(
                          request: activeRequest,
                          settings: portal.practiceSettings,
                          linkedCase:
                          _findMatchingCase(portal.cases, activeRequest),
                          onOpenCase: widget.onOpenCase,
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    children: visibleRequests.map((req) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _OpinionQueueCard(
                          request: req,
                          isSelected: false,
                          onTap: () => _openMobileDetail(req),
                        ),
                      );
                    }).toList(),
                  ),

                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InboxWarningPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InboxWarningPill({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.warningAmber),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.warningAmber,
            ),
          ),
        ],
      ),
    );
  }
}

class _OpinionFilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _OpinionFilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.softMint,
      backgroundColor: AppColors.cardSurface,
      side: BorderSide(
        color: isSelected ? AppColors.primaryTeal : AppColors.borderLight,
      ),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: isSelected ? AppColors.primaryTeal : AppColors.textSecondary,
      ),
    );
  }
}

class _OpinionQueueCard extends StatelessWidget {
  final SecondOpinionRequest request;
  final bool isSelected;
  final VoidCallback onTap;

  const _OpinionQueueCard({
    required this.request,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPending = request.status == 'Pending Review';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.primaryTeal : AppColors.borderLight,
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  isPending
                      ? const _InboxWarningPill(
                    icon: Icons.schedule_rounded,
                    label: 'Pending Review',
                  )
                      : const StatusPill(
                    label: 'Completed',
                    icon: Icons.check_circle_outline_rounded,
                    variant: PillVariant.success,
                  ),
                  Text(
                    request.submittedAt,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                request.patientName,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontSize: 15.5),
              ),
              const SizedBox(height: 2),
              Text(
                'ID: ${request.patientMemberId} • ${request.specialty}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                request.clinicalQuestion,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.38,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.attach_file_rounded,
                    size: 14.5,
                    color: AppColors.primaryTeal,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      request.attachedDocTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecondOpinionDetailPage extends ConsumerWidget {
  final String requestId;
  final ValueChanged<PatientCaseRecord>? onOpenCase;

  const _SecondOpinionDetailPage({
    required this.requestId,
    this.onOpenCase,
  });

  PatientCaseRecord? _findMatchingCase(
      List<PatientCaseRecord> cases,
      SecondOpinionRequest req,
      ) {
    for (final c in cases) {
      if (c.memberId == req.patientMemberId) return c;
    }
    for (final c in cases) {
      if (c.linkedPatientProfileId != null &&
          c.linkedPatientProfileId == req.profileId) {
        return c;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doctorsState = ref.watch(doctorsProvider);
    final portal = ref.watch(doctorPortalProvider);

    SecondOpinionRequest? request;
    for (final r in doctorsState.secondOpinions) {
      if (r.id == requestId) {
        request = r;
        break;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.borderLight),
        ),
        title: const Text(
          'Second Opinion Review',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: request == null
          ? Center(
        child: LifelongButton(
          label: 'Go Back',
          fullWidth: false,
          compact: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: ResponsiveContentContainer(
          child: _SecondOpinionDetailContent(
            request: request,
            settings: portal.practiceSettings,
            linkedCase: _findMatchingCase(portal.cases, request),
            onOpenCase: onOpenCase,
          ),
        ),
      ),
    );
  }
}

class _SecondOpinionDetailContent extends ConsumerStatefulWidget {
  final SecondOpinionRequest request;
  final DoctorPracticeSettings settings;
  final PatientCaseRecord? linkedCase;
  final ValueChanged<PatientCaseRecord>? onOpenCase;

  const _SecondOpinionDetailContent({
    required this.request,
    required this.settings,
    required this.linkedCase,
    this.onOpenCase,
  });

  @override
  ConsumerState<_SecondOpinionDetailContent> createState() =>
      _SecondOpinionDetailContentState();
}

class _SecondOpinionDetailContentState
    extends ConsumerState<_SecondOpinionDetailContent> {
  final _opinionController = TextEditingController();
  final _adviceController = TextEditingController();
  final Map<String, ({String opinion, String advice})> _draftsById = {};
  bool _signOffConfirmed = true;

  @override
  void initState() {
    super.initState();
    _loadForRequest(widget.request);
  }

  @override
  void didUpdateWidget(covariant _SecondOpinionDetailContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.request.id != widget.request.id) {
      _draftsById[oldWidget.request.id] = (
      opinion: _opinionController.text,
      advice: _adviceController.text,
      );
      _loadForRequest(widget.request);
    } else if (oldWidget.request.specialistResponse !=
        widget.request.specialistResponse ||
        oldWidget.request.status != widget.request.status) {
      _loadForRequest(widget.request);
    }
  }

  @override
  void dispose() {
    _opinionController.dispose();
    _adviceController.dispose();
    super.dispose();
  }

  void _loadForRequest(SecondOpinionRequest req) {
    final draft = _draftsById[req.id];
    if (draft != null && req.status == 'Pending Review') {
      _opinionController.text = draft.opinion;
      _adviceController.text = draft.advice;
      return;
    }

    final raw = req.specialistResponse ?? '';
    const delimiter = '\n\nVerified Advice: ';
    final splitIdx = raw.indexOf(delimiter);
    if (splitIdx >= 0) {
      _opinionController.text = raw.substring(0, splitIdx).trim();
      _adviceController.text =
          raw.substring(splitIdx + delimiter.length).trim();
    } else {
      _opinionController.text = raw.trim();
      _adviceController.text = '';
    }
  }

  List<String> _parseAttachedDocs(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return const [];
    final parts = trimmed
        .split(RegExp(r'\s*[;|•]\s*'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.isEmpty ? [trimmed] : parts;
  }

  void _showAttachmentPreview(String docTitle) {
    final req = widget.request;
    final linkedCase = widget.linkedCase;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            decoration: const BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderLight,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.softMint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.description_outlined,
                          color: AppColors.primaryTeal,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              docTitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Attached by ${req.patientName} (${req.patientMemberId})',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Text(
                      linkedCase != null
                          ? 'Linked Clinical Snapshot:\n• Resting HR: ${linkedCase.restingHrBpm} bpm\n• Avg SpO₂: ${linkedCase.avgSpo2Percent}%\n• Temp: ${linkedCase.bodyTempC.toStringAsFixed(1)}°C\n• Allergies: ${linkedCase.allergies}'
                          : 'Submitted on ${req.submittedAt} for ${req.specialty} review. Secure PDF viewer activates in the backend storage phase.',
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (linkedCase != null && widget.onOpenCase != null) ...[
                    LifelongButton(
                      label: 'Open Patient Case & AI SBAR',
                      leadingIcon: Icons.analytics_outlined,
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        widget.onOpenCase!(linkedCase);
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                  LifelongButton(
                    label: 'Close Preview',
                    variant: LifelongButtonVariant.outlined,
                    onPressed: () => Navigator.of(sheetContext).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submitOpinion() {
    final opinion = _opinionController.text.trim();
    final advice = _adviceController.text.trim();

    if (opinion.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFB91C1C),
          content: Text('Enter your clinical opinion before submitting.'),
        ),
      );
      return;
    }

    if (!_signOffConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFB91C1C),
          content: Text('Confirm digital sign-off before submitting.'),
        ),
      );
      return;
    }

    final combined = advice.isEmpty
        ? opinion
        : '$opinion\n\nVerified Advice: $advice';

    ref.read(doctorsProvider.notifier).respondToSecondOpinion(
      requestId: widget.request.id,
      responseText: combined,
    );

    _draftsById.remove(widget.request.id);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text(
          'Verified second opinion sent to ${widget.request.patientName} (${widget.request.patientMemberId}).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final req = widget.request;
    final linkedCase = widget.linkedCase;
    final settings = widget.settings;
    final isPending = req.status == 'Pending Review';
    final docs = _parseAttachedDocs(req.attachedDocTitle);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Active Case & Patient Request Card
        LifelongCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Active Case',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      color: AppColors.primaryTeal,
                    ),
                  ),
                  isPending
                      ? const _InboxWarningPill(
                    icon: Icons.schedule_rounded,
                    label: 'Pending Review',
                  )
                      : const StatusPill(
                    label: 'Verified & Sent',
                    icon: Icons.verified_outlined,
                    variant: PillVariant.success,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                linkedCase != null
                    ? '${req.patientName} (${linkedCase.ageGenderLabel}, ID: ${req.patientMemberId})'
                    : '${req.patientName} (ID: ${req.patientMemberId})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  StatusPill(
                    label: req.specialty,
                    variant: PillVariant.neutral,
                  ),
                  StatusPill(
                    label: 'Submitted ${req.submittedAt}',
                    variant: PillVariant.neutral,
                  ),
                  if (req.includeSbarAndVitals)
                    const StatusPill(
                      label: 'IoT & SBAR Included',
                      icon: Icons.monitor_heart_outlined,
                      variant: PillVariant.mint,
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Attached Records
              const Text(
                'Attached Records',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              ...docs.map(
                    (doc) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: InkWell(
                    onTap: () => _showAttachmentPreview(doc),
                    borderRadius: BorderRadius.circular(11),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.scaffoldBg,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 18,
                            color: AppColors.primaryTeal,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              doc,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.visibility_outlined,
                            size: 17,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              const Text(
                'Patient Request',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.softMint.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.mintBorder),
                ),
                child: Text(
                  req.clinicalQuestion,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.42,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              if (linkedCase != null && widget.onOpenCase != null) ...[
                const SizedBox(height: 12),
                LifelongButton(
                  label: 'Open Full Patient Case & AI SBAR',
                  leadingIcon: Icons.analytics_outlined,
                  variant: LifelongButtonVariant.outlined,
                  compact: true,
                  onPressed: () => widget.onOpenCase!(linkedCase),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Specialist Clinical Assessment Form
        LifelongCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.medical_information_outlined,
                    size: 19,
                    color: AppColors.primaryTeal,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Specialist Clinical Assessment Form',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Clinical Opinion',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _opinionController,
                maxLines: 4,
                onChanged: (val) => _draftsById[req.id] = (
                opinion: val,
                advice: _adviceController.text,
                ),
                decoration: const InputDecoration(
                  hintText:
                  'e.g., Suggest trial of Amlodipine reduction to 2.5 mg or switch to Telmisartan 40 mg; monitor morning BP via connected device.',
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Verified Advice / Next Steps (optional)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _adviceController,
                maxLines: 2,
                onChanged: (val) => _draftsById[req.id] = (
                opinion: _opinionController.text,
                advice: val,
                ),
                decoration: const InputDecoration(
                  hintText:
                  'e.g., Book a follow-up visit if resting HR drops below 55 bpm or swelling worsens.',
                ),
              ),
              const SizedBox(height: 14),

              // Digital Sign-Off Block
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Digital Sign-off',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        const StatusPill(
                          label: 'Verified NMC',
                          icon: Icons.verified_outlined,
                          variant: PillVariant.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 30,
                      width: 140,
                      child: CustomPaint(
                        painter: _InboxSignaturePainter(
                          color: AppColors.primaryTealDark,
                        ),
                      ),
                    ),
                    const Divider(height: 10, color: AppColors.borderLight),
                    Text(
                      '${settings.doctorName} • Reg No: ${settings.medicalRegNumber}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () =>
                    setState(() => _signOffConfirmed = !_signOffConfirmed),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: Checkbox(
                          value: _signOffConfirmed,
                          activeColor: AppColors.primaryTeal,
                          onChanged: (val) =>
                              setState(() => _signOffConfirmed = val ?? false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Attach verified provider signature & publish to patient portal.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              LifelongButton(
                label: isPending
                    ? 'Submit Verified Second Opinion'
                    : 'Update Verified Second Opinion',
                leadingIcon: Icons.verified_outlined,
                onPressed: _submitOpinion,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InboxSignaturePainter extends CustomPainter {
  final Color color;

  const _InboxSignaturePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.9
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(w * 0.03, h * 0.68)
      ..cubicTo(w * 0.10, h * 0.12, w * 0.21, h * 0.16, w * 0.18, h * 0.72)
      ..cubicTo(w * 0.25, h * 0.44, w * 0.34, h * 0.40, w * 0.40, h * 0.68)
      ..moveTo(w * 0.47, h * 0.26)
      ..cubicTo(w * 0.41, h * 0.56, w * 0.56, h * 0.56, w * 0.49, h * 0.82)
      ..moveTo(w * 0.58, h * 0.68)
      ..cubicTo(w * 0.64, h * 0.22, w * 0.72, h * 0.22, w * 0.70, h * 0.72)
      ..cubicTo(w * 0.78, h * 0.42, w * 0.86, h * 0.60, w * 0.96, h * 0.50);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _InboxSignaturePainter oldDelegate) =>
      oldDelegate.color != color;
}