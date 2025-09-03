import 'package:orthorec/features/tmo/models/tmo.dart';
import 'package:orthorec/features/patient/domain/entities/patient.dart';
import 'package:orthorec/features/tmo/models/tmo_model.dart' show TMOStatus;

abstract class SupervisorRepository {
  Future<List<TMO>> getAllTMOs();
  Future<List<TMO>> getAvailableTMOs();
  Future<bool> assignPatientToTMO(String tmoId, String patientId);
  Future<bool> updateTMOStatus(String tmoId, TMOStatus status);
  Future<List<TMO>> getTMOsByStatus(TMOStatus status);
  Future<List<Patient>> getPatients();
  Future<List<Map<String, dynamic>>> getPatientAssignments();
}
