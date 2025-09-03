import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:orthorec/core/constants/app_constants.dart';
import 'package:orthorec/features/patient/screens/patient_specific_records_screen.dart';
import 'package:orthorec/features/patient/domain/entities/patient.dart';
import 'package:orthorec/ui/colors/colors.dart';

class PatientDashBoardScreen extends StatefulWidget {
  final String patientId;

  const PatientDashBoardScreen({super.key, required this.patientId});

  @override
  State<PatientDashBoardScreen> createState() => _PatientDashBoardScreenState();
}

class _PatientDashBoardScreenState extends State<PatientDashBoardScreen> {
  Patient? _patient;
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
    try {} catch (e) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(_patient!.name),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textLight,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AppConstants.handleLogout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading || _patient == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadPatientData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeHeader(),
                    const SizedBox(height: 24),
                    _buildPatientOverview(),
                    const SizedBox(height: 24),
                    // _buildAssignedDoctorCard(theme),
                    const SizedBox(height: 24),
                    _buildNavigationCards(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildWelcomeHeader() {
    if (_patient == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back,',
            style: TextStyle(
              color: AppColors.textLight.withValues(alpha: 0.8),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _patient!.name,
            style: TextStyle(
              color: AppColors.textLight,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 16),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoChip(
                Icons.calendar_today,
                'Next Visit: No upcoming appointments',
              ),
              const SizedBox(height: 5),
              _buildInfoChip(
                Icons.medical_services,
                'Contact: ${_patient!.patientInfo.phoneNumber}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.textLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textLight),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(color: AppColors.textLight, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Patient Overview',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                  'Age',
                  _patient?.patientInfo.dateOfBirth != null
                      ? _calculateAge(
                          _patient!.patientInfo.dateOfBirth,
                        ).toString()
                      : 'N/A',
                ),
                _buildInfoRow('Gender', _patient?.patientInfo.gender ?? 'N/A'),
                _buildInfoRow(
                  'Contact',
                  _patient?.patientInfo.phoneNumber ?? 'N/A',
                ),
              ],
            ),
          ),
        ),
      ],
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildAssignedDoctorCard(ThemeData theme) {
  //   // Get TMO information if assigned
  //   final tmoId = _patient?.patientInfo.assignedTMOId;
  //   final tmoInfo = tmoId != null ? UserData.getTMOById(tmoId) : null;
  //   final tmoName = tmoInfo?['user'].name ?? 'Not Assigned';
  //   final tmoInitials = tmoName != 'Not Assigned'
  //       ? tmoName.split(' ').map((e) => e[0]).join('')
  //       : 'N/A';

  //   return Card(
  //     elevation: 2,
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.circular(16),
  //     ),
  //     child: Padding(
  //       padding: const EdgeInsets.all(16),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text(
  //             'Assigned Doctor',
  //             style: theme.textTheme.titleMedium?.copyWith(
  //               fontWeight: FontWeight.bold,
  //             ),
  //           ),
  //           const SizedBox(height: 16),
  //           Row(
  //             children: [
  //               CircleAvatar(
  //                 radius: 24,
  //                 backgroundColor:
  //                     theme.colorScheme.primary.withValues(alpha: 0.1),
  //                 child: Text(
  //                   tmoInitials,
  //                   style: TextStyle(
  //                     color: theme.colorScheme.primary,
  //                     fontWeight: FontWeight.bold,
  //                   ),
  //                 ),
  //               ),
  //               const SizedBox(width: 16),
  //               Expanded(
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     Text(
  //                       tmoName,
  //                       style: theme.textTheme.titleMedium?.copyWith(
  //                         fontWeight: FontWeight.bold,
  //                       ),
  //                     ),
  //                     if (tmoInfo != null) ...[
  //                       const SizedBox(height: 4),
  //                       Text(
  //                         tmoInfo['user'].phoneNumber ?? 'No contact info',
  //                         style: theme.textTheme.bodyMedium?.copyWith(
  //                           color: theme.colorScheme.onSurface
  //                               .withValues(alpha: 0.6),
  //                         ),
  //                       ),
  //                     ],
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildNavigationCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _buildNavigationCard(
              'Medical Info',
              Icons.medical_information,
              AppColors.primary,
              () {},
            ),
            _buildNavigationCard(
              'Treatment Progress',
              Icons.healing,
              AppColors.success,
              () {},
            ),
            _buildNavigationCard(
              'Orthodontic Records',
              Icons.folder,
              AppColors.error,
              _navigateToMedicalRecords,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNavigationCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToMedicalRecords() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatientSpecificRecordsScreen(
          patientId: widget.patientId,
          userRole: 'patient',
        ),
      ),
    );
  }
}
