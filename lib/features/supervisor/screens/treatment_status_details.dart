import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/apis/supervisor_api_service.dart';

class TreatmentStatusDetailsScreen extends StatefulWidget {
  final String patientId;
  const TreatmentStatusDetailsScreen({Key? key, required this.patientId})
      : super(key: key);

  @override
  State<TreatmentStatusDetailsScreen> createState() =>
      _TreatmentStatusDetailsScreenState();
}

class _TreatmentStatusDetailsScreenState
    extends State<TreatmentStatusDetailsScreen> {
  late final SupervisorApiService _apiService;
  Map<String, dynamic>? _treatmentProgress;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _apiService = SupervisorApiService();
    Future.microtask(() => _fetchTreatmentProgress());
  }

  Future<void> _fetchTreatmentProgress() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data =
          await _apiService.getPatientTreatmentProgress(widget.patientId);
      if (!mounted) return;
      setState(() {
        _treatmentProgress = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load treatment progress: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState()
              : RefreshIndicator(
                  onRefresh: _fetchTreatmentProgress,
                  child: Column(
                    children: [
                      _buildHeroSection(theme),
                      Expanded(child: _buildTreatmentProgress(theme)),
                    ],
                  ),
                ),
    );
  }

  Widget _buildTreatmentProgress(ThemeData theme) {
    final previousNotes =
        _treatmentProgress?['previousAppointmentNotes'] as List<dynamic>? ?? [];
    final nextAppointment =
        _treatmentProgress?['nextAppointment'] as Map<String, dynamic>?;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        Text('Previous Appointments',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (previousNotes.isEmpty)
          _buildEmptyState(
              icon: Icons.history, message: 'No previous appointments'),
        ...previousNotes
            .map(
                (note) => _buildCollapsibleAppointmentCard(note, isNext: false))
            .toList(),
        const SizedBox(height: 30),
        Text('Next Appointment',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (nextAppointment == null)
          _buildEmptyState(
              icon: Icons.event_available, message: 'No upcoming appointment'),
        if (nextAppointment != null)
          _buildCollapsibleAppointmentCard(nextAppointment, isNext: true),
      ],
    );
  }

  Widget _buildCollapsibleAppointmentCard(Map<String, dynamic> data,
      {required bool isNext}) {
    final tmo = data['tmo'] as Map<String, dynamic>?;
    final status = data['status'] ?? '';
    final reason = data['reason'] ?? '';
    final notes = data['notes'] ?? '';
    final date = data['date'];
    final isExpandedDefault = false;
    return _MinimalistExpansionCard(
      isNext: isNext,
      date: date,
      status: status,
      reason: reason,
      notes: notes,
      tmo: tmo,
      expandedByDefault: isExpandedDefault,
    );
  }

  Widget _buildHeroSection(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.gradientPrimary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: AppColors.white, size: 18),
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Back',
                      padding: const EdgeInsets.all(6),
                      constraints:
                          const BoxConstraints(minWidth: 32, minHeight: 32),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Treatment Progress',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'View all Progress',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Supervisor',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 9,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.people,
                      color: AppColors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.white.withValues(alpha: 0.8),
                      size: 12,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'View the TMOs and Patients Treatmwent Progress',
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 54,
            color: AppColors.error.withValues(alpha: 0.85),
          ),
          const SizedBox(height: 18),
          Text(
            'Error Loading Treatment Progress',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary.withValues(alpha: 0.85),
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: _fetchTreatmentProgress,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String message}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 54,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 18),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Minimalist, rounded, collapsible card widget
class _MinimalistExpansionCard extends StatefulWidget {
  final bool isNext;
  final dynamic date;
  final String status;
  final String reason;
  final String notes;
  final Map<String, dynamic>? tmo;
  final bool expandedByDefault;

  const _MinimalistExpansionCard({
    Key? key,
    required this.isNext,
    required this.date,
    required this.status,
    required this.reason,
    required this.notes,
    required this.tmo,
    this.expandedByDefault = false,
  }) : super(key: key);

  @override
  State<_MinimalistExpansionCard> createState() =>
      _MinimalistExpansionCardState();
}

class _MinimalistExpansionCardState extends State<_MinimalistExpansionCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.expandedByDefault;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1.5,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: widget.isNext
          ? AppColors.primary.withValues(alpha: 0.07)
          : AppColors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    widget.isNext ? Icons.event_available : Icons.history,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _formatDate(widget.date),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.expand_more,
                        color: AppColors.textSecondary, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Collapsed: only show reason
              if (!_expanded)
                Text(
                  widget.reason.isNotEmpty
                      ? widget.reason
                      : 'No reason provided',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              // Expanded: show all details
              if (_expanded) ...[
                if (widget.reason.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      'Reason: ${widget.reason}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                if (widget.notes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      'Notes: ${widget.notes}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.status,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.tmo != null)
                  Row(
                    children: [
                      Icon(Icons.person,
                          size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'TMO: ${widget.tmo?['name']} (${widget.tmo?['specialization']})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '';
    final dt = DateTime.tryParse(date.toString());
    if (dt == null) return date.toString();
    return '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
