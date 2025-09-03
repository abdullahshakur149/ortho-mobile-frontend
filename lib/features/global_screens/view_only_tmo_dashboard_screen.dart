import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:intl/intl.dart';
import 'package:orthorec/apis/supervisor_api_service.dart';
import 'package:orthorec/features/supervisor/screens/patient_dashboard.dart';

class ViewOnlyTMODashboardScreen extends StatefulWidget {
  final String tmoId;
  final bool isViewOnly;
  final Map<String, dynamic>? staffDetails;

  const ViewOnlyTMODashboardScreen({
    super.key,
    required this.tmoId,
    this.isViewOnly = false,
    this.staffDetails,
  });

  @override
  State<ViewOnlyTMODashboardScreen> createState() =>
      _ViewOnlyTMODashboardScreenState();
}

class _ViewOnlyTMODashboardScreenState
    extends State<ViewOnlyTMODashboardScreen> {
  final SupervisorApiService _supervisorApiService = SupervisorApiService();
  bool _isLoading = false;
  List<Map<String, dynamic>> _patients = [];
  List<Map<String, dynamic>> _appointments = [];
  bool _isInitialized = false;
  // ignore: unused_field
  int _totalPatients = 0;
  // ignore: unused_field
  int _activeCases = 0;
  // ignore: unused_field
  int _pendingAppointments = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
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
      // Use only getStaffDetails to fetch all required data
      final staffDetails =
          await _supervisorApiService.getStaffDetails(widget.tmoId);
      // Parse statistics from staffDetails
      final statistics = staffDetails['statistics'] ?? {};
      // Appointments: use today's appointments if available, else empty list
      final todayAppointments =
          (statistics['todayAppointments'] as List?) ?? [];
      _appointments = todayAppointments.map<Map<String, dynamic>>((apt) {
        final date = apt['time'] != null
            ? DateTime.tryParse(apt['time'].toString())
            : null;
        return {
          ...apt,
          'date': date,
          'time': apt['time'] ?? '',
          'patientName': apt['patient']?['name'] ?? 'Unknown Patient',
          'statusColor': _getStatusColor(apt['status'] ?? 'Pending'),
          'patientId': apt['patient']?['id'],
        };
      }).toList();
      // Assigned patients: map assignedPatientIds to patient maps and fetch names
      final assignedPatientIds =
          (statistics['assignedPatientIds'] as List?) ?? [];
      final List<Map<String, dynamic>> fetchedPatients = [];
      await Future.wait(assignedPatientIds.map((id) async {
        try {
          final patientInfo =
              await _supervisorApiService.getPatientFullInfo(id.toString());
          print('Fetched patientInfo for $id: $patientInfo');
          String name = 'Unknown';
          if (patientInfo['user'] != null &&
              patientInfo['user']['fullName'] != null) {
            name = patientInfo['user']['fullName'];
          } else if (patientInfo['fullName'] != null) {
            name = patientInfo['fullName'];
          } else if (patientInfo['name'] != null) {
            name = patientInfo['name'];
          } else {
            name = (patientInfo.entries
                .firstWhere((e) => e.value is String,
                    orElse: () => const MapEntry('unknown', 'Unknown'))
                .value);
          }
          fetchedPatients.add({
            'id': id.toString(),
            'fullName': name,
          });
        } catch (e) {
          fetchedPatients.add({
            'id': id.toString(),
            'fullName': 'Unknown',
          });
        }
      }));
      _patients = fetchedPatients;
      // Calculate statistics
      _totalPatients = statistics['assignedPatients'] ?? 0;
      _activeCases = _totalPatients;
      _pendingAppointments =
          (statistics['appointments']?['pending'] ?? 0) as int? ?? 0;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: 𝙴𝚛𝚛𝚘𝚛: ' + e.toString()),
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

  String _getTMOName() {
    if (widget.staffDetails != null) {
      return widget.staffDetails!['fullName'] ?? 'Unknown TMO';
    }
    return 'TMO';
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    DateTime? parsed;
    if (date is DateTime) {
      parsed = date;
    } else if (date is String && date.isNotEmpty) {
      parsed = DateTime.tryParse(date);
    }
    if (parsed == null) return date.toString();
    // If time is midnight, show only date; else show date and time
    if (parsed.hour == 0 && parsed.minute == 0 && parsed.second == 0) {
      return DateFormat('dd MMM yyyy').format(parsed);
    } else {
      return DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroSection(),
                    const SizedBox(height: 20),
                    _buildMainContent(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeroSection() {
    // Get statistics from staffDetails if available
    final Map<String, dynamic>? stats = (widget.staffDetails != null)
        ? widget.staffDetails!['statistics'] as Map<String, dynamic>?
        : null;
    final appointmentsStats =
        stats?['appointments'] as Map<String, dynamic>? ?? {};
    final assignedPatients = stats?['assignedPatients'] ?? 0;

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
                      onPressed: () => Navigator.of(context).pop(),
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
                          'TMO Dashboard',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          _getTMOName(),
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
                      'TMO',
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
                      Icons.medical_services,
                      color: AppColors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Stats section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem('Assigned', assignedPatients.toString(),
                        Icons.people, AppColors.primary),
                    _buildStatItem(
                        'Total',
                        (appointmentsStats['total'] ?? 0).toString(),
                        Icons.event,
                        AppColors.blue),
                    _buildStatItem(
                        'Scheduled',
                        (appointmentsStats['scheduled'] ?? 0).toString(),
                        Icons.schedule,
                        AppColors.secondary),
                    _buildStatItem(
                        'Completed',
                        (appointmentsStats['completed'] ?? 0).toString(),
                        Icons.check_circle,
                        AppColors.success),
                    _buildStatItem(
                        'Missed',
                        (appointmentsStats['missed'] ?? 0).toString(),
                        Icons.cancel,
                        AppColors.error),
                    _buildStatItem(
                        'Resched.',
                        (appointmentsStats['rescheduled'] ?? 0).toString(),
                        Icons.update,
                        AppColors.warning),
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
                        'View all patients and appointments for this TMO',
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

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.white, size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.85),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildMainContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('TMO Information', Icons.person),
          const SizedBox(height: 16),
          _buildTMOInfoCard(),
          const SizedBox(height: 24),
          _buildSectionHeader('Assigned Patients', Icons.people),
          const SizedBox(height: 16),
          _buildPatientsList(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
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
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildTMOInfoCard() {
    // Prefer staffDetails if available, else fallback to first appointment's assignedTMO
    Map<String, dynamic>? info = widget.staffDetails;
    if (info == null && _appointments.isNotEmpty) {
      final firstTMO =
          _appointments.first['tmo'] ?? _appointments.first['assignedTMO'];
      if (firstTMO != null) {
        info = firstTMO;
      }
    }
    if (info == null) {
      return Container(
        padding: const EdgeInsets.all(16),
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
        child: Text('TMO info not available',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            )),
      );
    }

    // Helper for display-only fields
    Widget displayField(String label, String? value, {IconData? icon}) {
      if (value == null || value.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            if (icon != null) Icon(icon, size: 18, color: AppColors.primary),
            if (icon != null) const SizedBox(width: 8),
            Text('$label: ',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                )),
            Expanded(
                child: Text(
                    (label.toLowerCase().contains('date') ||
                            label.toLowerCase().contains('dob'))
                        ? _formatDate(value)
                        : value,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ))),
          ],
        ),
      );
    }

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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            displayField('Full Name', info['fullName'], icon: Icons.person),
            displayField('Email', info['email'], icon: Icons.email),
            displayField('Phone Number', info['phoneNumber'],
                icon: Icons.phone),
            displayField('Role', info['role'], icon: Icons.badge),
            displayField('Specialization', info['specialization'],
                icon: Icons.star),
            displayField('Gender', info['gender'], icon: Icons.wc),
            displayField('Address', info['address'], icon: Icons.home),
            displayField('Active', info['isActive']?.toString(),
                icon: Icons.check_circle),
            displayField('Created At', _formatDate(info['createdAt']),
                icon: Icons.calendar_today),
            displayField('Updated At', _formatDate(info['updatedAt']),
                icon: Icons.update),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientsList() {
    if (_patients.isEmpty) {
      return Material(
        elevation: 5,
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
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
          child: Column(
            children: [
              Icon(
                Icons.people_outline,
                size: 48,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                'No patients assigned',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'This TMO currently has no patients assigned',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return Material(
      elevation: 5,
      color: Colors.transparent,
      child: Column(
        children: _patients
            .map((patient) => GestureDetector(
                  onTap: () async {
                    final patientId = patient['id'] ?? patient['_id'];
                    if (patientId != null) {
                      try {
                        if (!mounted) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PatientDashBoardScreen(
                              patientId: patientId.toString(),
                            ),
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  'Failed to load patient info:  𝙴𝚛𝚛𝚘𝚛: ' +
                                      e.toString())),
                        );
                      }
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadow.withValues(alpha: 0.06),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                          spreadRadius: 0,
                        ),
                      ],
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Row(
                        children: [
                          Icon(Icons.person,
                              color: AppColors.primary, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (patient['fullName'] ??
                                      patient['name'] ??
                                      'Unknown'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'ID: ' + (patient['id'] ?? 'N/A'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.arrow_forward_ios,
                              color: AppColors.textSecondary, size: 14),
                        ],
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled':
        return AppColors.blue;
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      case 'pending':
        return AppColors.warning;
      default:
        return AppColors.grey;
    }
  }
}
