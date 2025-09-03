import 'package:equatable/equatable.dart';
import 'package:orthorec/features/auth/models/user_model.dart';
import 'package:orthorec/features/patient/data/models/patient_model.dart';

class Patient extends Equatable {
  final User user;
  final PatientModel patientInfo;
  final String? assignedTMOId;
  final bool isAssigned;

  const Patient({
    required this.user,
    required this.patientInfo,
    this.assignedTMOId,
    this.isAssigned = false,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      user: User.fromJson(json['user']),
      patientInfo: PatientModel.fromJson(json['patientInfo']),
      assignedTMOId: json['assignedTMOId'],
      isAssigned: json['isAssigned'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'patientInfo': patientInfo.toJson(),
      'assignedTMOId': assignedTMOId,
      'isAssigned': isAssigned,
    };
  }

  @override
  List<Object?> get props => [user, patientInfo, assignedTMOId, isAssigned];

  String get id => user.id;
  String get name => user.name;
  String get gender => patientInfo.gender;
  DateTime get dateOfBirth => patientInfo.dateOfBirth;
  String get phoneNumber => patientInfo.phoneNumber;
}
