import 'package:dio/dio.dart';
import 'package:orthorec/features/patient/domain/entities/treatment_record.dart';
import 'package:orthorec/features/patient/domain/repositories/treatment_repository.dart';

class TreatmentRepositoryImpl implements TreatmentRepository {
  final Dio _dio;
  final String _baseUrl = 'YOUR_API_BASE_URL'; // Replace with actual API URL

  TreatmentRepositoryImpl(this._dio);

  @override
  Future<List<TreatmentRecord>> getTreatmentRecords() async {
    try {
      final response = await _dio.get('$_baseUrl/treatments');
      return (response.data as List)
          .map((json) => TreatmentRecord.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch treatment records: $e');
    }
  }

  @override
  Future<List<TreatmentRecord>> getTreatmentRecordsByStatus(
      String status) async {
    try {
      final response = await _dio.get('$_baseUrl/treatments', queryParameters: {
        'status': status,
      });
      return (response.data as List)
          .map((json) => TreatmentRecord.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch treatment records by status: $e');
    }
  }

  @override
  Future<List<TreatmentRecord>> getTreatmentRecordsByPriority(
      String priority) async {
    try {
      final response = await _dio.get('$_baseUrl/treatments', queryParameters: {
        'priority': priority,
      });
      return (response.data as List)
          .map((json) => TreatmentRecord.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch treatment records by priority: $e');
    }
  }

  @override
  Future<List<TreatmentRecord>> getUnassignedPatients() async {
    try {
      final response = await _dio.get('$_baseUrl/treatments/unassigned');
      return (response.data as List)
          .map((json) => TreatmentRecord.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch unassigned patients: $e');
    }
  }

  @override
  Future<List<TreatmentRecord>> getDischargedPatients() async {
    try {
      final response = await _dio.get('$_baseUrl/treatments/discharged');
      return (response.data as List)
          .map((json) => TreatmentRecord.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch discharged patients: $e');
    }
  }

  @override
  Future<TreatmentRecord> getTreatmentRecordById(String id) async {
    try {
      final response = await _dio.get('$_baseUrl/treatments/$id');
      return TreatmentRecord.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch treatment record: $e');
    }
  }

  @override
  Future<void> updateTreatmentRecord(TreatmentRecord record) async {
    try {
      await _dio.put(
        '$_baseUrl/treatments/${record.id}',
        data: record.toJson(),
      );
    } catch (e) {
      throw Exception('Failed to update treatment record: $e');
    }
  }

  @override
  Future<void> addTreatmentStage(String recordId, TreatmentStage stage) async {
    try {
      await _dio.post(
        '$_baseUrl/treatments/$recordId/stages',
        data: stage.toJson(),
      );
    } catch (e) {
      throw Exception('Failed to add treatment stage: $e');
    }
  }

  @override
  Future<void> dischargePatient(String recordId, String summary) async {
    try {
      await _dio.post(
        '$_baseUrl/treatments/$recordId/discharge',
        data: {'summary': summary},
      );
    } catch (e) {
      throw Exception('Failed to discharge patient: $e');
    }
  }

  @override
  Future<void> assignTMO(String recordId, String tmoId) async {
    try {
      await _dio.post(
        '$_baseUrl/treatments/$recordId/assign',
        data: {'tmoId': tmoId},
      );
    } catch (e) {
      throw Exception('Failed to assign TMO: $e');
    }
  }
}
