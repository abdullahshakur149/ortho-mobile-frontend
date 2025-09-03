import 'package:flutter/material.dart';
import 'package:orthorec/features/supervisor/screens/treatment_status_details.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/apis/supervisor_api_service.dart';

class TMOAssignedPatientsScreen extends StatefulWidget {
  final String tmoId;
  final bool isViewOnly;
  final Map<String, dynamic>? staffDetails;

  const TMOAssignedPatientsScreen({
    super.key,
    required this.tmoId,
    this.isViewOnly = false,
    this.staffDetails,
  });

  @override
  State<TMOAssignedPatientsScreen> createState() =>
      _TMOAssignedPatientsScreenState();
}

class _TMOAssignedPatientsScreenState extends State<TMOAssignedPatientsScreen> {
  final SupervisorApiService _supervisorApiService = SupervisorApiService();
  bool _isLoading = false;
  List<Map<String, dynamic>> _patients = [];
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
      // Assigned patients: map assignedPatientIds to patient maps and fetch names
      final assignedPatientIds =
          (statistics['assignedPatientIds'] as List?) ?? [];
      final List<Map<String, dynamic>> fetchedPatients = [];
      await Future.wait(assignedPatientIds.map((id) async {
        try {
          final patientInfo =
              await _supervisorApiService.getPatientFullInfo(id.toString());
          // Extract info from 'user' if present, else from top level
          final user = patientInfo['user'] ?? patientInfo;
          String name = user['fullName'] ?? user['name'] ?? 'Unknown';
          String? gender = user['gender'] ?? patientInfo['gender'];
          String? email = user['email'] ?? patientInfo['email'];
          String? phone = user['phoneNumber'] ??
              patientInfo['phoneNumber'] ??
              user['phone'] ??
              patientInfo['phone'];
          String? dob = user['dob'] ??
              user['dateOfBirth'] ??
              patientInfo['dob'] ??
              patientInfo['dateOfBirth'];
          int? age;
          if (dob != null && dob.toString().isNotEmpty) {
            try {
              final dt = DateTime.tryParse(dob.toString());
              if (dt != null) {
                final now = DateTime.now();
                age = now.year - dt.year;
                if (now.month < dt.month ||
                    (now.month == dt.month && now.day < dt.day)) {
                  age--;
                }
              }
            } catch (_) {}
          }
          fetchedPatients.add({
            'id': id.toString(),
            'fullName': name,
            'gender': gender,
            'email': email,
            'phoneNumber': phone,
            'age': age,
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
                    _buildMainContent(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeroSection() {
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
                          'Assigned Patients',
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
              const SizedBox(height: 20),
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

  Widget _buildMainContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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

  Widget _buildPatientsList() {
    if (_patients.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 54,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 18),
            Text(
              'No patients assigned',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'This TMO currently has no patients assigned',
              style: TextStyle(
                color: AppColors.textSecondary.withValues(alpha: 0.7),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    return Column(
      children: _patients.map((patient) {
        final name = patient['fullName'] ?? 'Unknown';
        final age = patient['age'];
        final gender = patient['gender'];
        final email = patient['email'];
        final phone = patient['phoneNumber'];
        // Build up to 2 subtitles, prioritizing age, gender, then email, then phone
        List<String> subtitles = [];
        if (age != null && age.toString().isNotEmpty) {
          subtitles.add('Age: $age');
        }
        if (gender != null && gender.toString().isNotEmpty) {
          subtitles.add('Gender: $gender');
        }
        if (subtitles.length < 2 &&
            email != null &&
            email.toString().isNotEmpty) {
          subtitles.add(email);
        }
        if (subtitles.length < 2 &&
            phone != null &&
            phone.toString().isNotEmpty) {
          subtitles.add(phone);
        }
        return GestureDetector(
          onTap: () async {
            final patientId = patient['id'];
            if (patientId != null) {
              try {
                if (!mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TreatmentStatusDetailsScreen(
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
          child: Card(
            elevation: 1.5,
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            color: AppColors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child:
                        Icon(Icons.person, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitles.isNotEmpty)
                          ...subtitles.take(2).map((s) => Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  s,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.arrow_forward_ios,
                      color: AppColors.textSecondary.withValues(alpha: 0.5),
                      size: 16),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
