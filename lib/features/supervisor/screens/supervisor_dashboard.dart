import 'package:flutter/material.dart';
import 'package:orthorec/features/supervisor/screens/today_tmo_appointment_screen.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/core/constants/app_constants.dart';
import 'package:orthorec/apis/supervisor_api_service.dart';

class SupervisorDashboard extends StatefulWidget {
  final String supervisorId;
  final String? supervisorNameFromLogin;
  const SupervisorDashboard({
    super.key,
    required this.supervisorId,
    this.supervisorNameFromLogin,
  });

  @override
  State<SupervisorDashboard> createState() => _SupervisorDashboardState();
}

class _SupervisorDashboardState extends State<SupervisorDashboard> {
  final SupervisorApiService _supervisorApiService = SupervisorApiService();
  late String _supervisorName;
  // ignore: unused_field
  List<Map<String, dynamic>> _staff = [];
  // ignore: unused_field
  List<Map<String, dynamic>> _patients = [];
  // ignore: unused_field
  List<Map<String, dynamic>> _assignments = [];
  bool _isLoading = true;
  int _totalStaff = 0;
  // ignore: unused_field
  int _totalPatients = 0;
  // ignore: unused_field
  int _totalAssignments = 0;
  // ignore: unused_field
  int _activePatients = 0;
  // ignore: unused_field
  int _totalAppointments = 0;
  Map<String, dynamic> _analytics = {};
  bool _isStatsExpanded = false;

