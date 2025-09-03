import 'package:flutter/material.dart';
import 'package:orthorec/core/di/service_locator.dart';
import 'package:orthorec/apis/auth_api_service.dart';
import 'package:orthorec/core/config/app_config.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/core/utils/api_utils.dart';
import 'dart:math' as math;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  bool _obscurePassword = true;
  // ignore: unused_field
  String? _error;
  bool _isLoading = false;

  // Animation controllers for blobs
  late AnimationController _blob1Controller;
  late AnimationController _blob2Controller;
  late AnimationController _blob3Controller;
  late AnimationController _blob4Controller;

  @override
  void initState() {
    super.initState();

    // Initialize blob animations
    _blob1Controller = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);

    _blob2Controller = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this,
    )..repeat(reverse: true);

    _blob3Controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat(reverse: true);

    _blob4Controller = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _blob1Controller.dispose();
    _blob2Controller.dispose();
    _blob3Controller.dispose();
    _blob4Controller.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await getIt<AuthApiService>().login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      final user = response['data'];
      if (user == null ||
          user['id'] == null ||
          user['name'] == null ||
          user['role'] == null) {
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Login Error'),
            content: const Text(
                'Invalid user data received. Please contact support.'),
            backgroundColor: AppColors.background,
            titleTextStyle: const TextStyle(
              color: AppColors.error,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
            contentTextStyle: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK',
                    style: TextStyle(color: AppColors.primary)),
              ),
            ],
          ),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }
      await AppConfig.setUserData(
        token: user['token'],
        userId: user['id'],
        userName: user['name'],
        role: user['role'],
      );
      _navigateToDashboard(
        userId: user['id'],
        userName: user['name'],
        role: user['role'],
        token: user['token'],
      );
    } catch (e) {
      String userMessage =
          'Login failed. Please check your credentials and try again.';
      String devMessage = e.toString();
      try {
        userMessage = ApiUtils.getErrorMessage(e);
        if (userMessage.toLowerCase().contains('exception') ||
            userMessage.length > 120) {
          userMessage =
              'Login failed. Please check your credentials and try again.';
        }
      } catch (_) {}
      print('Login error: ' + devMessage);
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Login Failed'),
          content: Text(userMessage),
          backgroundColor: AppColors.background,
          titleTextStyle: const TextStyle(
            color: AppColors.error,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
          contentTextStyle: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  const Text('OK', style: TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToDashboard({
    required String userId,
    required String userName,
    required String role,
    Map<String, dynamic>? roleData,
    String? token,
  }) {
    // Check if user is a patient
    if (role.toLowerCase() == 'patient') {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Access Restricted'),
          content: const Text(
              'Patients are not allowed to login at this time. Please contact the administration for assistance.'),
          backgroundColor: AppColors.background,
          titleTextStyle: const TextStyle(
            color: AppColors.error,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
          contentTextStyle: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  const Text('OK', style: TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      );
      return;
    }

    String dashboardRoute;
    switch (role.toLowerCase()) {
      case 'tmo':
        dashboardRoute = '/tmo-dashboard';
        break;
      case 'supervisor':
        dashboardRoute = '/supervisor-dashboard';
        break;
      case 'receptionist':
        dashboardRoute = '/receptionist-dashboard';
        break;
      default:
        dashboardRoute = '/login';
        return;
    }
    Navigator.pushReplacementNamed(
      context,
      dashboardRoute,
      arguments: {
        'userId': userId,
        'userName': userName,
        'role': role,
        if (roleData != null) 'roleData': roleData,
        if (token != null) 'token': token,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final Duration animDuration = const Duration(milliseconds: 500);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.gradientPrimary,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Animated floating blobs
              AnimatedBuilder(
                animation: _blob1Controller,
                builder: (context, child) {
                  return Positioned(
                    top: 50 +
                        (50 * math.sin(_blob1Controller.value * 2 * math.pi)),
                    right: 20 +
                        (30 * math.cos(_blob1Controller.value * 2 * math.pi)),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                },
              ),
              AnimatedBuilder(
                animation: _blob2Controller,
                builder: (context, child) {
                  return Positioned(
                    top: screenHeight * 0.2 +
                        (40 * math.sin(_blob2Controller.value * 2 * math.pi)),
                    left: 30 +
                        (20 * math.cos(_blob2Controller.value * 2 * math.pi)),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.06),
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                },
              ),
              AnimatedBuilder(
                animation: _blob3Controller,
                builder: (context, child) {
                  return Positioned(
                    top: screenHeight * 0.6 +
                        (60 * math.sin(_blob3Controller.value * 2 * math.pi)),
                    right: 50 +
                        (40 * math.cos(_blob3Controller.value * 2 * math.pi)),
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.04),
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                },
              ),
              AnimatedBuilder(
                animation: _blob4Controller,
                builder: (context, child) {
                  return Positioned(
                    bottom: 100 +
                        (30 * math.sin(_blob4Controller.value * 2 * math.pi)),
                    left: 20 +
                        (25 * math.cos(_blob4Controller.value * 2 * math.pi)),
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.05),
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                },
              ),
              // Static decorative circles (copied from splash)
              Positioned(
                top: -50,
                right: -50,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                bottom: -80,
                left: -80,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.03),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.3,
                left: -30,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.04),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              // Main content
              SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo and text (styled like splash)
                    Hero(
                      tag: "logo",
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        child: Image.asset(
                          'Assets/splash_logo.png',
                          height: 250,
                          width: 250,
                        ),
                      ),
                    ),
                    Text(
                      "OrthoLink",
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                        letterSpacing: 2.0,
                        shadows: [
                          Shadow(
                            color: AppColors.black.withValues(alpha: 0.3),
                            offset: const Offset(0, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      "Department Of Orthodontics",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Bacha Khan College Of Dentistry",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.white.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 25),
                    // Login card (glassmorphic, blurred, animated)
                    AnimatedSlide(
                      duration: animDuration,
                      offset: Offset(0, 0),
                      child: AnimatedOpacity(
                        duration: animDuration,
                        opacity: 1.0,
                        child: Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: Container(
                              width: 380,
                              constraints: const BoxConstraints(maxWidth: 420),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 28, vertical: 32),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: AppColors.white.withValues(alpha: 0.2),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.10),
                                    blurRadius: 32,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: _buildLoginForm(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.5),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome text
          Center(
            child: Column(
              children: [
                Text(
                  'Sign in to your account',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Enhanced text fields
          _buildEnhancedTextField(
            controller: _emailController,
            label: 'Email Address',
            icon: Icons.email_rounded,
            keyboardType: TextInputType.emailAddress,
            focusNode: _emailFocus,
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
          const SizedBox(height: 20),
          _buildEnhancedTextField(
            controller: _passwordController,
            label: 'Password',
            icon: Icons.lock_rounded,
            obscureText: _obscurePassword,
            focusNode: _passwordFocus,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                color: AppColors.white.withValues(alpha: 0.7),
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }
              return null;
            },
          ),
          const SizedBox(height: 32),
          // Enhanced login button
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.darkScaffoldBackground,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.3),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _isLoading ? null : _handleLogin,
                child: Center(
                  child: _isLoading
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.white,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.login_rounded,
                              color: AppColors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Sign In',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    FocusNode? focusNode,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        focusNode: focusNode,
        keyboardType: keyboardType,
        style: TextStyle(
          color: AppColors.white,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: AppColors.white.withValues(alpha: 0.7),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          floatingLabelStyle: TextStyle(
            color: AppColors.white.withValues(alpha: 0.9),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Icon(
            icon,
            color: AppColors.white.withValues(alpha: 0.7),
            size: 18,
          ),
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.white.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.white.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.error.withValues(alpha: 0.7),
              width: 1,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.error,
              width: 1.5,
            ),
          ),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          hintStyle: TextStyle(
            color: AppColors.white.withValues(alpha: 0.4),
            fontSize: 15,
            fontWeight: FontWeight.w400,
          ),
        ),
        validator: validator,
      ),
    );
  }
}
