import 'package:flutter/material.dart';
import 'package:orthorec/apis/tmo_api_service.dart';
import 'package:orthorec/ui/widgets/form_fields.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import 'package:orthorec/ui/colors/colors.dart';

class TMOPatientRegistrationScreen extends StatefulWidget {
  const TMOPatientRegistrationScreen({super.key});

  @override
  State<TMOPatientRegistrationScreen> createState() =>
      _TMOPatientRegistrationScreenState();
}

class _TMOPatientRegistrationScreenState
    extends State<TMOPatientRegistrationScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final PageController _pageController = PageController();
  bool _isLoading = false;
  int _currentPage = 0;

  // Initialize with empty values
  String _name = '';
  String _email = '';
  String _dob = '';
  String _fatherName = '';
  String _phoneNumber = '';
  String _gender = '';
  String _password = '';
  String _confirmPassword = '';
  String _address = '';

  final TmoApiService _apiService = TmoApiService();
  final TextEditingController _phoneNumberController = TextEditingController();

  // Add method to format date for display
  String _formatDateForDisplay(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  // Generate a random password
  String _generatePassword() {
    const String chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final Random random = Random();
    final StringBuffer password = StringBuffer();

    // Generate 8 characters
    for (int i = 0; i < 8; i++) {
      password.write(chars[random.nextInt(chars.length)]);
    }

    return password.toString();
  }

  late AnimationController _animationController;
  // ignore: unused_field
  late Animation<Offset> _slideAnimation;
  // ignore: unused_field
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _password = _generatePassword();
    _confirmPassword = _password;
    _phoneNumberController.text = _phoneNumber;

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeIn));

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeIn));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentPage++;
        if (_currentPage == 2) {
          _password = _generatePassword();
          _confirmPassword = _password;
        }
        _phoneNumberController.text = _phoneNumber;
      });
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentPage--;
        _phoneNumberController.text = _phoneNumber;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();

    if (_password != _confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Add to data
      await _apiService.createPatient(
        fullName: _name,
        email: _email,
        password: _password,
        phoneNumber: _phoneNumber,
        dateOfBirth: DateTime.parse(_dob),
        gender: _gender,
        fatherName: _fatherName,
        address: _address,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Patient Registration successful!')),
        );
        Navigator.pop(context);
        // Navigator.pushReplacementNamed(context, '/receptionist-dashboard');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildPersonalInfoStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Personal Information',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 15),
        CustomTextField(
          controller: TextEditingController(text: _name),
          label: 'Full Name',
          icon: Icons.person,
          onChanged: (value) => _name = value,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your name';
            }
            return null;
          },
        ),
        const SizedBox(height: 10),
        CustomTextField(
          controller: TextEditingController(text: _email),
          label: 'Email',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
          onChanged: (value) => _email = value,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your email';
            }
            if (!value.contains('@')) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),
        const SizedBox(height: 10),
        CustomDatePickerField(
          label: "Date of Birth",
          initialValue: _dob.isEmpty ? null : _formatDateForDisplay(_dob),
          onChanged: (value) {
            setState(() {
              _dob = value;
            });
          },
        ),
        const SizedBox(height: 10),
        CustomTextField(
          controller: TextEditingController(text: _fatherName),
          label: 'Father\'s Name',
          icon: Icons.person_outline,
          onChanged: (value) => _fatherName = value,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter father\'s name';
            }
            return null;
          },
        ),
        const SizedBox(height: 10),
        CustomDropdownField(
          label: 'Gender',
          items: ['Male', 'Female', 'Other'],
          value: _gender,
          onChanged: (value) => _gender = value!,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select your gender';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildContactStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact Information',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 15),
        CustomTextField(
          controller: _phoneNumberController,
          label: 'Contact Number',
          icon: Icons.phone,
          keyboardType: TextInputType.phone,
          onChanged: (value) => _phoneNumber = value,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your contact number';
            }
            return null;
          },
        ),
        const SizedBox(height: 15),
        CustomTextField(
          controller: TextEditingController(text: _address),
          label: 'Address',
          icon: Icons.home,
          onChanged: (value) => _address = value,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your address';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPasswordStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Generated Password',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.grey200,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.inputBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your generated password is:',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _password,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Please save this password. You will need it to log in.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Review Information',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        _buildInfoRow('Name', _name),
        _buildInfoRow('Gender', _gender),
        _buildInfoRow('Date of Birth', _dob),
        _buildInfoRow('Father\'s Name', _fatherName),
        _buildInfoRow('Address', _address),
        _buildInfoRow('Contact Number', _phoneNumber),
        _buildInfoRow('Email', _email),
        _buildInfoRow('Password', _password),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    String displayValue = value;
    if (label == 'Date of Birth' && value.isNotEmpty) {
      displayValue = _formatDateForDisplay(value);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
          Text(
            displayValue,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final isKeyboardVisible = keyboardHeight > 0;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          // Hero Section
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: AppColors.gradientPrimary,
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
                                'Patient Registration',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.onPrimary,
                                  fontSize: 20,
                                ),
                              ),
                              Text(
                                'Register new patient information',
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
                            Icons.person_add,
                            color: AppColors.onPrimary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Step Indicator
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
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _currentPage >= index
                                  ? AppColors.onPrimary
                                  : AppColors.onPrimary.withValues(alpha: 0.3),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Content Section
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: isKeyboardVisible ? keyboardHeight + 16 : 0,
                ),
                child: Column(
                  children: [
                    // Gorgeous Card Container
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 16),
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.10),
                            AppColors.secondary.withValues(alpha: 0.10)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            blurRadius: 32,
                            offset: const Offset(0, 12),
                          ),
                        ],
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          width: 2,
                        ),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOutCubic,
                        height: 420,
                        child: PageView(
                          controller: _pageController,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildPersonalInfoStep(),
                            _buildContactStep(),
                            _buildPasswordStep(),
                            _buildReviewStep(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Navigation Buttons
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.07),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.07),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (_currentPage > 0)
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _previousPage,
                                icon: const Icon(Icons.arrow_back, size: 22),
                                label: const Text('Previous'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.surface,
                                  foregroundColor: AppColors.primary,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 18),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    side: BorderSide(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.18)),
                                  ),
                                  elevation: 0,
                                  textStyle: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                              ),
                            )
                          else
                            const Expanded(child: SizedBox()),
                          const SizedBox(width: 18),
                          if (_currentPage < 3)
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _nextPage,
                                icon: const Icon(Icons.arrow_forward, size: 22),
                                label: const Text('Next'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.onPrimary,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 18),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  elevation: 2,
                                  textStyle: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                              ),
                            )
                          else
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _isLoading ? null : _submitForm,
                                icon: _isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  AppColors.onPrimary),
                                        ),
                                      )
                                    : const Icon(Icons.person_add, size: 22),
                                label: Text(
                                    _isLoading ? 'Registering...' : 'Register'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.onPrimary,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 18),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  elevation: 2,
                                  textStyle: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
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