  @override
  void initState() {
    super.initState();
    _supervisorName = widget.supervisorNameFromLogin ?? 'Unknown Faculty';
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      // Fetch staff
      _staff = await _supervisorApiService.getAllStaff();
      // Fetch patients
      _patients = await _supervisorApiService.getPatients();
      // Fetch assignments
      _assignments = await _supervisorApiService.getPatientAssignments();

      // Calculate statistics
      _totalStaff = _staff.length;
      _totalPatients = _patients.length;
      _totalAssignments = _assignments.length;

      // Calculate patient status breakdown
      // Include Active, Pending, and Discharged/Completed cases in the active patients count
      _activePatients = _patients
          .where(
            (p) {
              final status = _getPatientStatus(p);
              return status == 'Active' || 
                     status == 'Pending' || 
                     status == 'Discharged' ||
                     status == 'Completed';
            },
          )
          .length;

      // Calculate total appointments if available
      if (_analytics.isNotEmpty) {
        final overview = _analytics['overview'] ?? {};
        _totalAppointments = overview['totalAppointments'] ?? 0;
      } else {
        // Fallback: try to get appointments from assignments
        _totalAppointments = _assignments.length;
      }
    } catch (e) {
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getPatientStatus(Map<String, dynamic> patient) {
    return (patient['status'] ?? 'Active').toString();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: Scaffold(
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
                    _buildQuickActions(),
                    _buildMainSections(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader() {
    // Get analytics data if available
    final overview = _analytics['overview'] ?? {};
    final activeCases = overview['activeCases'] ?? _activePatients;

    // Calculate TMOs and Assistants from staff data
    final totalTMOs = _staff
        .where((member) => member['role']?.toString().toLowerCase() == 'tmo')
        .length;
    final totalAssistants = _staff
        .where((member) =>
            member['role']?.toString().toLowerCase() == 'receptionist')
        .length;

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
                    height: 40,
                    width: 40,
                    padding: const EdgeInsets.all(0),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.person,
                          color: AppColors.white, size: 18),
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/supervisor-profile',
                          arguments: {
                            'supervisorId': widget.supervisorId,
                            'supervisorNameFromLogin':
                                widget.supervisorNameFromLogin,
                          },
                        );
                      },
                      tooltip: 'Profile',
                      padding: const EdgeInsets.all(4),
                      constraints:
                          const BoxConstraints(minWidth: 25, minHeight: 25),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          _supervisorName,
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
                      'Faculty',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 9,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    height: 40,
                    width: 40,
                    padding: const EdgeInsets.all(0),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.logout,
                          color: AppColors.white, size: 18),
                      onPressed: () => AppConstants.handleLogout(context),
                      tooltip: 'Logout',
                      padding: const EdgeInsets.all(4),
                      constraints:
                          const BoxConstraints(minWidth: 25, minHeight: 25),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Collapsible stats section
              AnimatedSize(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
                child: _isStatsExpanded
                    ? AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: 1.0,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, -0.1),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: const AlwaysStoppedAnimation(1.0),
                            curve: Curves.easeOutCubic,
                          )),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color:
                                        AppColors.white.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildSimpleStat(
                                            'Staff',
                                            _totalStaff.toString(),
                                            Icons.people,
                                          ),
                                        ),
                                        Container(
                                          width: 1,
                                          height: 35,
                                          color: AppColors.white
                                              .withValues(alpha: 0.2),
                                        ),
                                        Expanded(
                                          child: _buildSimpleStat(
                                            'TMOs',
                                            totalTMOs.toString(),
                                            Icons.medical_services,
                                          ),
                                        ),
                                        Container(
                                          width: 1,
                                          height: 35,
                                          color: AppColors.white
                                              .withValues(alpha: 0.2),
                                        ),
                                        Expanded(
                                          child: _buildSimpleStat(
                                            'Patients',
                                            _totalPatients.toString(),
                                            Icons.person,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      width: double.infinity,
                                      height: 1,
                                      color: AppColors.white
                                          .withValues(alpha: 0.2),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildSimpleStat(
                                            'Active Cases',
                                            activeCases.toString(),
                                            Icons.assignment,
                                          ),
                                        ),
                                        Container(
                                          width: 1,
                                          height: 35,
                                          color: AppColors.white
                                              .withValues(alpha: 0.2),
                                        ),
                                        Expanded(
                                          child: _buildSimpleStat(
                                            'Assignments',
                                            _totalAssignments.toString(),
                                            Icons.link,
                                          ),
                                        ),
                                        Container(
                                          width: 1,
                                          height: 35,
                                          color: AppColors.white
                                              .withValues(alpha: 0.2),
                                        ),
                                        Expanded(
                                          child: _buildSimpleStat(
                                            'Assistants',
                                            totalAssistants.toString(),
                                            Icons.support_agent,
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
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color:
                                        AppColors.white.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      color: AppColors.white
                                          .withValues(alpha: 0.8),
                                      size: 12,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Last updated: ${DateTime.now().toString().substring(11, 16)}',
                                      style: TextStyle(
                                        color: AppColors.white
                                            .withValues(alpha: 0.8),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(
                height: 10,
              ),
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
                          _isStatsExpanded
                              ? 'Hide Statistics'
                              : 'Show Statistics',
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
          ),
        ),
      ),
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

  Widget _buildQuickActions() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildActionCard(
            'Create New Account',
            Icons.person_add,
            AppColors.primary,
            'Add new staff member to the system',
            () {
              Navigator.pushNamed(context, '/create-staff');
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  'Assign Patient',
                  Icons.people_alt,
                  AppColors.success,
                  'Manage patient assignments',
                  () {
                    Navigator.pushNamed(context, '/assign-patients');
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionCard(
                  'Manage Staff',
                  Icons.people,
                  AppColors.secondary,
                  'View all staff members',
                  () {
                    Navigator.pushNamed(context, '/user-list');
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainSections() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Main Sections',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            'Today\'s TMO Appointments',
            Icons.today,
            AppColors.success,
            'View all TMO appointments scheduled for today',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TodayTMOAppointmentsScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            'Patient Treatment Progress',
            Icons.medical_services,
            AppColors.warning,
            'Monitor treatment progress and status',
            () {
              Navigator.pushNamed(context, '/treatment-status');
            },
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            'TMO Management',
            Icons.people,
            AppColors.primary,
            'Manage TMOs and their assignments',
            () {
              Navigator.pushNamed(context, '/tmo-management');
            },
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            'Analytics',
            Icons.analytics,
            AppColors.secondary,
            'View detailed reports and insights',
            () {
              Navigator.pushNamed(context, '/analytics');
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildSectionCard(
    String title,
    IconData icon,
    Color color,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
