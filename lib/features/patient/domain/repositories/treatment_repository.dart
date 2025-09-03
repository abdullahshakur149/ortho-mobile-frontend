import 'package:orthorec/features/patient/domain/entities/treatment_record.dart';

abstract class TreatmentRepository {
  Future<List<TreatmentRecord>> getTreatmentRecords();
  Future<List<TreatmentRecord>> getTreatmentRecordsByStatus(String status);
  Future<List<TreatmentRecord>> getTreatmentRecordsByPriority(String priority);
  Future<List<TreatmentRecord>> getUnassignedPatients();
  Future<List<TreatmentRecord>> getDischargedPatients();
  Future<TreatmentRecord> getTreatmentRecordById(String id);
  Future<void> updateTreatmentRecord(TreatmentRecord record);
  Future<void> addTreatmentStage(String recordId, TreatmentStage stage);
  Future<void> dischargePatient(String recordId, String summary);
  Future<void> assignTMO(String recordId, String tmoId);
}
