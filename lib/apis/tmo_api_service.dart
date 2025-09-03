import 'package:orthorec/core/network/api_client.dart';

class TmoApiService {
  final ApiClient _apiClient;

  TmoApiService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  // Get all assigned patients
  Future<List<Map<String, dynamic>>> getAssignedPatients() async {
    final response = await _apiClient.get('/tmo/patients');
    return List<Map<String, dynamic>>.from(response['data']);
  }

  // Get single patient details
  Future<Map<String, dynamic>> getPatientDetails(String patientId) async {
    final response = await _apiClient.get('/tmo/patient/$patientId');
    if (response['data'] == null) {
      throw Exception('No data found for patient with id: $patientId');
    }
    return response['data'];
  }

  // Update patient medical information
  Future<Map<String, dynamic>> updatePatientMedicalInfo({
    required String patientId,
    Map<String, dynamic>? currentHealthStatus,
    Map<String, dynamic>? medicalHistory,
    Map<String, dynamic>? medicationsAndAllergies,
  }) async {
    final body = <String, dynamic>{};
    if (currentHealthStatus != null)
      body['currentHealthStatus'] = currentHealthStatus;
    if (medicalHistory != null) body['medicalHistory'] = medicalHistory;
    if (medicationsAndAllergies != null)
      body['medicationsAndAllergies'] = medicationsAndAllergies;
    final response =
        await _apiClient.put('/tmo/patient/$patientId/medical-info', body);
    return response;
  }

  // Create new appointment for a patient
  Future<Map<String, dynamic>> createAppointment({
    required String patientId,
    required String date,
    required String time,
    required String reason,
    String? notes,
  }) async {
    final body = {
      'date': date,
      'time': time,
      'reason': reason,
      if (notes != null) 'notes': notes,
    };
    final response =
        await _apiClient.post('/tmo/patient/$patientId/appointments', body);
    return response['data'];
  }

  // Get today's and upcoming appointments
  Future<List<Map<String, dynamic>>> getAppointments() async {
    final response = await _apiClient.get('/tmo/appointments');
    return List<Map<String, dynamic>>.from(response['data']).map((apt) {
      // Always set 'id' from '_id' if present
      final newApt = {...apt};
      if (apt.containsKey('_id')) {
        newApt['id'] = apt['_id'];
      }
      // Ensure patientId is present and is a string
      if (apt['patientId'] == null &&
          apt['patient'] != null &&
          apt['patient']['_id'] != null) {
        newApt['patientId'] = apt['patient']['_id'].toString();
      } else if (apt['patientId'] != null) {
        newApt['patientId'] = apt['patientId'].toString();
      }
      return newApt;
    }).toList();
  }

  // Get detailed appointment information
  Future<Map<String, dynamic>> getAppointmentDetails(
      String appointmentId) async {
    final response = await _apiClient.get('/tmo/appointments/$appointmentId');
    // The backend returns { data: { appointment: {...}, ... } }
    final data = response['data'];
    if (data != null && data['appointment'] != null) {
      // Flatten the appointment map and ensure 'id' is present at the top level
      return {
        ...data['appointment'],
        ...data,
      };
    }
    return data;
  }

  // Update appointment status
  Future<Map<String, dynamic>> updateAppointmentStatus({
    required String appointmentId,
    required String status,
    String? rescheduledDate,
    String? rescheduledTime,
  }) async {
    if (appointmentId.isEmpty) {
      throw ArgumentError('Appointment ID cannot be empty');
    }
    final body = {
      'status': status,
      if (rescheduledDate != null) 'rescheduledDate': rescheduledDate,
      if (rescheduledTime != null) 'rescheduledTime': rescheduledTime,
    };
    final response =
        await _apiClient.put('/tmo/appointments/$appointmentId/status', body);
    return response['data'];
  }

  // Delete an appointment
  Future<bool> deleteAppointment(String appointmentId) async {
    if (appointmentId.isEmpty) {
      throw ArgumentError('Appointment ID cannot be empty');
    }
    
    final response = await _apiClient.delete('/tmo/appointments/$appointmentId');
    return response['success'] == true;
  }

  // Update appointment notes
  Future<Map<String, dynamic>> updateAppointmentNotes({
    required String appointmentId,
    required String notes,
  }) async {
    final body = {'notes': notes};
    final response =
        await _apiClient.put('/tmo/appointments/$appointmentId/notes', body);
    // Return updated notes and updatedAt if present
    if (response['data'] != null) {
      return {
        'notes': response['data']['notes'],
        'notesUpdatedAt':
            response['data']['updatedAt'] ?? response['data']['notesUpdatedAt'],
      };
    }
    return response['data'];
  }

  // Get detailed patient information (excluding appointments)
  Future<Map<String, dynamic>> getPatientDetailsDetailed(
      String patientId) async {
    final response = await _apiClient.get('/tmo/patients/$patientId/details');
    return response['data'];
  }

  // Get all active patients assigned to TMO (excluding appointments)
  Future<List<Map<String, dynamic>>> getActivePatients() async {
    final response = await _apiClient.get('/tmo/patients/active');
    return List<Map<String, dynamic>>.from(response['data']);
  }

  // Get TMO analytics and statistics
  Future<Map<String, dynamic>> getAnalytics() async {
    final endpoint = '/tmo/analytics';
    final response = await _apiClient.get(endpoint);
    return response['data'];
  }

  // Update a patient's status to completed or cancelled
  Future<Map<String, dynamic>> updatePatientStatus({
    required String patientId,
    required String status,
  }) async {
    final body = {'status': status};
    final response =
        await _apiClient.put('/tmo/patients/$patientId/status', body);
    return response['data'];
  }

  // Get TMO profile data
  Future<Map<String, dynamic>> getTMOProfile() async {
    final response = await _apiClient.get('/tmo/profile');
    return response['data'];
  }

  // Update TMO profile data
  Future<Map<String, dynamic>> updateTMOProfile({
    String? fullName,
    String? email,
    String? phoneNumber,
    String? specialization,
    String? currentPassword,
    String? newPassword,
  }) async {
    final body = <String, dynamic>{};
    if (fullName != null) body['fullName'] = fullName;
    if (email != null) body['email'] = email;
    if (phoneNumber != null) body['phoneNumber'] = phoneNumber;
    if (specialization != null) body['specialization'] = specialization;
    if (currentPassword != null) body['currentPassword'] = currentPassword;
    if (newPassword != null) body['newPassword'] = newPassword;

    final response = await _apiClient.put('/tmo/profile', body);
    return response['data'];
  }

  // Create new patient and assign to TMO
  Future<Map<String, dynamic>> createPatient({
    required String fullName,
    required String email,
    required String password,
    required String phoneNumber,
    required DateTime dateOfBirth,
    required String gender,
    required String fatherName,
    required String address,
  }) async {
    final body = {
      'name': fullName,
      'email': email,
      'password': password,
      'phoneNumber': phoneNumber,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'fatherName': fatherName,
      'address': address,
    };
    final response = await _apiClient.post('/tmo/create-patient', body);
    if (response['success'] == true && response['data'] != null) {
      return response['data'];
    } else {
      throw Exception('Failed to create patient: '
          '${response['message'] ?? 'Unknown error'}');
    }
  }
}
