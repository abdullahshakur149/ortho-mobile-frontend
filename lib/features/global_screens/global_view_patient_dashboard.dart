import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/features/global_screens/global_view_medical_info_screen.dart';
import 'package:orthorec/features/global_screens/global_view_treatment_status_screen.dart';
import 'package:orthorec/features/tmo/screens/schedule_appointment_screen.dart';
import 'package:orthorec/apis/tmo_api_service.dart';

class GlobalViewPatientDashBoardScreen extends StatefulWidget {
  final String patientId;

  const GlobalViewPatientDashBoardScreen({super.key, required this.patientId});

  @override
  State<GlobalViewPatientDashBoardScreen> createState() =>
      _GlobalViewPatientDashBoardScreenScreenState();
}

class _GlobalViewPatientDashBoardScreenScreenState
    extends State<GlobalViewPatientDashBoardScreen> {
  Map<String, dynamic>? _patientApiData;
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
      final tmoApi = TmoApiService();
      final data = await tmoApi.getPatientDetailsDetailed(widget.patientId);
      setState(() {
        _patientApiData = data;
        print(_patientApiData);
      });
    } catch (e) {
      if (mounted) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error loading patient data: ${e.toString()}'),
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

  Future<void> _updateMedicalInfo() async {
    setState(() => _isLoading = true);
    try {
      if (_patientApiData != null) {
        final tmoApi = TmoApiService();
        // You may want to collect actual values from controllers if needed
        final response = await tmoApi.updatePatientMedicalInfo(
          patientId: widget.patientId,
          currentHealthStatus: {
            'symptoms': _symptomsController.text,
            'medicalCondition': _conditionsController.text,
          },
          medicalHistory: {
            'pastDiseases': _pastDiseasesController.text,
            'surgicalHistory': _surgicalHistoryController.text,
          },
          medicationsAndAllergies: {
            'currentMedications': _medicationsController.text,
            'allergies': _allergiesController.text,
          },
        );
        if (mounted) {
          SchedulerBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  response['success'] == true
                      ? 'Medical information updated successfully'
                      : 'Failed to update medical information',
                ),
              ),
            );
          });
        }
      }
    } catch (e) {
      if (mounted) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
        });
      }
    } finally {
      setState(() => _isLoading = false);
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
        body: _isLoading || _patientApiData == null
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
    if (_patientApiData == null) return const SizedBox.shrink();
    final personalInfo = _patientApiData!['personalInfo'] ?? {};
    final assignmentInfo = _patientApiData?['assignmentInfo'] ?? {};

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.zero,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            20, MediaQuery.of(context).padding.top + 20, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildInfoChip(
                    theme,
                    Icons.person,
                    'Gender: \n${personalInfo['gender'].toUpperCase() ?? 'N/A'}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoChip(
                    theme,
                    Icons.phone,
                    'Contact: \n${personalInfo['phoneNumber'] ?? 'N/A'}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Patient Details',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildHeroInfoRow(
                      'Age',
                      personalInfo['dob'] != null
                          ? _calculateAge(DateTime.parse(personalInfo['dob']))
                              .toString()
                          : 'N/A'),
                  _buildHeroInfoRow(
                      'Address', personalInfo['address'] ?? 'N/A'),
                  _buildHeroInfoRow('Email', personalInfo['email'] ?? 'N/A'),
                  _buildHeroInfoRow(
                      'Father Name',
                      personalInfo['fatherName'] != null &&
                              personalInfo['fatherName']
                                  .toString()
                                  .trim()
                                  .isNotEmpty
                          ? personalInfo['fatherName']
                          : 'N/A'),
                  _buildHeroInfoRow(
                      'Assignment Status', assignmentInfo['status'] ?? 'N/A'),
                  _buildHeroInfoRow('Assigned At',
                      assignmentInfo['assignedAt']?.toString() ?? 'N/A'),
                  _buildHeroInfoRow(
                      'Assigned By', assignmentInfo['assignedBy'] ?? 'N/A'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Current Health Status Section
            _buildCurrentHealthStatusSection(theme),
            const SizedBox(height: 16),
            _buildNavigationCards(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(ThemeData theme, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.1),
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

  Widget _buildNavigationCards(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildNavigationCard(
          theme,
          'Orthodontic Info',
          Icons.medical_information,
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GlobalViewMedicalInfoScreen(
                  patientId: widget.patientId,
                  editorName: _patientApiData?['assignmentInfo']?['assignedTMO']
                          ?['fullName'] ??
                      '',
                  editorRole: 'tmo',
                  userRole: _patientApiData?['user']?['role'] ?? '',
                  onUpdate: (
                    symptoms,
                    conditions,
                    diseases,
                    allergies,
                    medications,
                    surgicalHistory,
                  ) async {
                    await _updateMedicalInfo();
                    await _loadPatientData();
                  },
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        _buildNavigationCard(
          theme,
          'Schedule Appointment',
          Icons.calendar_today,
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ScheduleAppointmentScreen(
                  patientId: widget.patientId,
                  patientName:
                      _patientApiData?['personalInfo']?['name'] ?? 'Patient',
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        _buildNavigationCard(
          theme,
          'Treatment Progress',
          Icons.healing,
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GlobalViewTreatmentStatusScreen(
                  patientId: widget.patientId,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildNavigationCard(
    ThemeData theme,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary,
              AppColors.primary,
              AppColors.secondary.withValues(alpha: 0.18)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.18), width: 1.2),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.13),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14),
          ],
        ),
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

  Widget _buildCurrentHealthStatusSection(ThemeData theme) {
    final currentHealth = _patientApiData?['currentHealthStatus'] ?? {};
    final symptoms = currentHealth['symptoms']?.toString().trim();
    final condition = currentHealth['medicalCondition']?.toString().trim();
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.10),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.medical_services, color: AppColors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Current Orthodontic Status',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                _buildHealthStatusCard(
                  theme,
                  icon: Icons.sick,
                  title: 'Symptoms',
                  value: (symptoms != null && symptoms.isNotEmpty)
                      ? symptoms
                      : 'No information available',
                ),
                const SizedBox(height: 12),
                _buildHealthStatusCard(
                  theme,
                  icon: Icons.local_hospital,
                  title: 'Orthodontic Condition',
                  value: (condition != null && condition.isNotEmpty)
                      ? condition
                      : 'No information available',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthStatusCard(ThemeData theme,
      {required IconData icon, required String title, required String value}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.13)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Row(
              children: [
                Icon(icon, color: AppColors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
