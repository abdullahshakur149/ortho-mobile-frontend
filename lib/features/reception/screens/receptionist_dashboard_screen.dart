import 'package:flutter/material.dart';
import 'package:orthorec/core/constants/app_constants.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/features/reception/screens/edit_patient_screen.dart';
import 'package:orthorec/features/reception/domain/models/patient.dart'
    as reception_patient;
import 'package:orthorec/apis/receptionist_api_service.dart';
import 'package:orthorec/features/reception/screens/tmo_details_screen.dart';
import 'package:orthorec/features/reception/screens/receptionist_profile_screen.dart';

class ReceptionistDashboardScreen extends StatefulWidget {
  final String receptionistId;
  final bool isViewOnly;
  final String assistantNameFromLogin;

  const ReceptionistDashboardScreen({
    super.key,
    required this.receptionistId,
    this.isViewOnly = false,
    required this.assistantNameFromLogin,
  });

  @override
  State<ReceptionistDashboardScreen> createState() =>
      _ReceptionistDashboardScreenState();
}

class _ReceptionistDashboardScreenState
    extends State<ReceptionistDashboardScreen> {
  bool _isLoading = false;
  int _selectedTabIndex = 0;
  String? _error;
  // ignore: unused_field
  late String _assistantName;
  List<Map<String, dynamic>> _enrichedAppointments = [];
  List<Map<String, dynamic>> _patients = [];
  // ignore: unused_field
  List<Map<String, dynamic>> _todayAppointments = [];
  int _totalPatients = 0;
  int _activeTmos = 0;
  int _todayAppointmentsCount = 0;
  final _receptionistApiService = ReceptionistApiService();

  // Search functionality
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  // ignore: unused_field
  List<Map<String, dynamic>> _filteredAppointments = [];
  // ignore: unused_field
  List<Map<String, dynamic>> _filteredPatients = [];

  @override
  void initState() {
    super.initState();
    _assistantName = widget.assistantNameFromLogin;
    _loadPatientsAndAppointments();

    // Initialize search
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase().trim();
      _performSearch();
    });
  }

  void _performSearch() {
    if (_searchQuery.isEmpty) {
      _filteredAppointments = _enrichedAppointments;
      _filteredPatients = _patients;
    } else {
      if (_selectedTabIndex == 0) {
        // Search in TMOs
        _filteredAppointments = _enrichedAppointments.where((tmoGroup) {
          final tmo = tmoGroup['tmo'] ?? {};
          final tmoName = (tmo['fullName'] ?? '').toString().toLowerCase();
          final specialization =
              (tmo['specialization'] ?? '').toString().toLowerCase();
          final email = (tmo['email'] ?? '').toString().toLowerCase();
          final phone = (tmo['phoneNumber'] ?? '').toString().toLowerCase();

          return tmoName.contains(_searchQuery) ||
              specialization.contains(_searchQuery) ||
              email.contains(_searchQuery) ||
              phone.contains(_searchQuery);
        }).toList();
      } else {
        // Search in Patients
        _filteredPatients = _patients.where((patient) {
          final name = (patient['name'] ?? patient['fullName'] ?? '')
              .toString()
              .toLowerCase();
          final id = (patient['id'] ?? '').toString().toLowerCase();
          final gender = (patient['gender'] ?? '').toString().toLowerCase();
          final phone = (patient['phoneNumber'] ?? '').toString().toLowerCase();
          final email = (patient['email'] ?? '').toString().toLowerCase();

          return name.contains(_searchQuery) ||
              id.contains(_searchQuery) ||
              gender.contains(_searchQuery) ||
              phone.contains(_searchQuery) ||
              email.contains(_searchQuery);
        }).toList();
      }
    }
  }

  Future<void> _loadPatientsAndAppointments() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Fetch appointments and patients directly from API
      final appointments = await _receptionistApiService.getTmosWithPatients();
      final patients = await _receptionistApiService.getAllPatients();

      // Calculate today's appointments
      final today = DateTime.now();
      final todayAppointments = appointments.where((appointment) {
        if (appointment['appointments'] != null) {
          final appointmentList = appointment['appointments'] as List;
          return appointmentList.any((apt) {
            try {
              final aptDate = DateTime.parse(apt['appointmentDate'] ?? '');
              return aptDate.year == today.year &&
                  aptDate.month == today.month &&
                  aptDate.day == today.day;
            } catch (e) {
              return false;
            }
          });
        }
        return false;
      }).toList();

      if (!mounted) return;

      setState(() {
        _enrichedAppointments = appointments;
        _patients = patients;
        _todayAppointments = todayAppointments;
        _totalPatients = patients.length;
        _activeTmos = appointments.length;
        _todayAppointmentsCount = todayAppointments.length;
        _isLoading = false;
        _error = null;

        // Initialize filtered lists
        _filteredAppointments = appointments;
        _filteredPatients = patients;
      });
    } catch (e) {
      print('Error loading data: $e');
      if (!mounted) return;

      setState(() {
        _error = 'Failed to load data. Please try again.';
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppColors.error,
          action: SnackBarAction(
            label: 'Retry',
            textColor: AppColors.textLight,
            onPressed: _loadPatientsAndAppointments,
          ),
        ),
      );
    }
  }

  void _navigateToAddPatient() async {
    if (widget.isViewOnly) return; // Prevent navigation in view-only mode
    final result = await Navigator.pushNamed(context, '/patient-register');
    if (result == true) {
      await _loadPatientsAndAppointments();
    }
  }

  void _navigateToEditPatient(Map<String, dynamic> patientData) async {
    if (widget.isViewOnly) return;

    // Fetch latest patient details from API
    Map<String, dynamic> details;
    try {
      details = await _receptionistApiService.getPatientDetails(
        patientData['id'] as String,
      );
    } catch (e) {
      // Fallback to passed patientData if API fails
      details = patientData;
    }

    final receptionistPatient = reception_patient.Patient(
      id: details['id'] as String? ?? patientData['id'] as String,
      name: details['fullName'] as String? ??
          details['name'] as String? ??
          patientData['fullName'] as String? ??
          '',
      email:
          details['email'] as String? ?? patientData['email'] as String? ?? '',
      dateOfBirth: DateTime.parse(
        details['dateOfBirth'] as String? ??
            details['dob'] as String? ??
            patientData['dateOfBirth'] as String? ??
            DateTime.now().toIso8601String(),
      ),
      fatherName: details['fatherName'] as String? ??
          details['fathername'] as String? ??
          patientData['fatherName'] as String? ??
          '',
      phoneNumber: details['phoneNumber'] as String? ??
          patientData['phoneNumber'] as String? ??
          '',
      gender: details['gender'] as String? ??
          patientData['gender'] as String? ??
          '',
      address: details['address'] as String? ??
          patientData['address'] as String? ??
          '',
    );

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditPatientScreen(patient: receptionistPatient),
      ),
    );

    if (result == true) {
      await _loadPatientsAndAppointments();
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
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          color: AppColors.red400, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadPatientsAndAppointments,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadPatientsAndAppointments,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        _buildHeroSection(theme),
                        _buildTabBar(theme),
                        SizedBox(
                          height: MediaQuery.of(context).size.height -
                              300, // Adjusted for hero section
                          child: _buildTabContent(theme),
                        ),
                      ],
                    ),
                  ),
                ),
      floatingActionButton: widget.isViewOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: _navigateToAddPatient,
              label: const Text('Add New Patient'),
              icon: const Icon(Icons.person_add),
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReceptionistProfileScreen(
                              receptionistId: widget.receptionistId,
                              receptionistNameFromLogin:
                                  widget.assistantNameFromLogin,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child:
                          Icon(Icons.person, color: AppColors.white, size: 24),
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
                          _assistantName,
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
                      'Receptionist',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.logout, color: AppColors.white),
                      onPressed: () => AppConstants.handleLogout(context),
                      tooltip: 'Logout',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildHeroStat(
                      theme,
                      'Total Patients',
                      _totalPatients.toString(),
                      Icons.people,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildHeroStat(
                      theme,
                      'Active TMOs',
                      _activeTmos.toString(),
                      Icons.medical_services,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildHeroStat(
                      theme,
                      'Today\'s Appointments',
                      _todayAppointmentsCount.toString(),
                      Icons.calendar_today,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      color: AppColors.white.withValues(alpha: 0.8),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                        ),
                        decoration: InputDecoration(
                          hintText: _selectedTabIndex == 0
                              ? 'Search TMOs by name, specialization, email...'
                              : 'Search patients by name, ID, phone...',
                          hintStyle: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.6),
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: AppColors.white.withValues(alpha: 0.8),
                          size: 20,
                        ),
                        onPressed: () {
                          _searchController.clear();
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 24,
                          minHeight: 24,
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

  Widget _buildHeroStat(
    ThemeData theme,
    String label,
    String value,
    IconData icon,
  ) {
    return Container(
      width: (MediaQuery.of(context).size.width - 64) /
          3, // Equal width for 3 items with padding
      height: 100, // Fixed height for consistency
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.white, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.white.withValues(alpha: 0.8),
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildTab(theme, 'TMOs', 0),
          _buildTab(theme, 'Patients', 1),
        ],
      ),
    );
  }

  Widget _buildTab(ThemeData theme, String label, int index) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTabIndex = index;
            // Clear search when switching tabs
            _searchController.clear();
            _searchQuery = '';
            _performSearch();
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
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
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildAppointmentsTab(ThemeData theme) {
    if (_filteredAppointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _searchQuery.isNotEmpty ? Icons.search_off : Icons.calendar_today,
              size: 48,
              color: AppColors.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty
                  ? 'No TMOs found matching "$_searchQuery"'
                  : 'No TMOs found',
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.background.withValues(alpha: 0.6),
              ),
            ),
            if (_searchQuery.isNotEmpty) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  _searchController.clear();
                },
                child: const Text('Clear search'),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPatientsAndAppointments,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredAppointments.length,
        itemBuilder: (context, tmoIndex) {
          final tmoGroup = _filteredAppointments[tmoIndex];
          final tmo = tmoGroup['tmo'] ?? {};
          final patients = tmoGroup['patients'] as List? ?? [];

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TmoDetailsScreen(tmoGroup: tmoGroup),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.medical_services,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tmo['fullName'] ?? 'Unknown TMO',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tmo['specialization'] ?? 'No specialization',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.onSurface
                                      .withValues(alpha: 0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: AppColors.primary,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTmoInfoItem(
                            theme,
                            Icons.email,
                            'Email',
                            tmo['email'] ?? 'N/A',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTmoInfoItem(
                            theme,
                            Icons.phone,
                            'Phone',
                            tmo['phoneNumber'] ?? 'N/A',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.people,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${patients.length} Patients',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500,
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
        },
      ),
    );
  }

  Widget _buildTmoInfoItem(
      ThemeData theme, IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.onSurface.withValues(alpha: 0.5),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurface.withValues(alpha: 0.5),
                  fontSize: 10,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPatientsTab(ThemeData theme) {
    if (_filteredPatients.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _searchQuery.isNotEmpty ? Icons.search_off : Icons.people,
              size: 48,
              color: AppColors.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty
                  ? 'No patients found matching "$_searchQuery"'
                  : 'No patients found',
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.background.withValues(alpha: 0.6),
              ),
            ),
            if (_searchQuery.isNotEmpty) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  _searchController.clear();
                },
                child: const Text('Clear search'),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPatientsAndAppointments,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredPatients.length,
        itemBuilder: (context, index) {
          final patient = _filteredPatients[index];
          return _buildPatientCard(theme, patient);
        },
      ),
    );
  }

  Widget _buildPatientCard(ThemeData theme, Map<String, dynamic> patient) {
    // Patient name for patient card
    String patientCardName = '';
    if (patient['name'] != null &&
        patient['name'].toString().trim().isNotEmpty) {
      patientCardName = patient['name'].toString();
    } else if (patient['fullName'] != null &&
        patient['fullName'].toString().trim().isNotEmpty) {
      patientCardName = patient['fullName'].toString();
    } else {
      patientCardName = 'Unknown';
    }

    // Initials for avatar
    String initials = '?';
    if (patientCardName.trim().isNotEmpty) {
      initials = patientCardName
          .trim()
          .split(' ')
          .map((e) => e.isNotEmpty ? e[0] : '')
          .join();
      if (initials.isEmpty) initials = '?';
    }

    // Calculate age from date of birth
    String ageText = 'N/A';
    try {
      if (patient['dateOfBirth'] != null) {
        final dob = DateTime.parse(patient['dateOfBirth'].toString());
        final now = DateTime.now();
        int age = now.year - dob.year;
        if (now.month < dob.month ||
            (now.month == dob.month && now.day < dob.day)) {
          age--;
        }
        ageText = '$age years';
      }
    } catch (e) {
      ageText = 'N/A';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: widget.isViewOnly ? null : () => _navigateToEditPatient(patient),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            patientCardName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        if (!widget.isViewOnly)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.edit,
                              color: AppColors.primary,
                              size: 16,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildPatientInfoItem(
                            theme,
                            Icons.badge,
                            'ID',
                            patient['id']?.toString() ?? 'N/A',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildPatientInfoItem(
                            theme,
                            Icons.person,
                            'Gender',
                            patient['gender']?.toString() ?? 'Not specified',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildPatientInfoItem(
                            theme,
                            Icons.cake,
                            'Age',
                            ageText,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildPatientInfoItem(
                            theme,
                            Icons.phone,
                            'Contact',
                            patient['phoneNumber']?.toString() ??
                                'Not provided',
                          ),
                        ),
                      ],
                    ),
                    if (patient['email'] != null &&
                        patient['email'].toString().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _buildPatientInfoItem(
                        theme,
                        Icons.email,
                        'Email',
                        patient['email'].toString(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPatientInfoItem(
      ThemeData theme, IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: AppColors.onSurface.withValues(alpha: 0.5),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurface.withValues(alpha: 0.5),
                  fontSize: 10,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
