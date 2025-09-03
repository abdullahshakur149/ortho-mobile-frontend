import 'package:orthorec/features/patient/domain/entities/patient.dart';

abstract class PatientRepository {
  Future<bool> registerPatient(Patient patient);
  Future<List<Patient>> getUnassignedPatients();
}
