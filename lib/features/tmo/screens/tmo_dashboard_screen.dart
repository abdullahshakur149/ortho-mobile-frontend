import 'package:flutter/material.dart';
import 'package:orthorec/core/constants/app_constants.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/features/patient/domain/entities/patient.dart';
import 'package:orthorec/features/patient/data/models/patient_model.dart';
import 'package:orthorec/features/auth/models/user_model.dart';
import 'package:orthorec/features/tmo/screens/appointment_details_screen.dart';
import 'package:orthorec/features/tmo/screens/tmo_profile_screen.dart';
import 'package:orthorec/features/global_screens/global_view_patient_dashboard.dart';
import 'package:intl/intl.dart';
import 'package:orthorec/apis/tmo_api_service.dart';

class TMODashboardScreen extends StatefulWidget {
  final String tmoId;
  final bool isViewOnly;
  final String? tmoNameFromLogin;
  const TMODashboardScreen({
    super.key,
    required this.tmoId,
    this.isViewOnly = false,
    this.tmoNameFromLogin,
  });

  @override
  State<TMODashboardScreen> createState() => _TMODashboardScreenState();
}

class _TMODashboardScreenState extends State<TMODashboardScreen> {
  final TmoApiService _tmoApiService = TmoApiService();
  bool _isLoading = false;
  int _selectedTabIndex = 0;
  List<Patient> _patients = [];
  List<Map<String, dynamic>> _appointments = [];
  bool _isInitialized = false;
  Map<String, dynamic> _analytics = {};
  // ignore: unused_field
  int _totalPatients = 0;
  // ignore: unused_field
  int _activeCases = 0;
  // ignore: unused_field
  int _pendingAppointments = 0;

  // Collapsible quick stats state
  bool _isStatsExpanded = false;

  String _selectedStatus = 'All';
  final List<Map<String, dynamic>> _statusChipData = [
    {'label': 'All', 'icon': Icons.all_inclusive, 'color': AppColors.grey},
    {'label': 'Missed', 'icon': Icons.cancel, 'color': AppColors.red},
    {'label': 'Complete', 'icon': Icons.done_all, 'color': AppColors.green},
    {'label': 'Rescheduled', 'icon': Icons.schedule, 'color': AppColors.orange},
    {'label': 'Confirmed', 'icon': Icons.check_circle, 'color': AppColors.blue},
  ];

  // Add state for collapsible analytics sections
  List<bool> _analyticsSectionOpen = [true, false, false, false];

  // For patient search
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<Patient> _filteredPatients = [];

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
      _filterPatients();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _loadData();
      _isInitialized = true;
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load appointments
      _appointments = await _tmoApiService.getAppointments();

      // Load patients
      final patientsData = await _tmoApiService.getAssignedPatients();
      _patients = patientsData
          .map((p) {
            final patientMap = p['patient'];
            if (patientMap == null) return null;
            return Patient(
              user: User(
                id: patientMap['_id'] ?? '',
                name: patientMap['fullName'] ?? '',
                email: patientMap['email'] ?? '',
                password: '',
                role: 'patient',
                phoneNumber: patientMap['phoneNumber'] ?? '',
                isActive: true,
              ),
              patientInfo: PatientModel(
                userId: patientMap['_id'] ?? '',
                dateOfBirth: DateTime(2000), // Placeholder
                gender: '', // Not provided
                fatherName: '', // Not provided
                phoneNumber: patientMap['phoneNumber'] ?? '',
                address: patientMap['address'] ?? '',
              ),
              assignedTMOId: p['assignedTMO'] ?? '',
              isAssigned: true,
            );
          })
          .where((p) => p != null)
          .cast<Patient>()
          .toList();

      // Initialize filtered patients to assigned patients
      final assignedPatients =
          _patients.where((p) => p.assignedTMOId == widget.tmoId).toList();
      _filteredPatients = assignedPatients;

      // Calculate analytics from appointments and patients data
      _analytics = _calculateAnalytics();

