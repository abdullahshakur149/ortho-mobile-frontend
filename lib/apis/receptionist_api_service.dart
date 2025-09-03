import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:orthorec/core/constants/api_constants.dart';
import 'package:orthorec/core/utils/api_utils.dart';

class ReceptionistApiService {
  final String baseUrl = ApiConstants.baseUrl;

  // Register new patient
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
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/receptionist/create-patient'),
        headers: await ApiUtils.getHeaders(),
        body: jsonEncode({
          'name': fullName,
          'email': email,
          'password': password,
          'phoneNumber': phoneNumber,
          'dateOfBirth': dateOfBirth.toIso8601String(),
          'gender': gender,
          'fatherName': fatherName,
          'address': address,
        }),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data['success'] == true) {
        return data['data'];
      } else {
        throw Exception(
            'Failed to create patient: ${data['message'] ?? response.body}');
      }
    } catch (e) {
      throw Exception('Error creating patient: $e');
    }
  }

  // Get all TMOs with their assigned patients and details
  Future<List<Map<String, dynamic>>> getTmosWithPatients() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/receptionist/details'),
        headers: await ApiUtils.getHeaders(),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return List<Map<String, dynamic>>.from(data['data']);
      } else {
        throw Exception(
            'Failed to get TMOs with patients: ${data['message'] ?? response.body}');
      }
    } catch (e) {
      throw Exception('Error getting TMOs with patients: $e');
    }
  }

  // Get all patients
  Future<List<Map<String, dynamic>>> getAllPatients() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/receptionist/patients'),
        headers: await ApiUtils.getHeaders(),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return List<Map<String, dynamic>>.from(data['data'].map((patient) => {
              'id': patient['_id'],
              'fullName': patient['fullName'],
              'email': patient['email'],
              'address': patient['address'],
              'phoneNumber': patient['phoneNumber'],
              'dateOfBirth': patient['dob'],
              'gender': patient['gender'],
              'fatherName': patient['fathername'],
              'createdAt': patient['createdAt'],
            }));
      } else {
        throw Exception(
            'Failed to get patients: ${data['message'] ?? response.body}');
      }
    } catch (e) {
      throw Exception('Error getting patients: $e');
    }
  }

  // Edit patient profile information
  Future<Map<String, dynamic>> updatePatientProfile({
    required String patientId,
    String? fullName,
    String? email,
    String? address,
    String? phoneNumber,
    DateTime? dateOfBirth,
    String? gender,
    String? fatherName,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (fullName != null) body['fullName'] = fullName;
      if (email != null) body['email'] = email;
      if (address != null) body['address'] = address;
      if (phoneNumber != null) body['phoneNumber'] = phoneNumber;
      if (dateOfBirth != null)
        body['dateOfBirth'] = dateOfBirth.toIso8601String();
      if (gender != null) body['gender'] = gender;
      if (fatherName != null) body['fatherName'] = fatherName;

      final response = await http.put(
        Uri.parse('$baseUrl/receptionist/patients/$patientId'),
        headers: await ApiUtils.getHeaders(),
        body: jsonEncode(body),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['data'];
      } else {
        throw Exception(
            'Failed to update patient: ${data['message'] ?? response.body}');
      }
    } catch (e) {
      throw Exception('Error updating patient: $e');
    }
  }

  // Get appointment details
  Future<Map<String, dynamic>> getAppointmentDetails(
      String appointmentId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/receptionist/appointments/$appointmentId'),
        headers: await ApiUtils.getHeaders(),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get appointment details: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error getting appointment details: $e');
    }
  }

  // Get patients without assigned TMO
  Future<List<Map<String, dynamic>>> getUnassignedPatients() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/receptionist/patients'),
        headers: await ApiUtils.getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data'].map((patient) => {
                'id': patient['_id'],
                'name': patient['fullName'],
                'email': patient['email'],
                'phoneNumber': patient['phoneNumber'],
                'dateOfBirth': patient['dob'],
                'gender': patient['gender'],
                'fatherName': patient['fatherName'] ?? '',
                'address': patient['address'] ?? '',
                // ignore: equal_keys_in_map
                'phoneNumber': patient['phoneNumber']
              }));
        }
        return [];
      } else {
        throw Exception('Failed to get unassigned patients: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error getting unassigned patients: $e');
    }
  }

  // Get single patient details
  Future<Map<String, dynamic>> getPatientDetails(String patientId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/receptionist/patient/$patientId'),
        headers: await ApiUtils.getHeaders(),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['data'];
      } else {
        throw Exception(
            'Failed to get patient details: ${data['message'] ?? response.body}');
      }
    } catch (e) {
      throw Exception('Error getting patient details: $e');
    }
  }

  // Create new appointment
  Future<Map<String, dynamic>> createAppointment({
    required String patientId,
    required DateTime date,
    required String time,
    required String reason,
    String? notes,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/receptionist/patient/$patientId/appointments'),
        headers: await ApiUtils.getHeaders(),
        body: jsonEncode({
          'date': date.toIso8601String(),
          'time': time,
          'reason': reason,
          'notes': notes,
        }),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create appointment: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error creating appointment: $e');
    }
  }

  // Get today's and upcoming appointments
  Future<List<Map<String, dynamic>>> getAppointments() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/receptionist/appointments'),
        headers: await ApiUtils.getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return List<Map<String, dynamic>>.from(
              data['data'].map((appointment) => {
                    'id': appointment['_id'],
                    'date': appointment['date'],
                    'time': appointment['time'],
                    'status': appointment['status'],
                    'patientId': appointment['patient']['_id'],
                    'patientName': appointment['patient']['fullName'],
                    'patientEmail': appointment['patient']['email'],
                    'patientPhone': appointment['patient']['phoneNumber'],
                    'gender': appointment['patient']['gender'],
                    'notes': appointment['reason'] ?? '',
                    'condition': appointment['status'] ?? 'Pending',
                    'previousTreatment': appointment['notes'] ?? 'None'
                  }));
        }
        return [];
      } else {
        throw Exception('Failed to get appointments: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error getting appointments: $e');
    }
  }

  // Get detailed appointment information
  Future<Map<String, dynamic>> getDetailedAppointmentInfo(
      String appointmentId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/receptionist/appointments/$appointmentId'),
        headers: await ApiUtils.getHeaders(),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
            'Failed to get detailed appointment info: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error getting detailed appointment info: $e');
    }
  }

  // Get receptionist profile data
  Future<Map<String, dynamic>> getReceptionistProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/receptionist/profile'),
        headers: await ApiUtils.getHeaders(),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['data'];
      } else {
        throw Exception(
            'Failed to get receptionist profile: ${data['message'] ?? response.body}');
      }
    } catch (e) {
      throw Exception('Error getting receptionist profile: $e');
    }
  }

  // Update receptionist profile data
  Future<Map<String, dynamic>> updateReceptionistProfile({
    String? fullName,
    String? email,
    String? phoneNumber,
    String? currentPassword,
    String? newPassword,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (fullName != null) body['fullName'] = fullName;
      if (email != null) body['email'] = email;
      if (phoneNumber != null) body['phoneNumber'] = phoneNumber;
      if (currentPassword != null) body['currentPassword'] = currentPassword;
      if (newPassword != null) body['newPassword'] = newPassword;

      final response = await http.put(
        Uri.parse('$baseUrl/receptionist/profile'),
        headers: await ApiUtils.getHeaders(),
        body: jsonEncode(body),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['data'];
      } else {
        throw Exception(
            'Failed to update receptionist profile: ${data['message'] ?? response.body}');
      }
    } catch (e) {
      throw Exception('Error updating receptionist profile: $e');
    }
  }
}
