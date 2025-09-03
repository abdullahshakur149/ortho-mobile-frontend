import 'package:flutter/material.dart';
import 'package:orthorec/features/reception/domain/models/patient.dart';
import 'package:orthorec/ui/widgets/form_fields.dart';
import 'package:intl/intl.dart';
import 'package:orthorec/apis/receptionist_api_service.dart';
import 'package:orthorec/ui/colors/colors.dart';

class EditPatientScreen extends StatefulWidget {
  final Patient patient;

  const EditPatientScreen({
    Key? key,
    required this.patient,
  }) : super(key: key);

  @override
  State<EditPatientScreen> createState() => _EditPatientScreenState();
}

class _EditPatientScreenState extends State<EditPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _dobController;
  late TextEditingController _fatherNameController;
  late TextEditingController _phoneNumberController;
  late TextEditingController _addressController;
  String _selectedGender = 'Male';
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.patient.name);
    _emailController = TextEditingController(text: widget.patient.email);
    _dobController =
        TextEditingController(text: widget.patient.dateOfBirth.toString());
    _fatherNameController =
        TextEditingController(text: widget.patient.fatherName);
    _phoneNumberController =
        TextEditingController(text: widget.patient.phoneNumber);
    _selectedGender = widget.patient.gender;
    _selectedDate = widget.patient.dateOfBirth;
    _addressController = TextEditingController(text: widget.patient.address);
    _fetchLatestPatientData();
  }

  Future<void> _fetchLatestPatientData() async {
    try {
      final api = ReceptionistApiService();
      final data = await api.getPatientDetails(widget.patient.id);
      if (!mounted) return;
      setState(() {
        _nameController.text = data['fullName'] ?? _nameController.text;
        _emailController.text = data['email'] ?? _emailController.text;
        _dobController.text =
            data['dateOfBirth']?.toString() ?? _dobController.text;
        _fatherNameController.text =
            data['fatherName'] ?? _fatherNameController.text;
        _phoneNumberController.text =
            data['phoneNumber'] ?? _phoneNumberController.text;
        _addressController.text = data['address'] ?? _addressController.text;
        _selectedGender = data['gender'] ?? _selectedGender;
        _selectedDate = data['dateOfBirth'] != null
            ? DateTime.tryParse(data['dateOfBirth'].toString()) ?? _selectedDate
            : _selectedDate;
      });
    } catch (e) {
      // Optionally show a snackbar or ignore
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _fatherNameController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    IconData? prefixIcon,
    int? maxLines,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines ?? 1,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.inputBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: AppColors.inputBorder.withValues(alpha: 0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.error, width: 2),
          ),
          prefixIcon: Icon(
            prefixIcon ?? Icons.edit,
            color: readOnly ? AppColors.grey : AppColors.primary,
          ),
          filled: true,
          fillColor: readOnly
              ? AppColors.surface.withValues(alpha: 0.5)
              : AppColors.surface,
          labelStyle: TextStyle(
            color: readOnly
                ? AppColors.grey
                : AppColors.onSurface.withValues(alpha: 0.7),
          ),
        ),
        validator: validator,
        style: TextStyle(
          color: readOnly ? AppColors.grey : AppColors.onSurface,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Column(
        children: [
          // Hero Section
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primary.withValues(alpha: 0.8),
                  AppColors.secondary,
                ],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withValues(alpha: 0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.onPrimary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: AppColors.onPrimary,
                              size: 20,
                            ),
                            onPressed: () => Navigator.pop(context),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Edit Patient',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.onPrimary,
                                  fontSize: 20,
                                ),
                              ),
                              Text(
                                widget.patient.name,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.onPrimary
                                      .withValues(alpha: 0.8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.onPrimary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.person,
                            color: AppColors.onPrimary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Patient Info Summary
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.onPrimary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.onPrimary.withValues(alpha: 0.15),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Edit Patient Information',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: AppColors.onPrimary,
                                    fontWeight: FontWeight.w300,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Content Section
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Form Card
                    Container(
                      width: double.infinity,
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
                                    color: AppColors.primary
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.edit_note,
                                    color: AppColors.primary,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Patient Information',
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Update Personal Details',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: AppColors.onSurface
                                              .withValues(alpha: 0.6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _buildTextField(
                              'Full Name',
                              _nameController,
                              prefixIcon: Icons.person,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter full name';
                                }
                                return null;
                              },
                            ),
                            _buildTextField(
                              'Email',
                              _emailController,
                              prefixIcon: Icons.email,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter email address';
                                }
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                    .hasMatch(value)) {
                                  return 'Please enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            _buildTextField(
                              'Date of Birth',
                              _dobController,
                              prefixIcon: Icons.calendar_today,
                              onTap: () => _selectDate(context),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select date of birth';
                                }
                                return null;
                              },
                            ),
                            _buildTextField(
                              'Father\'s Name',
                              _fatherNameController,
                              prefixIcon: Icons.person_outline,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter father\'s name';
                                }
                                return null;
                              },
                            ),
                            _buildTextField(
                              'Contact Number',
                              _phoneNumberController,
                              prefixIcon: Icons.phone,
                              keyboardType: TextInputType.phone,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter contact number';
                                }
                                return null;
                              },
                            ),
                            _buildTextField(
                              'Address',
                              _addressController,
                              prefixIcon: Icons.location_on,
                              maxLines: 3,
                            ),
                            CustomDropdownField(
                              label: 'Gender',
                              items: const ['Male', 'Female', 'Other'],
                              value: _selectedGender,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedGender = value;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Update Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            try {
                              // Show loading indicator
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Updating patient information...'),
                                  backgroundColor: AppColors.primary,
                                  duration: Duration(seconds: 1),
                                ),
                              );

                              // Debug logging
                              print(
                                  'Updating patient with ID: ${widget.patient.id}');
                              print(
                                  'Patient ID type: ${widget.patient.id.runtimeType}');
                              print('Full Name: ${_nameController.text}');
                              print('Email: ${_emailController.text}');
                              print('Phone: ${_phoneNumberController.text}');
                              print('Gender: $_selectedGender');
                              print('DOB: $_selectedDate');
                              print(
                                  'DOB Controller Text: ${_dobController.text}');
                              print(
                                  'Father Name: ${_fatherNameController.text}');
                              print('Address: ${_addressController.text}');

                              // Ensure patient ID is in correct format
                              String patientId = widget.patient.id.toString();
                              if (patientId.contains('.')) {
                                patientId = patientId.split(
                                    '.')[0]; // Remove decimal if it's a double
                              }

                              // Format date of birth properly for API (ISO8601 string)
                              DateTime? dateOfBirthForApi;
                              if (_selectedDate != null) {
                                dateOfBirthForApi = _selectedDate;
                              } else if (_dobController.text.isNotEmpty) {
                                // Try to parse the text from controller
                                try {
                                  dateOfBirthForApi = DateFormat('yyyy-MM-dd')
                                      .parse(_dobController.text);
                                } catch (e) {
                                  print(
                                      'Error parsing DOB from controller: $e');
                                  dateOfBirthForApi = null;
                                }
                              }

                              print(
                                  'Date of Birth for API: $dateOfBirthForApi');
                              if (dateOfBirthForApi != null) {
                                print(
                                    'Date of Birth ISO8601: ${dateOfBirthForApi.toIso8601String()}');
                              }

                              // Update patient via API
                              final api = ReceptionistApiService();
                              final result = await api.updatePatientProfile(
                                patientId: patientId,
                                fullName: _nameController.text.trim(),
                                email: _emailController.text.trim(),
                                address: _addressController.text.trim(),
                                phoneNumber: _phoneNumberController.text.trim(),
                                dateOfBirth: dateOfBirthForApi,
                                gender: _selectedGender,
                                fatherName: _fatherNameController.text.trim(),
                              );

                              print('Update result: $result');

                              // Show success message with details
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Patient Updated Successfully',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                          'Name: ${_nameController.text.trim()}'),
                                      Text(
                                          'Email: ${_emailController.text.trim()}'),
                                      if (dateOfBirthForApi != null)
                                        Text(
                                            'DOB: ${DateFormat('MMM dd, yyyy').format(dateOfBirthForApi)}'),
                                    ],
                                  ),
                                  backgroundColor: AppColors.success,
                                  duration: const Duration(seconds: 3),
                                ),
                              );

                              // Navigate back with success and updated data
                              Navigator.pop(context, {
                                'success': true,
                                'updatedPatient': {
                                  'id': patientId,
                                  'fullName': _nameController.text.trim(),
                                  'email': _emailController.text.trim(),
                                  'phoneNumber':
                                      _phoneNumberController.text.trim(),
                                  'dateOfBirth':
                                      dateOfBirthForApi?.toIso8601String(),
                                  'gender': _selectedGender,
                                  'fatherName':
                                      _fatherNameController.text.trim(),
                                  'address': _addressController.text.trim(),
                                }
                              });
                            } catch (e) {
                              print('Error updating patient: $e');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Error updating patient: ${e.toString()}'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Please fix the errors in the form'),
                                backgroundColor: AppColors.warning,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: const Text(
                          'Update Patient',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
