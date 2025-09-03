// ignore_for_file: unused_field, unnecessary_null_comparison

import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/apis/supervisor_api_service.dart';
import 'package:orthorec/core/config/app_config.dart';

class SupervisorProfileScreen extends StatefulWidget {
  final String supervisorId;
  final String? supervisorNameFromLogin;

  const SupervisorProfileScreen({
    super.key,
    required this.supervisorId,
    this.supervisorNameFromLogin,
  });

  @override
  State<SupervisorProfileScreen> createState() =>
      _SupervisorProfileScreenState();
}

class _SupervisorProfileScreenState extends State<SupervisorProfileScreen> {
  Map<String, dynamic>? _supervisorData;
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _isEditMode = false;
  final SupervisorApiService _supervisorApiService = SupervisorApiService();

  // Data for statistics
  List<Map<String, dynamic>> _staff = [];
  List<Map<String, dynamic>> _patients = [];
  List<Map<String, dynamic>> _assignments = [];

  // Form controllers for edit mode
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneNumberController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _loadSupervisorData();
      _isInitialized = true;
    }
  }

  Future<void> _loadSupervisorData() async {
    if (!mounted) return;

    setState(() => _isLoading = true);
    try {
      // Get supervisor profile data from API
      final supervisorProfileData =
          await _supervisorApiService.getSupervisorProfile();

      // Fetch additional data for statistics
      final staff = await _supervisorApiService.getAllStaff();
      final patients = await _supervisorApiService.getPatients();
      final assignments = await _supervisorApiService.getPatientAssignments();

      // Calculate statistics
      final totalStaff = staff.length;
      final totalPatients = patients.length;
      final totalAssignments = assignments.length;

      // Calculate TMOs and Assistants from staff data
      final totalTMOs = staff
          .where((member) => member['role']?.toString().toLowerCase() == 'tmo')
          .length;
      final totalAssistants = staff
          .where((member) =>
              member['role']?.toString().toLowerCase() == 'receptionist')
          .length;

      // Calculate active patients
      final activePatients = patients
          .where((p) =>
              _getPatientStatus(p) == 'Active' ||
              _getPatientStatus(p) == 'Pending')
          .length;

      // Structure the data to match our UI expectations
      final structuredData = {
        'user': {
          'fullName': supervisorProfileData['fullName'] ??
              widget.supervisorNameFromLogin ??
              AppConfig.userName ??
              'Unknown Supervisor',
          'email': supervisorProfileData['email'] ?? 'N/A',
          'phoneNumber': supervisorProfileData['phoneNumber'] ?? 'N/A',
          'role': supervisorProfileData['role'] ?? 'Supervisor',
          'isActive': true,
          'createdAt': DateTime.now()
              .subtract(const Duration(days: 365))
              .toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
        'supervisorDetails': {
          'department': 'Orthodontic Department',
          'status': 'Active',
          'managedStaff': totalStaff,
          'managedTMOs': totalTMOs,
          'managedAssistants': totalAssistants,
          'managedPatients': totalPatients,
          'activePatients': activePatients,
          'totalAssignments': totalAssignments,
        }
      };

      setState(() {
        _supervisorData = structuredData;
        _staff = staff;
        _patients = patients;
        _assignments = assignments;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading supervisor data: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getPatientStatus(Map<String, dynamic> patient) {
    return (patient['status'] ?? 'Active').toString();
  }

  Future<void> _updateProfile() async {
    if (!mounted) return;

    setState(() => _isLoading = true);
    try {
      final updateData = <String, dynamic>{};

      if (_fullNameController.text.isNotEmpty) {
        updateData['fullName'] = _fullNameController.text;
      }
      if (_emailController.text.isNotEmpty) {
        updateData['email'] = _emailController.text;
      }
      if (_phoneNumberController.text.isNotEmpty) {
        updateData['phoneNumber'] = _phoneNumberController.text;
      }
      if (_currentPasswordController.text.isNotEmpty &&
          _newPasswordController.text.isNotEmpty) {
        updateData['currentPassword'] = _currentPasswordController.text;
        updateData['newPassword'] = _newPasswordController.text;
      }

      final updatedProfileData =
          await _supervisorApiService.updateSupervisorProfile(
        fullName: updateData['fullName'],
        email: updateData['email'],
        phoneNumber: updateData['phoneNumber'],
        currentPassword: updateData['currentPassword'],
        newPassword: updateData['newPassword'],
      );

      // Update local state immediately with the updated data
      if (_supervisorData != null && updatedProfileData != null) {
        final updatedUserData =
            Map<String, dynamic>.from(_supervisorData!['user'] ?? {});

        // Update the user data with the new values
        if (updateData['fullName'] != null) {
          updatedUserData['fullName'] = updateData['fullName'];
        }
        if (updateData['email'] != null) {
          updatedUserData['email'] = updateData['email'];
        }
        if (updateData['phoneNumber'] != null) {
          updatedUserData['phoneNumber'] = updateData['phoneNumber'];
        }

        // Update the updatedAt timestamp
        updatedUserData['updatedAt'] = DateTime.now().toIso8601String();

        setState(() {
          _supervisorData = {
            ..._supervisorData!,
            'user': updatedUserData,
          };
          _isEditMode = false;
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        print('Error updating supervisor profile: ${e.toString()}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating profile: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _enterEditMode() {
    if (_supervisorData != null) {
      final userData = _supervisorData!['user'] ?? {};

      _fullNameController.text = userData['fullName'] ?? '';
      _emailController.text = userData['email'] ?? '';
      _phoneNumberController.text = userData['phoneNumber'] ?? '';
      _currentPasswordController.clear();
      _newPasswordController.clear();

      setState(() {
        _isEditMode = true;
      });
    }
  }

  void _cancelEdit() {
    setState(() {
      _isEditMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: _isLoading || _supervisorData == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadSupervisorData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildContent(theme),
                  ],
                ),
              ),
            ),
      floatingActionButton: _isEditMode
          ? FloatingActionButton(
              onPressed: _isLoading ? null : _updateProfile,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.white),
                      ),
                    )
                  : const Icon(Icons.save),
            )
          : null,
    );
  }

  Widget _buildContent(ThemeData theme) {
    if (_supervisorData == null) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColors.gradientPrimary,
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
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: IconButton(
                      icon:
                          const Icon(Icons.arrow_back, color: AppColors.white),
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
                          'Faculty Profile',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.white.withValues(alpha: 0.8),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Profile Not Found',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final userData = _supervisorData!['user'] ?? {};
    final supervisorDetails = _supervisorData!['supervisorDetails'] ?? {};

    // Check if we have basic user data
    if (userData.isEmpty) {
      return _buildErrorState(theme, 'No supervisor information available');
    }

    final personalInfo = {
      'name': userData['fullName'] ?? userData['name'] ?? 'Unknown Supervisor',
      'email': userData['email'] ?? 'N/A',
      'phoneNumber': userData['phoneNumber'] ?? 'N/A',
      'role': userData['role'] ?? 'Supervisor',
      'isActive': userData['isActive'] ?? true,
      'createdAt': userData['createdAt'] ?? DateTime.now().toIso8601String(),
      'updatedAt': userData['updatedAt'] ?? DateTime.now().toIso8601String(),
    };

    final professionalInfo = {
      'department': supervisorDetails['department'] ?? 'N/A',
      'status': supervisorDetails['status'] ?? 'N/A',
      'managedStaff': supervisorDetails['managedStaff'] ?? 0,
      'managedTMOs': supervisorDetails['managedTMOs'] ?? 0,
      'managedAssistants': supervisorDetails['managedAssistants'] ?? 0,
      'managedPatients': supervisorDetails['managedPatients'] ?? 0,
      'activePatients': supervisorDetails['activePatients'] ?? 0,
      'totalAssignments': supervisorDetails['totalAssignments'] ?? 0,
    };

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.gradientPrimary,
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
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(15),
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
                        'Faculty Profile',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.8),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        personalInfo['name'],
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
                    'Faculty',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                if (!_isEditMode)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.white),
                      onPressed: _enterEditMode,
                      tooltip: 'Edit Profile',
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
                    Icons.email,
                    'Email: \n${personalInfo['email']}',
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
                  Row(
                    children: [
                      Text(
                        'Personal Information',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const Spacer(),
                      if (_isEditMode) ...[
                        ElevatedButton(
                          onPressed: _isLoading ? null : _cancelEdit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                AppColors.white.withValues(alpha: 0.2),
                            foregroundColor: AppColors.white,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.white),
                                  ),
                                )
                              : const Text('Cancel'),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_isEditMode) ...[
                    _buildEditField(
                        'Full Name', _fullNameController, Icons.person),
                    const SizedBox(height: 12),
                    _buildEditField('Email', _emailController, Icons.email),
                    const SizedBox(height: 12),
                    _buildEditField(
                        'Phone Number', _phoneNumberController, Icons.phone),
                    const SizedBox(height: 16),
                    Text(
                      'Change Password (Optional)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildEditField('Current Password',
                        _currentPasswordController, Icons.lock,
                        isPassword: true),
                    const SizedBox(height: 12),
                    _buildEditField('New Password', _newPasswordController,
                        Icons.lock_outline,
                        isPassword: true),
                  ] else ...[
                    _buildHeroInfoRow(
                        'Full Name', personalInfo['name'] ?? 'N/A'),
                    _buildHeroInfoRow('Email', personalInfo['email'] ?? 'N/A'),
                    _buildHeroInfoRow(
                        'Phone Number', personalInfo['phoneNumber'] ?? 'N/A'),
                    _buildHeroInfoRow('Role', 'Faculty'),
                    _buildHeroInfoRow('Status',
                        personalInfo['isActive'] ? 'Active' : 'Inactive'),
                    _buildHeroInfoRow(
                        'Created At', _formatDate(personalInfo['createdAt'])),
                    _buildHeroInfoRow(
                        'Updated At', _formatDate(personalInfo['updatedAt'])),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildProfessionalInfoSection(theme, professionalInfo),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time,
                    color: AppColors.white.withValues(alpha: 0.8),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Last updated: ${DateTime.now().toString().substring(11, 16)}',
                    style: theme.textTheme.bodySmall?.copyWith(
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

  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return 'N/A';
    try {
      final date = DateTime.parse(dateValue.toString());
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'N/A';
    }
  }

  Widget _buildProfessionalInfoSection(
      ThemeData theme, Map<String, dynamic> professionalInfo) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.admin_panel_settings,
                color: AppColors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Professional Information',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildProfessionalSubsection(
            theme,
            'Management Overview',
            Icons.people,
            <Widget>[
              _buildProfessionalInfoRow(
                  'Department', professionalInfo['department']),
              _buildProfessionalInfoRow('Status', professionalInfo['status']),
              _buildProfessionalInfoRow(
                  'Total Staff', professionalInfo['managedStaff'].toString()),
            ],
          ),
          const SizedBox(height: 8),
          _buildProfessionalSubsection(
            theme,
            'Staff Breakdown',
            Icons.medical_services,
            <Widget>[
              _buildProfessionalInfoRow(
                  'TMOs', professionalInfo['managedTMOs'].toString()),
              _buildProfessionalInfoRow('Assistants',
                  professionalInfo['managedAssistants'].toString()),
            ],
          ),
          const SizedBox(height: 8),
          _buildProfessionalSubsection(
            theme,
            'Patient Management',
            Icons.medical_services,
            <Widget>[
              _buildProfessionalInfoRow('Total Patients',
                  professionalInfo['managedPatients'].toString()),
              _buildProfessionalInfoRow('Active Patients',
                  professionalInfo['activePatients'].toString()),
              _buildProfessionalInfoRow('Total Assignments',
                  professionalInfo['totalAssignments'].toString()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalSubsection(
      ThemeData theme, String title, IconData icon, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon,
                  color: AppColors.white.withValues(alpha: 0.8), size: 16),
              const SizedBox(width: 6),
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _buildProfessionalInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w500,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.8),
                fontWeight: FontWeight.normal,
                fontSize: 11,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditField(
      String label, TextEditingController controller, IconData icon,
      {bool isPassword = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.white.withValues(alpha: 0.8), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: isPassword,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Enter $label',
                hintStyle: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, String message) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.gradientPrimary,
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
                        'Supervisor Profile',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.8),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        message,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
