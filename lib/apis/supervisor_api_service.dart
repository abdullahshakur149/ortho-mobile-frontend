// ignore_for_file: unnecessary_cast

import 'package:orthorec/core/network/api_client.dart';

class SupervisorApiService {
  final ApiClient _apiClient;

  SupervisorApiService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<Map<String, dynamic>> assignPatientToTMO({
    required String patientId,
    required String tmoId,
  }) async {
    final response = await _apiClient.post(
      '/supervisor/assign-tmo',
      {'patientId': patientId, 'tmoId': tmoId},
    );
    if (response is Map<String, dynamic> && response['success'] == true) {
      return response;
    }
    throw Exception('Failed to assign patient to TMO');
  }

  Future<List<Map<String, dynamic>>> getAvailableTMOs() async {
    final response = await _apiClient.get('/supervisor/tmos');
    if (response is Map<String, dynamic> && response['success'] == true) {
      final data = response['data'];
      if (data is List) {
        return (data).cast<Map<String, dynamic>>();
      }
    }
    throw Exception('Failed to fetch TMOs');
  }

  Future<List<Map<String, dynamic>>> getPatients() async {
    final response = await _apiClient.get('/supervisor/patients');
    if (response is Map<String, dynamic> && response['success'] == true) {
      final data = response['data'];
      if (data is List) {
        return (data).cast<Map<String, dynamic>>();
      }
    }
    throw Exception('Failed to fetch patients');
  }

  Future<List<Map<String, dynamic>>> getAllStaff() async {
    final response = await _apiClient.get('/supervisor/staff');
    if (response is Map<String, dynamic> && response['success'] == true) {
      final data = response['data'];
      if (data is List) {
        return (data).cast<Map<String, dynamic>>();
      }
    }
    throw Exception('Failed to fetch staff');
  }

  Future<Map<String, dynamic>> getStaffDetails(String staffId) async {
    final response = await _apiClient.get('/supervisor/staff/$staffId');
    if (response is Map<String, dynamic> && response['success'] == true) {
      return response['data'];
    }
    throw Exception('Failed to fetch staff details');
  }

  Future<List<Map<String, dynamic>>> getPatientAssignments() async {
    final response = await _apiClient.get('/supervisor/patient-assignments');
    if (response is Map<String, dynamic> && response['success'] == true) {
      final data = response['data'];
      if (data is List) {
        return (data).cast<Map<String, dynamic>>();
      }
    }
    // If no assignments found, return empty list instead of throwing
    return [];
  }

  Future<void> createTMO({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String specialization,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/supervisor/tmo',
      {
        'fullName': fullName,
        'email': email,
        'phoneNumber': phoneNumber,
        'specialization': specialization,
        'password': password,
      },
    );
    if (response is Map<String, dynamic> && response['success'] == true) {
      return;
    }
    throw Exception('Failed to create TMO');
  }

  Future<void> createReceptionist({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/supervisor/receptionist',
      {
        'fullName': fullName,
        'email': email,
        'phoneNumber': phoneNumber,
        'password': password,
      },
    );
    if (response is Map<String, dynamic> && response['success'] == true) {
      return;
    }
    throw Exception('Failed to create receptionist');
  }

  // Get all appointments (for supervisor)
  Future<List<Map<String, dynamic>>> getAllAppointments() async {
    final response = await _apiClient.get('/supervisor/appointments');
    if (response is Map<String, dynamic> && response['success'] == true) {
      final data = response['data'];
      if (data is List) {
        return (data).cast<Map<String, dynamic>>();
      }
    }
    throw Exception('Failed to fetch appointments');
  }

  Future<List<Map<String, dynamic>>> getAppointmentsForTMO(String tmoId) async {
    final response =
        await _apiClient.get('/supervisor/tmo/$tmoId/appointments');
    if (response is Map<String, dynamic> && response['success'] == true) {
      final data = response['data'];
      if (data is List) {
        return (data).cast<Map<String, dynamic>>();
      }
    }
    throw Exception('Failed to fetch appointments for TMO');
  }

