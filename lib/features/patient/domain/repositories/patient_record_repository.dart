import 'package:orthorec/features/patient/domain/entities/patient_record.dart';

abstract class PatientRecordRepository {
  Future<List<PatientRecord>> getPatientRecords(String patientId);
  Future<PatientRecord> uploadRecord(
      PatientRecord record, List<String> imagePaths);
  Future<void> deleteRecord(String recordId);
  Future<void> deleteImage(String recordId, String imageUrl);
}
