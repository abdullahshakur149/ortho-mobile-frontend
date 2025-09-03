import 'dart:io';
import 'package:orthorec/features/patient/domain/entities/patient_record.dart';
import 'package:orthorec/features/patient/domain/repositories/patient_record_repository.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class PatientRecordRepositoryImpl implements PatientRecordRepository {
  // In-memory storage for demo purposes
  static final Map<String, List<PatientRecord>> _records = {};

  @override
  Future<List<PatientRecord>> getPatientRecords(String patientId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    return _records[patientId] ?? [];
  }

  @override
  Future<PatientRecord> uploadRecord(
      PatientRecord record, List<String> imagePaths) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // In a real app, you would:
    // 1. Upload images to cloud storage (e.g., Firebase Storage)
    // 2. Get the download URLs
    // 3. Save the record with image URLs to the database

    // For demo, we'll just copy the images to app's local storage
    final List<String> imageUrls = [];
    final appDir = await getApplicationDocumentsDirectory();
    final patientDir =
        Directory('${appDir.path}/patient_records/${record.patientId}');
    if (!await patientDir.exists()) {
      await patientDir.create(recursive: true);
    }

    for (final imagePath in imagePaths) {
      final fileName = '${record.id}_${path.basename(imagePath)}';
      final targetPath = '${patientDir.path}/$fileName';
      await File(imagePath).copy(targetPath);
      imageUrls.add(targetPath);
    }

    // Create a new record with the image URLs
    final newRecord = PatientRecord(
      id: record.id,
      patientId: record.patientId,
      title: record.title,
      uploadDate: record.uploadDate,
      uploadedBy: record.uploadedBy,
      imageUrls: imageUrls,
      recordType: record.recordType,
    );

    // Store in memory
    _records[record.patientId] ??= [];
    _records[record.patientId]!.add(newRecord);

    return newRecord;
  }

  @override
  Future<void> deleteRecord(String recordId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // In a real app, you would:
    // 1. Delete images from cloud storage
    // 2. Delete the record from the database

    // For demo, find and remove the record
    for (final records in _records.values) {
      records.removeWhere((record) => record.id == recordId);
    }
  }

  @override
  Future<void> deleteImage(String recordId, String imageUrl) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // In a real app, you would:
    // 1. Delete the image from cloud storage
    // 2. Update the record in the database

    // For demo, find the record and remove the image URL
    for (final records in _records.values) {
      final record = records.firstWhere(
        (record) => record.id == recordId,
        orElse: () => throw Exception('Record not found'),
      );

      final updatedRecord = PatientRecord(
        id: record.id,
        patientId: record.patientId,
        title: record.title,
        uploadDate: record.uploadDate,
        uploadedBy: record.uploadedBy,
        imageUrls: record.imageUrls.where((url) => url != imageUrl).toList(),
        recordType: record.recordType,
      );

      final index = records.indexOf(record);
      records[index] = updatedRecord;
    }
  }
}
