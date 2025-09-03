import 'package:equatable/equatable.dart';

class MedicalHistoryModel extends Equatable {
  final String patientId;
  final String currentSymptoms;
  final String medicalConditions;
  final String pastDiseases;
  final String allergies;
  final String medications;
  final String surgicalHistory;
  final DateTime lastUpdated;
  final String updatedBy; // TMO or Supervisor ID

  const MedicalHistoryModel({
    required this.patientId,
    required this.currentSymptoms,
    required this.medicalConditions,
    required this.pastDiseases,
    required this.allergies,
    required this.medications,
    required this.surgicalHistory,
    required this.lastUpdated,
    required this.updatedBy,
  });

  factory MedicalHistoryModel.fromJson(Map<String, dynamic> json) {
    return MedicalHistoryModel(
      patientId: json['patientId'] as String,
      currentSymptoms: json['currentSymptoms'] as String,
      medicalConditions: json['medicalConditions'] as String,
      pastDiseases: json['pastDiseases'] as String,
      allergies: json['allergies'] as String,
      medications: json['medications'] as String,
      surgicalHistory: json['surgicalHistory'] as String,
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      updatedBy: json['updatedBy'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patientId': patientId,
      'currentSymptoms': currentSymptoms,
      'medicalConditions': medicalConditions,
      'pastDiseases': pastDiseases,
      'allergies': allergies,
      'medications': medications,
      'surgicalHistory': surgicalHistory,
      'lastUpdated': lastUpdated.toIso8601String(),
      'updatedBy': updatedBy,
    };
  }

  MedicalHistoryModel copyWith({
    String? patientId,
    String? currentSymptoms,
    String? medicalConditions,
    String? pastDiseases,
    String? allergies,
    String? medications,
    String? surgicalHistory,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return MedicalHistoryModel(
      patientId: patientId ?? this.patientId,
      currentSymptoms: currentSymptoms ?? this.currentSymptoms,
      medicalConditions: medicalConditions ?? this.medicalConditions,
      pastDiseases: pastDiseases ?? this.pastDiseases,
      allergies: allergies ?? this.allergies,
      medications: medications ?? this.medications,
      surgicalHistory: surgicalHistory ?? this.surgicalHistory,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  @override
  List<Object?> get props => [
        patientId,
        currentSymptoms,
        medicalConditions,
        pastDiseases,
        allergies,
        medications,
        surgicalHistory,
        lastUpdated,
        updatedBy,
      ];
}
