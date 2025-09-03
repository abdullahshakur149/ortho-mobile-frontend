import 'package:dio/dio.dart';
import 'package:orthorec/apis/supervisor_api_service.dart';
import 'package:orthorec/core/network/api_client.dart';
import 'package:orthorec/features/tmo/models/tmo.dart';
import 'package:orthorec/features/tmo/models/tmo_model.dart';
import 'package:orthorec/features/supervisor/domain/repositories/supervisor_repository.dart';
import 'package:orthorec/features/auth/models/user_model.dart';
import 'package:orthorec/features/patient/domain/entities/patient.dart';
import 'package:orthorec/features/patient/data/models/patient_model.dart';
import 'package:http/http.dart' as http;

class SupervisorRepositoryImpl implements SupervisorRepository {
  final SupervisorApiService _apiService;

  SupervisorRepositoryImpl(Dio dio)
      : _apiService =
            SupervisorApiService(apiClient: ApiClient(client: http.Client()));

  List<TMO> _mapApiResponseToTMOs(List<Map<String, dynamic>> response) {
    return response.map((data) {
      // Extract user data from the response
      final userData = data['user'] as Map<String, dynamic>? ?? data;

      final user = User(
        id: userData['_id']?.toString() ?? userData['id']?.toString() ?? '',
        name: userData['fullName']?.toString() ??
            userData['name']?.toString() ??
            '',
        email: userData['email']?.toString() ?? '',
        password: '', // Password is not needed for display
        role: 'tmo',
        phoneNumber: userData['phoneNumber']?.toString() ?? '',
        isActive: userData['isActive'] as bool? ?? true,
      );

      final tmoModel = TmoModel(
        tmoId: user.id,
        status: _parseTMOStatus(data['status']),
        assignedPatientId: data['assignedPatientId']?.toString(),
        assignedPatientName: data['assignedPatientName']?.toString(),
        isAssigned: data['isAssigned'] as bool? ?? false,
      );

      return TMO.fromUserAndTmoModel(
        user,
        tmoModel,
        status: tmoModel.isAssigned ? TMOStatus.assigned : TMOStatus.free,
        assignedPatientId: tmoModel.assignedPatientId,
        assignedPatientName: tmoModel.assignedPatientName,
        isAssigned: tmoModel.isAssigned,
      );
    }).toList();
  }

  TMOStatus _parseTMOStatus(dynamic status) {
    if (status == null) return TMOStatus.free;

    final statusStr = status.toString().toLowerCase();
    if (statusStr == 'assigned' || statusStr == 'busy') {
      return TMOStatus.assigned;
    }
    return TMOStatus.free;
  }

  List<Patient> _mapApiResponseToPatients(List<Map<String, dynamic>> response) {
    return response.map((data) {
      final id = data['id']?.toString() ?? data['_id']?.toString() ?? '';

      final user = User(
        id: id,
        name: data['fullName']?.toString() ?? '',
        email: data['email']?.toString() ?? '',
        password: '', // Password is not needed for display
        role: 'patient',
        phoneNumber: data['phoneNumber']?.toString() ?? '',
        isActive: data['isActive'] as bool? ?? true,
      );

      final patientModel = PatientModel(
        userId: id,
        dateOfBirth: DateTime.tryParse(data['dateOfBirth']?.toString() ?? '') ??
            DateTime.now(),
        gender: data['gender']?.toString() ?? 'Unknown',
        fatherName: data['fatherName']?.toString() ?? '',
        phoneNumber: data['phoneNumber']?.toString() ?? '',
        assignedTMOId: data['assignedTMO']?['id']?.toString(),
        assignedTMO: data['assignedTMO'] != null
            ? AssignedTMO.fromJson(data['assignedTMO'] as Map<String, dynamic>)
            : null,
        address: data['address']?.toString() ?? '',
      );

      return Patient(
        user: user,
        patientInfo: patientModel,
        assignedTMOId: data['assignedTMO']?['id']?.toString(),
        isAssigned: data['isAssigned'] as bool? ?? false,
      );
    }).toList();
  }

  @override
  Future<List<TMO>> getAllTMOs() async {
    try {
      final response = await _apiService.getAvailableTMOs();
      final tmos = _mapApiResponseToTMOs(response);
      return tmos;
    } catch (e) {
      print('Error in getAllTMOs: $e');
      rethrow;
    }
  }

  @override
  Future<List<TMO>> getAvailableTMOs() async {
    try {
      final response = await _apiService.getAvailableTMOs();
      final tmos = _mapApiResponseToTMOs(response);
      return tmos;
    } catch (e) {
      print('Error in getAvailableTMOs: $e');
      rethrow;
    }
  }

  @override
  Future<bool> assignPatientToTMO(String tmoId, String patientId) async {
    try {
      final response = await _apiService.assignPatientToTMO(
        patientId: patientId,
        tmoId: tmoId,
      );
      return response['success'] as bool? ?? false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<List<Patient>> getPatients() async {
    try {
      final response = await _apiService.getPatients();
      final patients = _mapApiResponseToPatients(response);
      return patients;
    } catch (e) {
      print('Error in getPatients: $e');
      rethrow;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getPatientAssignments() async {
    try {
      final response = await _apiService.getPatientAssignments();
      return response;
    } catch (e) {
      print('Error in getPatientAssignments: $e');
      rethrow;
    }
  }

  @override
  Future<bool> updateTMOStatus(String tmoId, TMOStatus status) async {
    // This is a stub. Implement the actual API call as needed.
    // Example: await _apiService.updateTMOStatus(tmoId, status);
    return true;
  }

  @override
  Future<List<TMO>> getTMOsByStatus(TMOStatus status) async {
    // This is a stub. Implement the actual API call as needed.
    final all = await getAllTMOs();
    return all.where((tmo) => tmo.status == status).toList();
  }
}
