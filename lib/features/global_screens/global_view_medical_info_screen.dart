import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/features/patient/data/models/medical_history_model.dart';
import 'package:orthorec/apis/tmo_api_service.dart';
import 'package:orthorec/core/config/app_config.dart';

class GlobalViewMedicalInfoScreen extends StatefulWidget {
  final String patientId;
  final String editorName;
  final String editorRole;
  final String userRole;
  final Function(String, String, String, String, String, String)? onUpdate;

  const GlobalViewMedicalInfoScreen({
    super.key,
    required this.patientId,
    required this.editorName,
    required this.editorRole,
    required this.userRole,
    this.onUpdate,
  });

  @override
  State<GlobalViewMedicalInfoScreen> createState() =>
      _GlobalViewMedicalInfoScreenState();
}

class _GlobalViewMedicalInfoScreenState
    extends State<GlobalViewMedicalInfoScreen> {
  late final TextEditingController _symptomsController =
      TextEditingController();
  late final TextEditingController _conditionsController =
      TextEditingController();
  late final TextEditingController _pastDiseasesController =
      TextEditingController();
  late final TextEditingController _allergiesController =
      TextEditingController();
  late final TextEditingController _medicationsController =
      TextEditingController();
  late final TextEditingController _surgicalHistoryController =
      TextEditingController();
  bool _isLoading = false;
  bool _isEditMode = false;
  MedicalHistoryModel? _medicalHistory;
  String _tmoName = 'Loading...';
  bool _isLoadingTMO = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Use API for all accounts
      final tmoApi = TmoApiService();
      final response = await tmoApi.getPatientDetails(widget.patientId);

      // Defensive: ensure each section is a Map
      final medicalInfo =
          (response['medicalInfo'] != null && response['medicalInfo'] is Map)
              ? response['medicalInfo'] as Map
              : <String, dynamic>{};

      final currentHealthStatus = (medicalInfo['currentHealthStatus'] != null &&
              medicalInfo['currentHealthStatus'] is Map)
          ? medicalInfo['currentHealthStatus'] as Map
          : <String, dynamic>{};

      final medicalHistory = (medicalInfo['medicalHistory'] != null &&
              medicalInfo['medicalHistory'] is Map)
          ? medicalInfo['medicalHistory'] as Map
          : <String, dynamic>{};

      final medicationsAndAllergies =
          (medicalInfo['medicationsAndAllergies'] != null &&
                  medicalInfo['medicationsAndAllergies'] is Map)
              ? medicalInfo['medicationsAndAllergies'] as Map
              : <String, dynamic>{};

      // Update _medicalHistory if possible
      MedicalHistoryModel? newMedicalHistory;
      if (medicalInfo['lastUpdatedAt'] != null &&
          medicalInfo['lastUpdatedBy'] != null) {
        newMedicalHistory = MedicalHistoryModel(
          patientId: widget.patientId,
          currentSymptoms: (currentHealthStatus['symptoms'] ?? '').toString(),
          medicalConditions:
              (currentHealthStatus['medicalCondition'] ?? '').toString(),
          pastDiseases: (medicalHistory['pastDiseases'] ?? '').toString(),
          allergies: (medicationsAndAllergies['allergies'] ?? '').toString(),
          medications:
              (medicationsAndAllergies['currentMedications'] ?? '').toString(),
          surgicalHistory: (medicalHistory['surgicalHistory'] ?? '').toString(),
          lastUpdated:
              DateTime.tryParse(medicalInfo['lastUpdatedAt'].toString()) ??
                  DateTime.now(),
          updatedBy: medicalInfo['lastUpdatedBy'].toString(),
        );
      }

      setState(() {
        _symptomsController.text =
            (currentHealthStatus['symptoms'] ?? '').toString();
        _conditionsController.text =
            (currentHealthStatus['medicalCondition'] ?? '').toString();
        _pastDiseasesController.text =
            (medicalHistory['pastDiseases'] ?? '').toString();
        _allergiesController.text =
            (medicationsAndAllergies['allergies'] ?? '').toString();
        _medicationsController.text =
            (medicationsAndAllergies['currentMedications'] ?? '').toString();
        _surgicalHistoryController.text =
            (medicalHistory['surgicalHistory'] ?? '').toString();
        _medicalHistory = newMedicalHistory;
      });

      // Load TMO name after medical data is loaded
      await _loadTMOName();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error loading medical history: \u001b[38;5;9m\u001b[48;5;0m\u001b[1m"+e.toString()+"\u001b[0m',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveMedicalHistory() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Use API for all accounts
      final tmoApi = TmoApiService();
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

      if (response['success'] == true) {
        await _loadData();
        setState(() {
          _isEditMode = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response['message'] ?? 'Medical history updated successfully',
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception(
          response['message'] ?? 'Failed to update medical history',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to update medical history: \\${e.toString()}',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadTMOName() async {
    setState(() {
      _isLoadingTMO = true;
    });

    try {
      // Get the currently logged-in user's information
      final currentUserName = AppConfig.userName;
      final currentUserRole = AppConfig.userRole;

      // If we have a current user and they are a TMO, use their name
      if (currentUserName != null &&
          currentUserName.isNotEmpty &&
          currentUserRole?.toLowerCase() == 'tmo') {
        setState(() {
          _tmoName = currentUserName;
        });
        return;
      }

      // If we have editor name from widget, use it
      if (widget.editorName.isNotEmpty) {
        setState(() {
          _tmoName = widget.editorName;
        });
        return;
      }

      // Fallback - show current user name or "Unknown"
      final fallbackName = currentUserName ?? 'Unknown User';
      setState(() {
        _tmoName = fallbackName;
      });
    } catch (e) {
      setState(() {
        _tmoName = 'Error Loading';
      });
    } finally {
      setState(() {
        _isLoadingTMO = false;
      });
    }
  }

  @override
  void dispose() {
    _symptomsController.dispose();
    _conditionsController.dispose();
    _pastDiseasesController.dispose();
    _allergiesController.dispose();
    _medicationsController.dispose();
    _surgicalHistoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroSection(theme),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(
                              theme, 'Current Orthodontic Status'),
                          _buildEditableField(
                            theme,
                            label: 'Symptoms',
                            controller: _symptomsController,
                            icon: Icons.sick,
                          ),
                          _buildEditableField(
                            theme,
                            label: 'Orthodontic Condition',
                            controller: _conditionsController,
                            icon: Icons.medical_information,
                          ),
                          const SizedBox(height: 24),
                          _buildSectionHeader(theme, 'Orthodontic History'),
                          _buildEditableField(
                            theme,
                            label: 'Past Diseases',
                            controller: _pastDiseasesController,
                            icon: Icons.history,
                          ),
                          _buildEditableField(
                            theme,
                            label: 'Orthodontic Surgical History',
                            controller: _surgicalHistoryController,
                            icon: Icons.medical_services,
                          ),
                          const SizedBox(height: 24),
                          _buildSectionHeader(theme, 'Medications & Allergies'),
                          _buildEditableField(
                            theme,
                            label: 'Current Medications',
                            controller: _medicationsController,
                            icon: Icons.medication,
                          ),
                          _buildEditableField(
                            theme,
                            label: 'Allergies',
                            controller: _allergiesController,
                            icon: Icons.warning,
                          ),
                          const SizedBox(height: 16),
                          if (_medicalHistory != null) ...[
                            _buildLastUpdatedCard(theme),
                          ],
                          const SizedBox(height: 120),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      floatingActionButton: _isEditMode
          ? FloatingActionButton.extended(
              onPressed: _saveMedicalHistory,
              icon: const Icon(Icons.save, color: AppColors.textLight),
              backgroundColor: AppColors.success,
              label: const Text(
                'Save Changes',
                style: TextStyle(color: AppColors.textLight),
              ),
            )
          : FloatingActionButton.extended(
              onPressed: () {
                setState(() {
                  _isEditMode = true;
                });
              },
              icon: const Icon(Icons.edit, color: AppColors.textLight),
              backgroundColor: AppColors.primary,
              label: const Text(
                'Edit Information',
                style: TextStyle(color: AppColors.textLight),
              ),
            ),
    );
  }

  Widget _buildHeroSection(ThemeData theme) {
    return Container(
      width: double.infinity,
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
                        'Orthodontic Information',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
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
                    _isEditMode ? 'Editing' : 'View',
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
                  child: _buildHeroInfoChip(
                    theme,
                    Icons.person,
                    _isLoadingTMO
                        ? 'Editor: \nLoading...'
                        : 'Editor: \n$_tmoName',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildHeroInfoChip(
                    theme,
                    Icons.work,
                    'Role: \n${widget.editorRole}',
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
                    'This page displays the patient\'s orthodontic \nmedical information.',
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

  Widget _buildHeroInfoChip(ThemeData theme, IconData icon, String label) {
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

  Widget _buildLastUpdatedCard(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.update, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Last Updated',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow('By', '$_tmoName (${widget.editorRole})'),
          _buildInfoRow(
              'On', _medicalHistory!.lastUpdated.toString().split('.')[0]),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.normal,
                fontSize: 14,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.primary.withValues(alpha: 0.05)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.medical_information, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableField(
    ThemeData theme, {
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    if (_isEditMode) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: null,
              decoration: InputDecoration(
                hintText: 'Enter $label',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                      color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                filled: true,
                fillColor: AppColors.scaffoldBackground,
              ),
            ),
          ],
        ),
      );
    } else {
      return _buildInfoSection(
        theme,
        label,
        controller.text,
        icon,
        onTap: null,
      );
    }
  }

  Widget _buildInfoSection(
    ThemeData theme,
    String label,
    String value,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: onTap != null
                ? AppColors.primary.withValues(alpha: 0.3)
                : AppColors.textSecondary.withValues(alpha: 0.2),
            width: onTap != null ? 2 : 1,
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
                Icon(icon, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                if (onTap != null) ...[
                  Icon(Icons.edit, size: 20, color: AppColors.primary),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBackground,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.textSecondary.withValues(alpha: 0.1),
                ),
              ),
              child: Text(
                value.isEmpty ? 'No information available' : value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: value.isEmpty
                      ? AppColors.textPrimary.withValues(alpha: 0.5)
                      : AppColors.textPrimary,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
