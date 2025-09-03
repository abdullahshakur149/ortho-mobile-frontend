import 'package:flutter/material.dart';
import 'package:orthorec/features/supervisor/screens/patient_treatment_status_screen.dart';
import 'package:orthorec/features/supervisor/screens/tmo_managment_screen.dart';
import 'package:orthorec/features/tmo/screens/tmo_patient_registration_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/patient/screens/patient_dashboard.dart';
import '../../features/reception/screens/receptionist_dashboard_screen.dart';
import '../../features/reception/screens/patient_registration_screen.dart';
import '../../features/supervisor/screens/manage_staff_screen.dart.dart';
import '../../features/tmo/screens/tmo_dashboard_screen.dart';
import '../../features/supervisor/screens/supervisor_dashboard.dart';
import '../../features/supervisor/screens/supervisor_profile_screen.dart';
import '../../features/supervisor/screens/assign_patients.dart';
import '../../features/supervisor/screens/analytics_screen.dart';
import '../../features/supervisor/screens/create_staff_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      // Supervisor Dashboard
      case '/supervisor-dashboard':
        final args = settings.arguments as Map<String, dynamic>?;
        if (args == null || args['userId'] == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(
                child: Text('Invalid arguments for supervisor dashboard'),
              ),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => SupervisorDashboard(
            supervisorId: args['userId'] as String,
            supervisorNameFromLogin: args['userName'] as String?,
          ),
        );

      // TMO Dashboard
      case '/tmo-dashboard':
        final args = settings.arguments as Map<String, dynamic>?;
        if (args == null || args['userId'] == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(
                child: Text('Invalid arguments for TMO dashboard'),
              ),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => TMODashboardScreen(
            tmoId: args['userId'] as String,
            tmoNameFromLogin: args['userName'] as String?,
            isViewOnly: false,
          ),
        );

      // Receptionist Dashboard
      case '/receptionist-dashboard':
        final args = settings.arguments as Map<String, dynamic>?;
        if (args == null || args['userId'] == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(
                child: Text('Invalid arguments for receptionist dashboard'),
              ),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => ReceptionistDashboardScreen(
            receptionistId: args['userId'] as String,
            isViewOnly: args['isViewOnly'] as bool? ?? false,
            assistantNameFromLogin: args['userName'] as String,
          ),
        );

      // Patient Dashboard
      case '/patient-dashboard':
        final args = settings.arguments as Map<String, dynamic>?;
        if (args == null || args['userId'] == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(
                child: Text('Invalid arguments for patient dashboard'),
              ),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => PatientDashBoardScreen(
            patientId: args['userId'] as String,
          ),
        );

      case '/patient-register':
        return MaterialPageRoute(
            builder: (_) => const PatientRegistrationScreen());

      case '/tmo-patient-register':
        return MaterialPageRoute(
            builder: (_) => const TMOPatientRegistrationScreen());
      case '/user-list':
        return MaterialPageRoute(builder: (_) => const ManageStaffScreen());

      case '/tmo-management':
        return MaterialPageRoute(builder: (_) => const TMOManagementScreen());

      case '/assign-patients':
        return MaterialPageRoute(builder: (_) => const AssignPatientsScreen());

      case '/treatment-status':
        return MaterialPageRoute(
            builder: (_) => PatientTreatmentStatusScreen());

      case '/analytics':
        return MaterialPageRoute(builder: (_) => const AnalyticsScreen());

      case '/create-staff':
        return MaterialPageRoute(
          builder: (_) => const CreateStaffScreen(),
        );

      case '/supervisor-profile':
        final args = settings.arguments as Map<String, dynamic>?;
        if (args == null || args['supervisorId'] == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(
                child: Text('Invalid arguments for supervisor profile'),
              ),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => SupervisorProfileScreen(
            supervisorId: args['supervisorId'] as String,
            supervisorNameFromLogin: args['supervisorNameFromLogin'] as String?,
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
