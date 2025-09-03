class MedicalHistory {
  final String patientId;
  final String currentSymptoms;
  final String medicalConditions;
  final String allergies;
  final String medications;
  final String familyHistory;
  final String lifestyle;

  MedicalHistory({
    required this.patientId,
    required this.currentSymptoms,
    required this.medicalConditions,
    required this.allergies,
    required this.medications,
    required this.familyHistory,
    required this.lifestyle,
  });

  Map<String, dynamic> toJson() {
    return {
      'patientId': patientId,
      'currentSymptoms': currentSymptoms,
      'medicalConditions': medicalConditions,
      'allergies': allergies,
      'medications': medications,
      'familyHistory': familyHistory,
      'lifestyle': lifestyle,
    };
  }

  factory MedicalHistory.fromJson(Map<String, dynamic> json) {
    return MedicalHistory(
      patientId: json['patientId'],
      currentSymptoms: json['currentSymptoms'],
      medicalConditions: json['medicalConditions'],
      allergies: json['allergies'],
      medications: json['medications'],
      familyHistory: json['familyHistory'],
      lifestyle: json['lifestyle'],
    );
  }
}
