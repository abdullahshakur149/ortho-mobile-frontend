class PatientRecord {
  final String id;
  final String patientId;
  final String title;
  final DateTime uploadDate;
  final String uploadedBy;
  final List<String> imageUrls;
  final String
      recordType; // e.g., 'X-Ray', 'MRI', 'CT Scan', 'Prescription', etc.

  PatientRecord({
    required this.id,
    required this.patientId,
    required this.title,
    required this.uploadDate,
    required this.uploadedBy,
    required this.imageUrls,
    required this.recordType,
  });

  factory PatientRecord.fromJson(Map<String, dynamic> json) {
    return PatientRecord(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      title: json['title'] as String,
      uploadDate: DateTime.parse(json['uploadDate'] as String),
      uploadedBy: json['uploadedBy'] as String,
      imageUrls: List<String>.from(json['imageUrls'] as List),
      recordType: json['recordType'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'title': title,
      'uploadDate': uploadDate.toIso8601String(),
      'uploadedBy': uploadedBy,
      'imageUrls': imageUrls,
      'recordType': recordType,
    };
  }
}
