import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/apis/supervisor_api_service.dart';
import 'package:orthorec/features/supervisor/screens/appointment_details_screen.dart';

class PatientDashBoardScreen extends StatefulWidget {
  final String patientId;

  const PatientDashBoardScreen({super.key, required this.patientId});

  @override
  State<PatientDashBoardScreen> createState() => _PatientDashBoardScreenState();
}

class _PatientDashBoardScreenState extends State<PatientDashBoardScreen>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? _patientData;
  final TextEditingController _symptomsController = TextEditingController();
  final TextEditingController _conditionsController = TextEditingController();
  final TextEditingController _pastDiseasesController = TextEditingController();
  final TextEditingController _allergiesController = TextEditingController();
  final TextEditingController _medicationsController = TextEditingController();
  final TextEditingController _familyHistoryController =
      TextEditingController();
  final TextEditingController _lifestyleController = TextEditingController();
  final TextEditingController _surgicalHistoryController =
      TextEditingController();
  bool _isLoading = false;
  bool _isInitialized = false;
  final SupervisorApiService _supervisorApiService = SupervisorApiService();

  // Collapsible state
  bool _basicInfoOpen = true;
  bool _medicalInfoOpen = false;
  bool _appointmentsOpen = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _loadPatientData();
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _symptomsController.dispose();
    _conditionsController.dispose();
    _pastDiseasesController.dispose();
    _allergiesController.dispose();
    _medicationsController.dispose();
    _familyHistoryController.dispose();
    _lifestyleController.dispose();
    _surgicalHistoryController.dispose();
    super.dispose();
  }

  Future<void> _loadPatientData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data =
          await _supervisorApiService.getPatientFullInfo(widget.patientId);
      setState(() {
        _patientData = data;
      });
    } catch (e) {
      if (mounted) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error loading patient data: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: _isLoading || _patientData == null
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadPatientData,
                child: SingleChildScrollView(
                  child: _buildMainContent(theme),
                ),
              ),
      ),
    );
  }

  Widget _buildMainContent(ThemeData theme) {
    final userData = _patientData!['user'] ?? {};
    final patientDetailsList = _patientData!['patientDetails'] as List?;
    final patientDetails =
        patientDetailsList != null && patientDetailsList.isNotEmpty
            ? patientDetailsList.last
            : {};
    final hasPatientDetails = patientDetails.isNotEmpty;
    final personalInfo = {
      'name': userData['fullName'] ?? userData['name'] ?? 'Unknown Patient',
      'gender': userData['gender'] ?? 'N/A',
      'phoneNumber': userData['phoneNumber'] ?? 'N/A',
      'dob': userData['dob'] ??
          userData['dateOfBirth'] ??
          DateTime.now().toIso8601String(),
      'address': userData['address'] ?? 'N/A',
      'email': userData['email'] ?? 'N/A',
      'fatherName': userData['fathername'] ?? userData['fatherName'] ?? 'N/A',
    };
    final assignmentInfo = {
      'status': hasPatientDetails
          ? (patientDetails['status'] ?? 'Unknown')
          : 'No assignment data',
      'assignedAt':
          hasPatientDetails ? (patientDetails['assignedAt'] ?? 'N/A') : 'N/A',
      'assignedBy': hasPatientDetails
          ? (patientDetails['assignedBy']?['fullName'] ?? 'N/A')
          : 'N/A',
      'assignedTMO': hasPatientDetails
          ? (patientDetails['assignedTMO']?['fullName'] ?? 'N/A')
          : 'N/A',
    };
    final appointments = hasPatientDetails
        ? (patientDetails['appointments'] as List? ?? [])
        : [];

    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 20, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(theme, personalInfo),
          const SizedBox(height: 20),
          _buildCollapsibleCard(
            theme,
            title: 'Basic Info',
            icon: Icons.info,
            isOpen: _basicInfoOpen,
            onToggle: (open) {
              setState(() {
                _basicInfoOpen = open;
                if (open) {
                  _medicalInfoOpen = false;
                  _appointmentsOpen = false;
                }
              });
            },
            child: _buildBasicInfoContent(theme, personalInfo, assignmentInfo),
          ),
          const SizedBox(height: 14),
          _buildCollapsibleCard(
            theme,
            title: 'Medical Info',
            icon: Icons.medical_information,
            isOpen: _medicalInfoOpen,
            onToggle: (open) {
              setState(() {
                _medicalInfoOpen = open;
                if (open) {
                  _basicInfoOpen = false;
                  _appointmentsOpen = false;
                }
              });
            },
            child: MedicalInfoTab(patientData: _patientData!),
          ),
          const SizedBox(height: 14),
          _buildCollapsibleCard(
            theme,
            title: 'Appointments',
            icon: Icons.calendar_today,
            isOpen: _appointmentsOpen,
            onToggle: (open) {
              setState(() {
                _appointmentsOpen = open;
                if (open) {
                  _basicInfoOpen = false;
                  _medicalInfoOpen = false;
                }
              });
            },
            child: AppointmentsTab(
              appointments: appointments,
              patient: userData,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, Map<String, dynamic> personalInfo) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.white),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: 'Back',
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Patient Profile',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.8),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                personalInfo['name'] ?? 'Unknown Patient',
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
            'Patient',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCollapsibleCard(
    ThemeData theme, {
    required String title,
    required IconData icon,
    required bool isOpen,
    required ValueChanged<bool> onToggle,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isOpen
              ? AppColors.white.withValues(alpha: 0.18)
              : AppColors.white.withValues(alpha: 0.10),
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => onToggle(!isOpen),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  Icon(icon, color: AppColors.white, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isOpen ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ClipRect(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: isOpen
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                      ),
                      child: child,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoContent(ThemeData theme,
      Map<String, dynamic> personalInfo, Map<String, dynamic> assignmentInfo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildInfoChip(
                theme,
                Icons.person,
                'Gender: \n${personalInfo['gender'].toUpperCase()}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInfoChip(
                theme,
                Icons.phone,
                'Contact: \n${personalInfo['phoneNumber']}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildHeroInfoRow(
            'Age',
            personalInfo['dob'] != null &&
                    personalInfo['dob'].toString().isNotEmpty
                ? _calculateAge(DateTime.parse(personalInfo['dob'].toString()))
                    .toString()
                : 'N/A'),
        _buildHeroInfoRow('Address', personalInfo['address'] ?? 'N/A'),
        _buildHeroInfoRow('Email', personalInfo['email'] ?? 'N/A'),
        _buildHeroInfoRow('Contact', personalInfo['phoneNumber'] ?? 'N/A'),
        _buildHeroInfoRow('Father Name', personalInfo['fatherName'] ?? 'N/A'),
        _buildHeroInfoRow('Assignment Status',
            (assignmentInfo['status'] ?? 'N/A').toString()),
        _buildHeroInfoRow(
            'Assigned At', (assignmentInfo['assignedAt'] ?? 'N/A').toString()),
        _buildHeroInfoRow(
            'Assigned By', (assignmentInfo['assignedBy'] ?? 'N/A').toString()),
        _buildHeroInfoRow('Assigned TMO',
            (assignmentInfo['assignedTMO'] ?? 'N/A').toString()),
      ],
    );
  }

  Widget _buildInfoChip(ThemeData theme, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.white),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.white,
                fontSize: 12,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.normal,
                fontSize: 12,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  int _calculateAge(DateTime birthDate) {
    DateTime currentDate = DateTime.now();
    int age = currentDate.year - birthDate.year;
    int month1 = currentDate.month;
    int month2 = birthDate.month;
    if (month2 > month1) {
      age--;
    } else if (month1 == month2) {
      int day1 = currentDate.day;
      int day2 = birthDate.day;
      if (day2 > day1) {
        age--;
      }
    }
    return age;
  }
}

class MedicalInfoTab extends StatelessWidget {
  final Map<String, dynamic> patientData;
  const MedicalInfoTab({super.key, required this.patientData});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final patientDetailsList = patientData['patientDetails'] as List?;
    final patientDetails =
        patientDetailsList != null && patientDetailsList.isNotEmpty
            ? patientDetailsList.last
            : {};
    final medicalInfo = patientDetails['medicalInfo'] ?? {};
    final currentHealthStatus = medicalInfo['currentHealthStatus'] ?? {};
    final medicalHistory = medicalInfo['medicalHistory'] ?? {};
    final medicationsAndAllergies =
        medicalInfo['medicationsAndAllergies'] ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(theme, 'Current Orthodontic Status'),
        _buildInfoSection(
          theme,
          'Symptoms',
          (currentHealthStatus['symptoms'] ?? '').toString(),
          Icons.sick,
        ),
        _buildInfoSection(
          theme,
          'Orthodontic Condition',
          (currentHealthStatus['medicalCondition'] ?? '').toString(),
          Icons.medical_information,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(theme, 'Orthodontic History'),
        _buildInfoSection(
          theme,
          'Past Diseases',
          (medicalHistory['pastDiseases'] ?? '').toString(),
          Icons.history,
        ),
        _buildInfoSection(
          theme,
          'Orthodontic Surgical History',
          (medicalHistory['surgicalHistory'] ?? '').toString(),
          Icons.medical_services,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(theme, 'Medications & Allergies'),
        _buildInfoSection(
          theme,
          'Current Medications',
          (medicationsAndAllergies['currentMedications'] ?? '').toString(),
          Icons.medication,
        ),
        _buildInfoSection(
          theme,
          'Allergies',
          (medicationsAndAllergies['allergies'] ?? '').toString(),
          Icons.warning,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.18),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.medical_information, color: AppColors.white, size: 20),
          const SizedBox(width: 12),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(
    ThemeData theme,
    String label,
    String value,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.13),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon,
                  size: 20, color: AppColors.white.withValues(alpha: 0.9)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.10),
              ),
            ),
            child: Text(
              value.isEmpty ? 'No information available' : value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.white
                    .withValues(alpha: value.isEmpty ? 0.5 : 0.95),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppointmentsTab extends StatelessWidget {
  final List<dynamic> appointments;
  final Map<String, dynamic>? patient;
  const AppointmentsTab({super.key, required this.appointments, this.patient});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(appointments.length, (i) {
        final appointment = appointments[i] ?? {};
        final date = appointment['date'] ?? '';
        final status = appointment['status'] ?? '';
        final tmo = appointment['tmo']?['name'] ?? '';
        final location = appointment['location'] ?? '';
        final reason = appointment['reason'] ?? '';
        final time = appointment['time'] ?? '';
        return Padding(
          padding:
              EdgeInsets.only(bottom: i == appointments.length - 1 ? 0 : 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AppointmentDetailsScreen(
                    appointment: appointment,
                    patient: patient,
                    createdBy: appointment['tmo'],
                  ),
                ),
              );
            },
            child: Material(
              elevation: 10,
              color: Colors.transparent,
              child: Padding(
                padding: EdgeInsets.only(left: 10, right: 10),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.13),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Date & Time Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.event, color: AppColors.white, size: 22),
                            const SizedBox(height: 4),
                            Text(
                              _formatDate(date),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            if (time.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                time,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Main Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _buildStatusChip(status),
                                const Spacer(),
                                if (tmo.isNotEmpty)
                                  Row(
                                    children: [
                                      Icon(Icons.medical_services,
                                          color: Colors.white, size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        tmo,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            if (location.isNotEmpty && location != 'N/A') ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Icon(Icons.location_on,
                                      color: Colors.white, size: 16),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      location,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (reason.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.info_outline,
                                      color: Colors.white, size: 16),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      reason,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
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
    if (parsed.hour == 0 && parsed.minute == 0 && parsed.second == 0) {
      return '${parsed.day.toString().padLeft(2, '0')} ${_monthName(parsed.month)} ${parsed.year}';
    } else {
      return '${parsed.day.toString().padLeft(2, '0')} ${_monthName(parsed.month)} ${parsed.year}, '
          '${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
    }
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return (month >= 1 && month <= 12) ? months[month - 1] : '';
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'scheduled':
        color = Colors.blueAccent;
        break;
      case 'completed':
        color = Colors.greenAccent;
        break;
      case 'cancelled':
        color = Colors.redAccent;
        break;
      case 'pending':
        color = Colors.orangeAccent;
        break;
      case 'missed':
        color = Colors.redAccent.withValues(alpha: 0.7);
        break;
      case 'rescheduled':
        color = Colors.cyanAccent;
        break;
      default:
        color = Colors.white70;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
