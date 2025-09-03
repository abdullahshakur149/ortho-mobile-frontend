import 'package:orthorec/features/patient/domain/entities/patient.dart';

class PatientData {
  static final List<Patient> _patients = [];

  static void addPatient(Patient patient) {
    _patients.add(patient);
  }

  static void updatePatient(Patient updatedPatient) {
    final index = _patients.indexWhere((p) => p.id == updatedPatient.id);
    if (index != -1) {
      _patients[index] = updatedPatient;
    } else {
      throw Exception('Patient not found');
    }
  }

  static void deletePatient(String id) {
    _patients.removeWhere((p) => p.id == id);
  }

  static List<Patient> getPatients() {
    return List.unmodifiable(_patients);
  }

  static Patient getPatientById(String id) {
    return _patients.firstWhere(
      (p) => p.id == id,
      orElse: () => throw Exception('Patient not found'),
    );
  }
}
