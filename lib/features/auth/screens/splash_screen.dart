import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/features/auth/screens/login_screen.dart';
import 'package:orthorec/core/config/app_config.dart';
import 'package:orthorec/features/patient/screens/patient_dashboard.dart';
import 'package:orthorec/features/reception/screens/receptionist_dashboard_screen.dart';
import 'package:orthorec/features/supervisor/screens/supervisor_dashboard.dart';
import 'package:orthorec/features/tmo/screens/tmo_dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    _startAnimations();
    _checkLoginAndNavigate();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _fadeController.forward();
    _scaleController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Future<void> _checkLoginAndNavigate() async {
    await Future.delayed(const Duration(milliseconds: 3000));
    final loggedIn = await AppConfig.loadUserData();
    if (!mounted) return;
    if (loggedIn) {
      final userId = AppConfig.userId;
      final userName = AppConfig.userName;
      final role = AppConfig.userRole;
      if (userId != null && userName != null && role != null) {
        switch (role.toLowerCase()) {
          case 'tmo':
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => TMODashboardScreen(
                  tmoId: userId,
                  tmoNameFromLogin: userName,
                ),
              ),
            );
            return;
          case 'supervisor':
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => SupervisorDashboard(
                  supervisorId: userId,
                  supervisorNameFromLogin: userName,
                ),
              ),
            );
            return;
          case 'receptionist':
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ReceptionistDashboardScreen(
                  receptionistId: userId,
                  assistantNameFromLogin: userName,
                ),
              ),
            );
            return;
          case 'patient':
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => PatientDashBoardScreen(
                  patientId: userId,
                ),
              ),
            );
            return;
        }
      }
    }
    // Default: go to login
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.gradientPrimary,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Background decorative elements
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
              Column(
                children: [
                  Expanded(
                    child: Center(
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: ScaleTransition(
                          scale: _scaleAnimation,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Enhanced logo without background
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
                              const SizedBox(height: 40),
                              // Enhanced text section without background
                              Column(
                                children: [
                                  Text(
                                    "OrthoLink",
                                    style: TextStyle(
                                      fontSize: 42,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textLight,
                                      letterSpacing: 2.0,
                                      shadows: [
                                        Shadow(
                                          color: AppColors.black
                                              .withValues(alpha: 0.3),
                                          offset: const Offset(0, 2),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    "Department Of Orthodontics",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textLight,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Bacha Khan College Of Dentistry",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textLight70,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 60),
                              // Decorative line elements
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 60,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: AppColors.white
                                          .withValues(alpha: 0.4),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Container(
                                    width: 40,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: AppColors.white
                                          .withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Container(
                                    width: 60,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: AppColors.white
                                          .withValues(alpha: 0.4),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Enhanced loading indicator
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.2),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "Loading...",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textLight70,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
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
            ],
          ),
        ),
      ),
    );
  }
}
