import 'package:orthorec/apis/supervisor_api_service.dart';
import 'package:orthorec/apis/receptionist_api_service.dart';
import 'package:orthorec/features/patient/domain/entities/patient.dart';
import 'package:orthorec/features/patient/domain/repositories/patient_repository.dart';
import 'package:orthorec/features/auth/models/user_model.dart';
import 'package:orthorec/features/patient/data/models/patient_model.dart';

class PatientRepositoryImpl implements PatientRepository {
  final SupervisorApiService _supervisorApiService;
  final ReceptionistApiService _receptionistApiService;

  PatientRepositoryImpl()
      : _supervisorApiService = SupervisorApiService(),
        _receptionistApiService = ReceptionistApiService();

  @override
  Future<bool> registerPatient(Patient patient) async {
    try {
      final response = await _receptionistApiService.createPatient(
        fullName: patient.user.name,
        email: patient.user.email,
        password: patient.user.password,
        phoneNumber: patient.user.phoneNumber,
        dateOfBirth: patient.patientInfo.dateOfBirth,
        gender: patient.patientInfo.gender,
        fatherName: patient.patientInfo.fatherName,
        address: patient.patientInfo.address,
      );
      return response['success'] as bool? ?? false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<List<Patient>> getUnassignedPatients() async {
    try {
      final response = await _supervisorApiService.getPatients();
      return _mapApiResponseToPatients(response);
    } catch (e) {
      return [];
    }
  }

  List<Patient> _mapApiResponseToPatients(List<Map<String, dynamic>> response) {
    return response.map((data) {
      final user = User(
        id: data['id'],
        name: data['name'],
        email: data['email'],
        password: '', // Password is not needed for display
        role: 'patient',
        phoneNumber: data['phoneNumber'] ?? '',
        isActive: data['isActive'] ?? true,
      );

      final patientModel = PatientModel(
        userId: data['id'],
        dateOfBirth: DateTime.parse(data['dateOfBirth']),
        gender: data['gender'],
        fatherName: data['fatherName'] ?? '',
        phoneNumber: data['phoneNumber'] ?? '',
        assignedTMOId: data['assignedTMOId'],
        address: data['address'] ?? '',
        assignedTMO: data['assignedTMO'] != null
            ? AssignedTMO.fromJson(data['assignedTMO'])
            : null,
      );

      return Patient(
        user: user,
        patientInfo: patientModel,
        assignedTMOId: data['assignedTMOId'],
      );
    }).toList();
  }

  Future<Patient?> getPatientById(String id) async {
    // Implementation needed
    throw UnimplementedError();
  }

  Future<List<Patient>> getPatientsByTMO(String tmoName) async {
    // Implementation needed
    throw UnimplementedError();
  }

  Future<List<Patient>> getUpcomingAppointments() async {
    // Implementation needed
    throw UnimplementedError();
  }

  Future<List<Patient>> getAllPatients() async {
    // Implementation needed
    throw UnimplementedError();
  }
}
