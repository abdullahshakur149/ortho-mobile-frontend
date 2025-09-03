import 'package:orthorec/core/config/app_config.dart';

class ApiConstants {
  static String baseUrl = AppConfig.apiUrl + '/api/v1';

  // API Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';

  // Receptionist Endpoints
  static const String createPatient = '/receptionist/create-patient';
  static const String getAppointments = '/receptionist/appointments';
  static const String getPatients = '/receptionist/patients';

  // Headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