  Future<Map<String, dynamic>> updatePatientStatus({
    required String patientId,
    required String status,
  }) async {
    final response = await _apiClient.put(
      '/supervisor/patients/$patientId/status',
      {'status': status},
    );
    if (response is Map<String, dynamic> && response['success'] == true) {
      return response['data'];
    }
    throw Exception('Failed to update patient status');
  }

  // Get analytics for a specific TMO
  Future<Map<String, dynamic>> getTMOAnalytics(String tmoId) async {
    final response = await _apiClient.get('/supervisor/tmo/$tmoId/analytics');
    if (response is Map<String, dynamic> && response['success'] == true) {
      return response['data'];
    }
    throw Exception('Failed to fetch analytics for TMO');
  }

  Future<Map<String, dynamic>> getPatientFullInfo(String patientId) async {
    final response = await _apiClient.get('/supervisor/patient/$patientId');
    if (response is Map<String, dynamic> && response['success'] == true) {
      final data = response['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
    }
    throw Exception('Failed to fetch full patient info');
  }

  // Get supervisor profile
  Future<Map<String, dynamic>> getSupervisorProfile() async {
    final response = await _apiClient.get('/supervisor/profile');
    if (response is Map<String, dynamic> && response['success'] == true) {
      return response['data'];
    }
    throw Exception('Failed to fetch supervisor profile');
  }

  // Update supervisor profile
  Future<Map<String, dynamic>> updateSupervisorProfile({
    String? fullName,
    String? email,
    String? phoneNumber,
    String? currentPassword,
    String? newPassword,
  }) async {
    final updateData = <String, dynamic>{};

    if (fullName != null) updateData['fullName'] = fullName;
    if (email != null) updateData['email'] = email;
    if (phoneNumber != null) updateData['phoneNumber'] = phoneNumber;
    if (currentPassword != null)
      updateData['currentPassword'] = currentPassword;
    if (newPassword != null) updateData['newPassword'] = newPassword;

    final response = await _apiClient.put('/supervisor/profile', updateData);
    if (response is Map<String, dynamic> && response['success'] == true) {
      return response['data'];
    }
    throw Exception('Failed to update supervisor profile');
  }

  // Get treatment progress for a patient
  Future<Map<String, dynamic>> getPatientTreatmentProgress(
      String patientId) async {
    final response = await _apiClient
        .get('/supervisor/patient/$patientId/treatment-progress');
    if (response is Map<String, dynamic> && response['success'] == true) {
      final data = response['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
    }
    throw Exception('Failed to fetch treatment progress');
  }

  Future<void> createSupervisor({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/supervisor/create-supervisor',
      {
        'fullName': fullName,
        'email': email,
        'password': password,
      },
    );
    if (response is Map<String, dynamic> && response['success'] == true) {
      return;
    }
    throw Exception('Failed to create supervisor');
  }

  // Get today's TMO appointments
  Future<List<Map<String, dynamic>>> getTodayTMOAppointments() async {
    final response = await _apiClient.get('/supervisor/today-tmo-appointments');
    if (response is Map<String, dynamic> && response['success'] == true) {
      final data = response['data'];
      if (data is List) {
        return (data).cast<Map<String, dynamic>>();
      }
    }
    throw Exception('Failed to fetch today\'s TMO appointments');
  }

  // Delete/Deactivate staff member
  Future<Map<String, dynamic>> deleteStaff(String staffId) async {
    final response = await _apiClient.delete('/supervisor/staff/$staffId');
    if (response is Map<String, dynamic> && response['success'] == true) {
      return response;
    }
    throw Exception('Failed to delete staff member');
  }

  // Reactivate staff member
  Future<Map<String, dynamic>> reactivateStaff(String staffId) async {
    final response =
        await _apiClient.put('/supervisor/staff/$staffId/reactivate', {});
    if (response is Map<String, dynamic> && response['success'] == true) {
      return response;
    }
    throw Exception('Failed to reactivate staff member');
  }
}
