import 'package:orthorec/features/patient/domain/entities/patient.dart'
    as core_patient;
import 'package:orthorec/features/patient/data/models/patient_model.dart';
import 'package:orthorec/features/auth/models/user_model.dart';

class Patient {
  final String id;
  final String name;
  final String email;
  final DateTime dateOfBirth;
  final String fatherName;
  final String phoneNumber;
  final String address;
  final String gender;
  final String? password;
  final String? assignedTMOId;

  Patient({
    required this.id,
    required this.name,
    required this.email,
    required this.dateOfBirth,
    required this.fatherName,
    required this.phoneNumber,
    required this.address,
    required this.gender,
    this.password,
    this.assignedTMOId,
  });

  factory Patient.fromCorePatient(core_patient.Patient patient) {
    return Patient(
      id: patient.user.id,
      name: patient.user.name,
      email: patient.user.email,
      dateOfBirth: patient.patientInfo.dateOfBirth,
      fatherName: patient.patientInfo.fatherName,
      phoneNumber: patient.patientInfo.phoneNumber,
      address: patient.patientInfo.address,
      gender: patient.patientInfo.gender,
      password: patient.user.password,
      assignedTMOId: patient.assignedTMOId,
    );
  }

  core_patient.Patient toCorePatient() {
    return core_patient.Patient(
      user: User(
        id: id,
        name: name,
        email: email,
        phoneNumber: phoneNumber,
        role: 'patient',
        password: password ?? '',
        isActive: true,
      ),
      patientInfo: PatientModel(
        userId: id,
        dateOfBirth: dateOfBirth,
        gender: gender,
        fatherName: fatherName,
        phoneNumber: phoneNumber,
        assignedTMOId: assignedTMOId,
        address: address,
      ),
      assignedTMOId: assignedTMOId,
    );
  }

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
      fatherName: json['fatherName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      address: json['address'] as String,
      gender: json['gender'] as String,
      password: json['password'] as String?,
      assignedTMOId: json['assignedTMOId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'fatherName': fatherName,
      'phoneNumber': phoneNumber,
      'address': address,
      'gender': gender,
      'password': password ?? '',
      'assignedTMOId': assignedTMOId,
    };
  }

  Patient copyWith({
    String? id,
    String? name,
    String? email,
    DateTime? dateOfBirth,
    String? fatherName,
    String? phoneNumber,
    String? address,
    String? gender,
    String? password,
    String? assignedTMOId,
  }) {
    return Patient(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      fatherName: fatherName ?? this.fatherName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      gender: gender ?? this.gender,
      password: password ?? this.password,
      assignedTMOId: assignedTMOId ?? this.assignedTMOId,
    );
  }
}