      // Calculate statistics
      _totalPatients = _patients.length;
      _activeCases = _patients.length;
      _pendingAppointments =
          _appointments.where((apt) => apt['status'] == 'Pending').length;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data:  [${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Map<String, dynamic> _calculateAnalytics() {
    final totalAppointments = _appointments.length;
    final totalPatients = _patients.length;

    // Calculate appointment status distribution
    final completedAppointments = _appointments.where((apt) {
      final status = (apt['status'] ?? '').toString().toLowerCase();
      return status == 'completed' || status == 'complete' || status == 'done';
    }).length;

    final missedAppointments = _appointments.where((apt) {
      final status = (apt['status'] ?? '').toString().toLowerCase();
      return status == 'missed' || status == 'cancelled' || status == 'no-show';
    }).length;

    final rescheduledAppointments = _appointments.where((apt) {
      final status = (apt['status'] ?? '').toString().toLowerCase();
      return status == 'rescheduled' || status == 'reschedule';
    }).length;

    final confirmedAppointments = _appointments.where((apt) {
      final status = (apt['status'] ?? '').toString().toLowerCase();
      return status == 'scheduled' ||
          status == 'confirmed' ||
          status == 'pending' ||
          status == 'active';
    }).length;

    // Calculate rates
    final completionRate = totalAppointments > 0
        ? '${((completedAppointments / totalAppointments) * 100).toStringAsFixed(1)}%'
        : '0%';

    final missedRate = totalAppointments > 0
        ? '${((missedAppointments / totalAppointments) * 100).toStringAsFixed(1)}%'
        : '0%';

    final reschedulingRate = totalAppointments > 0
        ? '${((rescheduledAppointments / totalAppointments) * 100).toStringAsFixed(1)}%'
        : '0%';

    // Calculate recent activity (last 30 days)
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    final recentAppointments = _appointments.where((apt) {
      final aptDate = DateTime.tryParse(apt['date'] ?? '') ?? DateTime(2000);
      return aptDate.isAfter(thirtyDaysAgo);
    }).length;

    final upcomingAppointments = _appointments.where((apt) {
      final aptDate = DateTime.tryParse(apt['date'] ?? '') ?? DateTime(2000);
      return aptDate.isAfter(now);
    }).length;

    return <String, dynamic>{
      'overview': <String, dynamic>{
        'totalAppointments': totalAppointments,
        'activePatients': totalPatients,
        'recentAppointments': recentAppointments,
        'upcomingAppointments': upcomingAppointments,
      },
      'appointmentStatus': <String, dynamic>{
        'completed': completedAppointments,
        'missed': missedAppointments,
        'rescheduled': rescheduledAppointments,
        'confirmed': confirmedAppointments,
      },
      'rates': <String, dynamic>{
        'completionRate': completionRate,
        'missedRate': missedRate,
        'reschedulingRate': reschedulingRate,
      },
      'patientStats': <String, dynamic>{
        'totalPatients': totalPatients,
        'averageAppointmentsPerPatient': totalPatients > 0
            ? (totalAppointments / totalPatients).toStringAsFixed(1)
            : '0',
      },
    };
  }

  void _filterPatients() {
    final assignedPatients =
        _patients.where((p) => p.assignedTMOId == widget.tmoId).toList();

    if (_searchQuery.isEmpty) {
      _filteredPatients = assignedPatients;
    } else {
      _filteredPatients = assignedPatients
          .where((patient) =>
              patient.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
  }

  String _getTMOName() {
    return widget.tmoNameFromLogin ?? 'Unknown TMO';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: _loadData,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  _buildHeroSection(theme),
                  _buildTabBar(theme),
                  Expanded(child: _buildTabContent(theme)),
                ],
              ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            Navigator.pushNamed(context, '/tmo-patient-register');
          },
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.person_add, color: Colors.white),
          label: const Text(
            'Add Patient',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.gradientPrimary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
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
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TMOProfileScreen(
                              tmoId: widget.tmoId,
                              tmoNameFromLogin: widget.tmoNameFromLogin,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Icon(
                        Icons.person,
                        color: AppColors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.white.withValues(alpha: 0.8),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getTMOName(),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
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
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'TMO',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (!widget.isViewOnly)
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.logout, color: AppColors.white),
                        onPressed: () => AppConstants.handleLogout(context),
                        tooltip: 'Logout',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _buildQuickStatsSection(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStatsSection(ThemeData theme) {
    final overview = (_analytics['overview'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final appointmentStatus =
        (_analytics['appointmentStatus'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
    final totalPatients = overview['activePatients'] ?? 0;
    final totalAppointments = overview['totalAppointments'] ?? 0;
    final completed = appointmentStatus['completed'] ?? 0;
    final missed = appointmentStatus['missed'] ?? 0;
    final rescheduled = appointmentStatus['rescheduled'] ?? 0;
    final activeCases =
        totalPatients; // For TMO, active patients = active cases

    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          child: _isStatsExpanded
              ? AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: 1.0,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildSimpleStat(
                                    'Patients',
                                    totalPatients.toString(),
                                    Icons.people,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 35,
                                  color: AppColors.white.withValues(alpha: 0.2),
                                ),
                                Expanded(
                                  child: _buildSimpleStat(
                                    'Appointments',
                                    totalAppointments.toString(),
                                    Icons.calendar_month,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 35,
                                  color: AppColors.white.withValues(alpha: 0.2),
                                ),
                                Expanded(
                                  child: _buildSimpleStat(
                                    'Active Cases',
                                    activeCases.toString(),
                                    Icons.assignment,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              height: 1,
                              color: AppColors.white.withValues(alpha: 0.2),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildSimpleStat(
                                    'Completed',
                                    completed.toString(),
                                    Icons.check_circle,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 35,
                                  color: AppColors.white.withValues(alpha: 0.2),
                                ),
                                Expanded(
                                  child: _buildSimpleStat(
                                    'Missed',
                                    missed.toString(),
                                    Icons.cancel,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 35,
                                  color: AppColors.white.withValues(alpha: 0.2),
                                ),
                                Expanded(
                                  child: _buildSimpleStat(
                                    'Rescheduled',
                                    rescheduled.toString(),
                                    Icons.schedule,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              color: AppColors.white.withValues(alpha: 0.8),
                              size: 12,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Last updated: ${DateTime.now().toString().substring(11, 16)}',
                              style: TextStyle(
                                color: AppColors.white.withValues(alpha: 0.8),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 10),
        // Toggle button for stats
        GestureDetector(
          onTap: () {
            setState(() {
              _isStatsExpanded = !_isStatsExpanded;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isStatsExpanded
                    ? AppColors.white.withValues(alpha: 0.25)
                    : AppColors.white.withValues(alpha: 0.12),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.1, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    _isStatsExpanded ? 'Hide Statistics' : 'Show Statistics',
                    key: ValueKey(_isStatsExpanded),
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 3,
                  ),
                  child: AnimatedRotation(
                    duration: const Duration(milliseconds: 300),
                    turns: _isStatsExpanded ? 0.25 : 0,
                    child: Icon(
                      Icons.keyboard_arrow_left,
                      color: AppColors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSimpleStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: AppColors.white,
          size: 18,
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.8),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildTab(theme, 'Appointments', 0, Icons.calendar_today),
          _buildTab(theme, 'Patients', 1, Icons.people),
          _buildTab(theme, 'Analytics', 2, Icons.analytics),
        ],
      ),
    );
  }

  Widget _buildTab(ThemeData theme, String label, int index, IconData icon) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTabIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.onSurface.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.onSurface.withValues(alpha: 0.6),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(ThemeData theme) {
    switch (_selectedTabIndex) {
      case 0:
        return _buildAppointmentsTab(theme);
      case 1:
        return _buildPatientsTab(theme);
      case 2:
        return _buildAnalyticsTab(theme);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildAppointmentsTab(ThemeData theme) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    // Parse and sort appointments by date
    List<Map<String, dynamic>> sortedAppointments =
        List<Map<String, dynamic>>.from(_appointments);
    sortedAppointments.sort((a, b) {
      final aDate = DateTime.tryParse(a['date'] ?? '') ?? DateTime(2000);
      final bDate = DateTime.tryParse(b['date'] ?? '') ?? DateTime(2000);
      return aDate.compareTo(bDate);
    });

    // Single-select filter logic
    final filteredAppointments = _selectedStatus == 'All'
        ? sortedAppointments
        : sortedAppointments.where((apt) {
            final status =
                (apt['status'] ?? 'Pending').toString().toLowerCase();

            // Map statuses to our filter categories
            if (_selectedStatus == 'Confirmed') {
              return status == 'scheduled' ||
                  status == 'confirmed' ||
                  status == 'pending' ||
                  status == 'active';
            } else if (_selectedStatus == 'Complete') {
              return status == 'completed' ||
                  status == 'complete' ||
                  status == 'done';
            } else if (_selectedStatus == 'Missed') {
              return status == 'missed' ||
                  status == 'cancelled' ||
                  status == 'cancelled' ||
                  status == 'no-show';
            } else if (_selectedStatus == 'Rescheduled') {
              return status == 'rescheduled' || status == 'reschedule';
            }
            return false;
          }).toList();

    // Group appointments
    final todayAppointments = filteredAppointments.where((apt) {
      final aptDate = DateTime.tryParse(apt['date'] ?? '') ?? DateTime(2000);
      return aptDate.year == today.year &&
          aptDate.month == today.month &&
          aptDate.day == today.day;
    }).toList();
    final tomorrowAppointments = filteredAppointments.where((apt) {
      final aptDate = DateTime.tryParse(apt['date'] ?? '') ?? DateTime(2000);
      return aptDate.year == tomorrow.year &&
          aptDate.month == tomorrow.month &&
          aptDate.day == tomorrow.day;
    }).toList();
    final laterAppointments = filteredAppointments.where((apt) {
      final aptDate = DateTime.tryParse(apt['date'] ?? '') ?? DateTime(2000);
      return aptDate.isAfter(tomorrow);
    }).toList();
    final previousAppointments = filteredAppointments.where((apt) {
      final aptDate = DateTime.tryParse(apt['date'] ?? '') ?? DateTime(2000);
      return aptDate.isBefore(today);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader(theme, "Filter by Status", Icons.filter_list),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _statusChipData.map((chip) {
              final status = chip['label'] as String;
              final isSelected = _selectedStatus == status;
              return Padding(
                padding: const EdgeInsets.only(right: 4.0),
                child: ChoiceChip(
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  labelPadding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 0,
                  ),
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        chip['icon'] as IconData,
                        size: 14,
                        color: isSelected
                            ? chip['color'] as Color
                            : AppColors.onSurface.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        status,
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                          color: isSelected
                              ? chip['color'] as Color
                              : AppColors.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                  selected: isSelected,
                  selectedColor: (chip['color'] as Color).withValues(
                    alpha: 0.15,
                  ),
                  backgroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isSelected
                          ? chip['color'] as Color
                          : Colors.transparent,
                      width: 1.2,
                    ),
                  ),
                  onSelected: (selected) {
                    setState(() {
                      _selectedStatus = status;
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(theme, "Today's Schedule", Icons.today),
        const SizedBox(height: 8),
        if (todayAppointments.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No appointments for today.',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ...todayAppointments.map(
          (apt) => _buildAppointmentCardWithDate(theme, apt),
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(theme, "Scheduled", Icons.upcoming),
        const SizedBox(height: 8),
        if (tomorrowAppointments.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Tomorrow',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...tomorrowAppointments.map(
            (apt) => _buildAppointmentCardWithDate(theme, apt),
          ),
        ],
        if (laterAppointments.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Later',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...laterAppointments.map(
            (apt) => _buildAppointmentCardWithDate(theme, apt),
          ),
        ],
        const SizedBox(height: 24),
        _buildSectionHeader(theme, "Previous Appointments", Icons.history),
        const SizedBox(height: 8),
        if (previousAppointments.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No previous appointments.',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ...previousAppointments.map(
          (apt) => _buildAppointmentCardWithDate(theme, apt),
        ),
        SizedBox(height: 50),
      ],
    );
  }

  Widget _buildAppointmentCardWithDate(
    ThemeData theme,
    Map<String, dynamic> apt,
  ) {
    final date = DateTime.tryParse(apt['date'] ?? '') ?? DateTime(2000);
    final formattedDate = DateFormat('EEE, MMM d, yyyy').format(date);
    final time = apt['time'] ?? 'No time specified';
    final patientName = apt['patientName'] ?? 'Unknown Patient';
    final status = apt['status'].toString().toUpperCase();
    final statusColor = _getStatusColor(status);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          // Navigate to appointment details
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AppointmentDetailsScreen(appointment: apt),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formattedDate,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        time,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 10, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          status,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                patientName,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (apt['reason'] != null)
                Text(
                  apt['reason'],
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurface.withValues(alpha: 0.6),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPatientsTab(ThemeData theme) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by patient name...',
              prefixIcon: const Icon(Icons.search, color: AppColors.grey),
              filled: true,
              fillColor: AppColors.background,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: AppColors.grey300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: AppColors.grey300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionHeader(theme, 'Active Patients', Icons.people),
              const SizedBox(height: 16),
              if (_filteredPatients.isEmpty)
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            _searchQuery.isEmpty
                                ? Icons.people_outline
                                : Icons.search_off,
                            color: AppColors.grey,
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isEmpty
                                ? 'No patients assigned'
                                : 'No patients found',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _searchQuery.isEmpty
                                ? 'Patients will appear here once assigned to you'
                                : "No patient matching your search was found.",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                ..._filteredPatients
                    .map((patient) => _buildPatientCard(theme, patient)),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsTab(ThemeData theme) {
    final overview = (_analytics['overview'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final appointmentStatus =
        (_analytics['appointmentStatus'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
    final rates =
        (_analytics['rates'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final patientStats =
        (_analytics['patientStats'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
    final totalAppointments = overview['totalAppointments'] ?? 0;
    final activePatients = overview['activePatients'] ?? 0;
    final completedAppointments = appointmentStatus['completed'] ?? 0;
    patientStats['averageAppointmentsPerPatient'] ?? '0';

    final List<Map<String, dynamic>> sections = [
      {
        'title': 'Performance Overview',
        'icon': Icons.analytics,
        'color': AppColors.primary,
        'body': _buildDetailedOverviewCard(theme, overview, appointmentStatus),
      },
      {
        'title': 'Success Metrics',
        'icon': Icons.check_circle,
        'color': AppColors.success,
        'body': _buildSuccessMetricsCard(
            theme, rates, completedAppointments, totalAppointments),
      },
      {
        'title': 'Patient Insights',
        'icon': Icons.people_outline,
        'color': AppColors.secondary,
        'body': _buildPatientInsightsCard(theme, patientStats, activePatients),
      },
      {
        'title': 'Recent Activity',
        'icon': Icons.history,
        'color': AppColors.info,
        'body': _buildRecentActivityCard(theme),
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        children: List.generate(sections.length, (i) {
          final section = sections[i];
          return _buildCollapsibleAnalyticsSection(
            theme,
            section['title'],
            section['icon'],
            section['color'],
            _analyticsSectionOpen[i],
            (open) {
              setState(() {
                for (int j = 0; j < _analyticsSectionOpen.length; j++) {
                  _analyticsSectionOpen[j] = false;
                }
                _analyticsSectionOpen[i] = open;
              });
            },
            section['body'],
          );
        }),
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
        borderRadius: BorderRadius.circular(20),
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
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: BoxDecoration(
                color: isOpen ? color.withValues(alpha: 0.05) : Colors.white,
                borderRadius: BorderRadius.circular(20),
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
                      borderRadius: BorderRadius.circular(20),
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
                borderRadius: BorderRadius.circular(20),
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

  Widget _buildDetailedOverviewCard(ThemeData theme,
      Map<String, dynamic> overview, Map<String, dynamic> appointmentStatus) {
    final totalAppointments = overview['totalAppointments'] ?? 0;
    final activePatients = overview['activePatients'] ?? 0;
    final completedAppointments = appointmentStatus['completed'] ?? 0;
    final completionRate = totalAppointments > 0
        ? (completedAppointments / totalAppointments * 100).toStringAsFixed(1)
        : '0';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: _buildMetricItem(
                    theme,
                    'Total Appts',
                    totalAppointments.toString(),
                    'All time',
                    Icons.calendar_month,
                    AppColors.primary)),
            const SizedBox(width: 8),
            Expanded(
                child: _buildMetricItem(
                    theme,
                    'Assigned',
                    activePatients.toString(),
                    'Assigned',
                    Icons.people,
                    AppColors.secondary)),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(Icons.trending_up, color: AppColors.success, size: 18),
              const SizedBox(width: 8),
              Text('Completion Rate: ', style: theme.textTheme.bodyMedium),
              Text('$completionRate%',
                  style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold, color: AppColors.success)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessMetricsCard(ThemeData theme, Map<String, dynamic> rates,
      int completedAppointments, int totalAppointments) {
    final successRate = rates['completionRate'] ?? '0%';
    final cancellationRate = rates['missedRate'] ?? '0%';
    final reschedulingRate = rates['reschedulingRate'] ?? '0%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRateItem(theme, 'Completion Rate', successRate, 'Completed',
            Icons.check_circle, AppColors.success),
        const SizedBox(height: 8),
        _buildRateItem(theme, 'Cancellation Rate', cancellationRate,
            'Missed/Cancelled', Icons.cancel, AppColors.error),
        const SizedBox(height: 8),
        _buildRateItem(theme, 'Rescheduling Rate', reschedulingRate,
            'Rescheduled', Icons.schedule, AppColors.warning),
      ],
    );
  }

  Widget _buildPatientInsightsCard(
      ThemeData theme, Map<String, dynamic> patientStats, int activePatients) {
    final newPatientsThisMonth = patientStats['newPatientsThisMonth'] ?? 0;
    final averageAppointmentsPerPatient =
        patientStats['averageAppointmentsPerPatient'] ?? '0';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: _buildMetricItem(
                    theme,
                    'New',
                    newPatientsThisMonth.toString(),
                    'This month',
                    Icons.person_add,
                    AppColors.success)),
            const SizedBox(width: 8),
            Expanded(
                child: _buildMetricItem(
                    theme,
                    'Avg/Patient',
                    averageAppointmentsPerPatient,
                    'Avg engagement',
                    Icons.analytics,
                    AppColors.info)),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentActivityCard(ThemeData theme) {
    // Get recent appointments for detailed activity
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    final recentAppointments = _appointments.where((apt) {
      final aptDate = DateTime.tryParse(apt['date'] ?? '') ?? DateTime(2000);
      return aptDate.isAfter(thirtyDaysAgo);
    }).toList();

    // Sort by date (most recent first)
    recentAppointments.sort((a, b) {
      final aDate = DateTime.tryParse(a['date'] ?? '') ?? DateTime(2000);
      final bDate = DateTime.tryParse(b['date'] ?? '') ?? DateTime(2000);
      return bDate.compareTo(aDate);
    });

    // Take only the last 5 appointments
    final recentActivity = recentAppointments.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recentActivity.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.history, color: AppColors.grey, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'No recent activity',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...recentActivity.map((apt) => _buildActivityItem(theme, apt)),
      ],
    );
  }

  Widget _buildActivityItem(ThemeData theme, Map<String, dynamic> apt) {
    final date = DateTime.tryParse(apt['date'] ?? '') ?? DateTime(2000);
    final formattedDate = DateFormat('MMM d, yyyy').format(date);
    final time = apt['time'] ?? 'No time specified';
    final patientName = apt['patientName'] ?? 'Unknown Patient';
    final status = apt['status'].toString().toLowerCase();
    final statusColor = _getStatusColor(status.toUpperCase());
    final statusText = status.toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.grey300),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.calendar_today,
              color: statusColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patientName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '$formattedDate at $time',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w500,
                fontSize: 10,
              ),
            ),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  fontSize: 14,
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

  Widget _buildRateItem(
    ThemeData theme,
    String label,
    String rate,
    String description,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  rate,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontSize: 24,
                  ),
                ),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(width: 12),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ],
    );
  }

  Widget _buildPatientCard(ThemeData theme, Patient patient) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () {
          _navigateToPatientDashboard(patient);
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.person,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.phone,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            patient.patientInfo.phoneNumber,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.cake,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('dd MMM yyyy').format(patient.dateOfBirth),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToPatientDashboard(Patient patient) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            GlobalViewPatientDashBoardScreen(patientId: patient.user.id),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'scheduled':
      case 'pending':
        return AppColors.blue;
      case 'rescheduled':
        return AppColors.orange;
      case 'missed':
        return AppColors.red;
      case 'completed':
        return AppColors.green;
      default:
        return AppColors.grey;
    }
  }
}
