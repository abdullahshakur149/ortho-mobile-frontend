import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/apis/supervisor_api_service.dart';
import 'package:orthorec/features/patient/domain/entities/patient.dart';
import 'package:orthorec/features/supervisor/data/repositories/supervisor_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:orthorec/features/supervisor/domain/repositories/supervisor_repository.dart';
import 'package:orthorec/features/tmo/models/tmo.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final SupervisorApiService _supervisorApiService = SupervisorApiService();
  List<Map<String, dynamic>> _tmos = [];
  List<Map<String, dynamic>> _patients = [];
  final SupervisorRepository _supervisorRepository = SupervisorRepositoryImpl(
    Dio(),
  );
  int _selectedPatientFilter = 0; // 0: Unassigned, 1: Assigned
  int _selectedTMOFilter = 0; // 0: Unassigned, 1: Assigned

  List<TMO> _assignedTMOs = [];
  List<TMO> _unassignedTMOs = [];
  List<Patient> _assignedPatients = [];
  List<Patient> _unassignedPatients = [];
  // String _timeFilter = 'daily'; // 'daily', 'weekly', 'monthly'
  bool _isLoading = true;
  String? _error;

  // Collapsible section states
  bool _isQuickStatsExpanded = true;
  bool _isTMOSectionExpanded = false;
  bool _isStaffSectionExpanded = false;
  bool _isTreatmentOverviewExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadAssignmentData();
  }

  Future<void> _loadAssignmentData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load TMOs
      final allTMOs = await _supervisorRepository.getAvailableTMOs();

      // Load Patients
      final allPatients = await _supervisorRepository.getPatients();

      // Clear existing lists
      _unassignedTMOs.clear();
      _assignedTMOs.clear();
      _unassignedPatients.clear();
      _assignedPatients.clear();

      // Sort TMOs
      for (var tmo in allTMOs) {
        if (tmo.isAssigned) {
          _assignedTMOs.add(tmo);
        } else {
          _unassignedTMOs.add(tmo);
        }
      }

      // Sort Patients based on isAssigned field from API
      for (var patient in allPatients) {
        final isAssigned = patient.isAssigned;

        if (isAssigned) {
          _assignedPatients.add(patient);
        } else {
          _unassignedPatients.add(patient);
        }
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
          // Force UI update
          _selectedPatientFilter = _selectedPatientFilter;
          _selectedTMOFilter = _selectedTMOFilter;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final tmos = await _supervisorApiService.getAvailableTMOs();
      final patients = await _supervisorApiService.getPatients();
      setState(() {
        _tmos = tmos;
        _patients = patients;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_error != null) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: AppColors.gradientPrimary,
            borderRadius: BorderRadius.circular(30),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: Center(
                    child: Text(
                      'Error: $_error',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildMainContent(theme),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.gradientPrimary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Analytics Dashboard',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.8),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Monitor Performance',
                          style: TextStyle(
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
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Text(
                      'Analytics',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.white.withValues(alpha: 0.8),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Track overall performance of the department',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.white.withValues(alpha: 0.8),
                            fontSize: 12,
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

  Widget _buildMainContent(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCollapsibleAnalyticsSection(
            theme,
            'Quick Statistics',
            Icons.analytics,
            AppColors.primary,
            _isQuickStatsExpanded,
            (isExpanded) => setState(() => _isQuickStatsExpanded = isExpanded),
            _buildQuickStatistics(theme),
          ),
          const SizedBox(height: 16),
          _buildCollapsibleAnalyticsSection(
            theme,
            'TMOs & Their Patients',
            Icons.people,
            AppColors.secondary,
            _isTMOSectionExpanded,
            (isExpanded) => setState(() => _isTMOSectionExpanded = isExpanded),
            _buildTMOSection(),
          ),
          const SizedBox(height: 16),
          _buildCollapsibleAnalyticsSection(
            theme,
            'Staff Overview',
            Icons.admin_panel_settings,
            AppColors.success,
            _isStaffSectionExpanded,
            (isExpanded) =>
                setState(() => _isStaffSectionExpanded = isExpanded),
            _buildStaffSection(),
          ),
          const SizedBox(height: 16),
          _buildCollapsibleAnalyticsSection(
            theme,
            'Treatment Overview',
            Icons.medical_services,
            AppColors.warning,
            _isTreatmentOverviewExpanded,
            (isExpanded) =>
                setState(() => _isTreatmentOverviewExpanded = isExpanded),
            _buildTreatmentOverview(),
          ),
        ],
      ),
    );
  }

  Widget _buildCollapsibleAnalyticsSection(
    ThemeData theme,
    String title,
    IconData icon,
    Color color,
    bool isOpen,
    Function(bool) onToggle,
    Widget content,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border(
          left: BorderSide(color: color, width: 4),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => onToggle(!isOpen),
            borderRadius: BorderRadius.circular(30),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: BoxDecoration(
                color: isOpen ? color.withValues(alpha: 0.05) : Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Icon(icon, color: color, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Icon(
                      isOpen ? Icons.expand_less : Icons.expand_more,
                      color: color,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
              ),
              child: content,
            ),
            secondChild: const SizedBox.shrink(),
            crossFadeState:
                isOpen ? CrossFadeState.showFirst : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(
    ThemeData theme,
    String label,
    String value,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: double.infinity,
      height: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatistics(ThemeData theme) {
    final totalPatients = _patients.length;
    final activePatients =
        _patients.where((p) => _getPatientStatus(p) == 'Active').length;
    final pendingPatients =
        _patients.where((p) => _getPatientStatus(p) == 'Pending').length;
    final dischargedPatients =
        _patients.where((p) => _getPatientStatus(p) == 'Discharged').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricItem(
                theme,
                'Total Patients',
                totalPatients.toString(),
                'All registered patients',
                Icons.people,
                AppColors.blue,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: _buildMetricItem(
                theme,
                'Active Cases',
                activePatients.toString(),
                'Currently under treatment',
                Icons.medical_services,
                AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: _buildMetricItem(
                theme,
                'Pending Case',
                pendingPatients.toString(),
                'Awaiting treatment',
                Icons.pending_actions,
                AppColors.warning,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: _buildMetricItem(
                theme,
                'Discharged',
                dischargedPatients.toString(),
                'Completed treatments',
                Icons.check_circle,
                AppColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildPatientStatusChart(
            activePatients, pendingPatients, dischargedPatients, totalPatients),
      ],
    );
  }

  Widget _buildTMOSection() {
    final theme = Theme.of(context);
    // Map TMO id to TMO object
    final tmoMap = {for (var tmo in _tmos) tmo['id'] ?? tmo['_id']: tmo};
    final allTMOs = tmoMap.values.toList();
    return Padding(
      padding: const EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...allTMOs.map((tmo) {
            final tmoId = tmo['id'] ?? tmo['_id'];
            final patients = _patients.where((p) {
              final assignedTMOId =
                  p['assignedTMOId'] ?? p['assignedTMO']?['id'];
              return p['isAssigned'] == true && assignedTMOId == tmoId;
            }).toList();
            return _CollapsibleTMOCard(
              theme: theme,
              tmo: tmo,
              patients: patients,
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildStaffSection() {
    // Count actual assistants (assuming they have a role field)
    final assistantsCount = _patients.where((p) => 
      p['role']?.toString().toLowerCase() == 'assistant' || 
      p['userType']?.toString().toLowerCase() == 'assistant' ||
      p['type']?.toString().toLowerCase() == 'assistant'
    ).length;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStaffRow('Faculty', _tmos.length, Icons.admin_panel_settings,
              AppColors.primary),
          const SizedBox(height: 12),
          _buildStaffRow(
            'TMOs & Doctors',
            _tmos.length,
            Icons.medical_services,
            AppColors.success,
          ),
          const SizedBox(height: 12),
          _buildStaffRow('Assistants', assistantsCount, Icons.support_agent,
              AppColors.secondary),
        ],
      ),
    );
  }

  Widget _buildStaffRow(String title, int count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppColors.grey200,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: color.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              count.toString(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTreatmentOverview() {
    final activeTreatments =
        _patients.where((p) => _getPatientStatus(p) == 'Active').length;
    final pendingTreatments =
        _patients.where((p) => _getPatientStatus(p) == 'Pending').length;
    final totalTreatments = _patients.length;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildTreatmentStat(
                  'Active \nTreatments',
                  activeTreatments,
                  totalTreatments,
                  AppColors.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTreatmentStat(
                  'Pending \nTreatments',
                  pendingTreatments,
                  totalTreatments,
                  AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTreatmentStat(String title, int count, int total, Color color) {
    final percentage = (count / total * 100).toStringAsFixed(1);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: total > 0 ? count / total : 0,
                  backgroundColor: color.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$percentage%',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'of total treatments',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _getPatientStatus(Map<String, dynamic> patient) {
    // You may want to use a real status field if available
    return (patient['status'] ?? 'Active').toString();
  }

  Widget _buildPatientStatusChart(
      int active, int pending, int discharged, int total) {
    if (total == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppColors.grey200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Patient Status Distribution',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child:
                    _buildStatusBar('Active', active, total, AppColors.success),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatusBar(
                    'Pending', pending, total, AppColors.warning),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatusBar(
                    'Discharged', discharged, total, AppColors.secondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar(String label, int value, int total, Color color) {
    final percentage = total > 0 ? value / total : 0.0;
    return Column(
      children: [
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: color.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 60 * percentage,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
              Center(
                child: Text(
                  value.toString(),
                  style: TextStyle(
                    color: percentage > 0.3 ? AppColors.white : color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          '${(percentage * 100).toStringAsFixed(1)}%',
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// Collapsible TMO card widget
class _CollapsibleTMOCard extends StatefulWidget {
  final ThemeData theme;
  final Map<String, dynamic> tmo;
  final List<Map<String, dynamic>> patients;
  const _CollapsibleTMOCard({
    required this.theme,
    required this.tmo,
    required this.patients,
    Key? key,
  }) : super(key: key);

  @override
  State<_CollapsibleTMOCard> createState() => _CollapsibleTMOCardState();
}

class _CollapsibleTMOCardState extends State<_CollapsibleTMOCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final tmo = widget.tmo;
    final patients = widget.patients;
    final initials = (tmo['fullName'] ?? tmo['name'] ?? 'U')
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .join('');
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.grey200, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(30),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tmo['fullName'] ?? tmo['name'] ?? 'Unknown',
                          style: widget.theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          tmo['role'] ?? 'TMO',
                          style: widget.theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      '${patients.length} Patients',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: patients.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                    child: Column(
                      children: patients.map((patient) {
                        return _CompactPatientCard(
                          theme: widget.theme,
                          patient: patient,
                        );
                      }).toList(),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: AppColors.textSecondary, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'No patients assigned',
                          style: widget.theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
            secondChild: const SizedBox.shrink(),
            crossFadeState: _expanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }
}

class _CompactPatientCard extends StatelessWidget {
  final ThemeData theme;
  final Map<String, dynamic> patient;
  const _CompactPatientCard(
      {required this.theme, required this.patient, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.grey200, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline,
              size: 13,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patient['fullName'] ?? patient['name'] ?? 'Unknown',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (patient['emergencyContact'] != null ||
                    patient['phoneNumber'] != null)
                  Text(
                    'Emergency: ${patient['emergencyContact'] ?? patient['phoneNumber'] ?? '-'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: _getStatusColor(_getPatientStatus(patient))
                  .withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: _getStatusColor(_getPatientStatus(patient))
                    .withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              _getPatientStatus(patient),
              style: theme.textTheme.bodySmall?.copyWith(
                color: _getStatusColor(_getPatientStatus(patient)),
                fontWeight: FontWeight.w600,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getPatientStatus(Map<String, dynamic> patient) {
    return (patient['status'] ?? 'Active').toString();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'discharged':
        return AppColors.secondary;
      case 'unassigned':
        return AppColors.error;
      default:
        return AppColors.grey;
    }
  }
}
