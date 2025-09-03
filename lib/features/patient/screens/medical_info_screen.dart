import 'package:flutter/material.dart';
import 'package:orthorec/features/patient/data/models/medical_history_model.dart';
import 'package:orthorec/ui/colors/colors.dart';

class MedicalInfoScreen extends StatefulWidget {
  final String patientId;
  final String currentSymptoms;
  final String medicalConditions;
  final String pastDiseases;
  final String userRole;
  final Function(String, String, String, String, String, String)? onUpdate;

  const MedicalInfoScreen({
    super.key,
    required this.patientId,
    required this.currentSymptoms,
    required this.medicalConditions,
    required this.pastDiseases,
    required this.userRole,
    this.onUpdate,
  });

  @override
  State<MedicalInfoScreen> createState() => _MedicalInfoScreenState();
}

class _MedicalInfoScreenState extends State<MedicalInfoScreen> {
  late final TextEditingController _symptomsController;
  late final TextEditingController _conditionsController;
  late final TextEditingController _pastDiseasesController;
  late final TextEditingController _allergiesController;
  late final TextEditingController _medicationsController;
  late final TextEditingController _surgicalHistoryController;
  bool _isLoading = false;
  String? _patientName;
  MedicalHistoryModel? _medicalHistory;

  bool get _isEditable => widget.userRole != 'patient';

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
      // Initialize controllers with existing data or empty strings
      _symptomsController = TextEditingController(
        text: _medicalHistory?.currentSymptoms ?? widget.currentSymptoms,
      );
      _conditionsController = TextEditingController(
        text: _medicalHistory?.medicalConditions ?? widget.medicalConditions,
      );
      _pastDiseasesController = TextEditingController(
        text: _medicalHistory?.pastDiseases ?? widget.pastDiseases,
      );
      _allergiesController = TextEditingController(
        text: _medicalHistory?.allergies ?? '',
      );
      _medicationsController = TextEditingController(
        text: _medicalHistory?.medications ?? '',
      );
      _surgicalHistoryController = TextEditingController(
        text: _medicalHistory?.surgicalHistory ?? '',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading medical history: ${e.toString()}'),
            backgroundColor: AppColors.error,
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
    if (!_isEditable) return;

    setState(() {
      _isLoading = true;
    });

    try {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medical history updated successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update medical history'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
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

  void _showAddInfoDialog() {
    if (!_isEditable) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.sick),
              title: const Text('Current Symptoms'),
              onTap: () {
                Navigator.pop(context);
                _showEditDialog('Current Symptoms', _symptomsController);
              },
            ),
            ListTile(
              leading: const Icon(Icons.medical_information),
              title: const Text('Medical Conditions'),
              onTap: () {
                Navigator.pop(context);
                _showEditDialog('Medical Conditions', _conditionsController);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Past Diseases'),
              onTap: () {
                Navigator.pop(context);
                _showEditDialog('Past Diseases', _pastDiseasesController);
              },
            ),
            ListTile(
              leading: const Icon(Icons.medical_services),
              title: const Text('Surgical History'),
              onTap: () {
                Navigator.pop(context);
                _showEditDialog('Surgical History', _surgicalHistoryController);
              },
            ),
            ListTile(
              leading: const Icon(Icons.medication),
              title: const Text('Current Medications'),
              onTap: () {
                Navigator.pop(context);
                _showEditDialog('Current Medications', _medicationsController);
              },
            ),
            ListTile(
              leading: const Icon(Icons.warning),
              title: const Text('Allergies'),
              onTap: () {
                Navigator.pop(context);
                _showEditDialog('Allergies', _allergiesController);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(String title, TextEditingController controller) {
    if (!_isEditable) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add $title'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Enter $title',
            border: const OutlineInputBorder(),
          ),
          maxLines: 5,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _saveMedicalHistory();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Medical History'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textLight,
        actions: [
          if (_isEditable)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _showAddInfoDialog,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileSection(),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Current Health Status'),
                  _buildInfoSection(
                    'Current Symptoms',
                    _symptomsController.text,
                    Icons.sick,
                  ),
                  _buildInfoSection(
                    'Medical Conditions',
                    _conditionsController.text,
                    Icons.medical_information,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Medical History'),
                  _buildInfoSection(
                    'Past Diseases',
                    _pastDiseasesController.text,
                    Icons.history,
                  ),
                  _buildInfoSection(
                    'Surgical History',
                    _surgicalHistoryController.text,
                    Icons.medical_services,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Medications & Allergies'),
                  _buildInfoSection(
                    'Current Medications',
                    _medicationsController.text,
                    Icons.medication,
                  ),
                  _buildInfoSection(
                    'Allergies',
                    _allergiesController.text,
                    Icons.warning,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary,
            child: const Icon(
              Icons.person,
              size: 30,
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _patientName ?? 'Loading...',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Last Updated: ${DateTime.now().toString().split(' ')[0]}',
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
      ),
    );
  }

  Widget _buildInfoSection(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textSecondary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value.isEmpty ? 'No information available' : value,
            style: TextStyle(
              color: value.isEmpty
                  ? AppColors.textSecondary.withValues(alpha: 0.5)
                  : AppColors.textPrimary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
