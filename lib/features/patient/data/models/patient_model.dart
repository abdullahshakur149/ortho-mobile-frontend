import 'package:equatable/equatable.dart';

class AssignedTMO {
  final String id;
  final String name;
  final String specialization;

  AssignedTMO({
    required this.id,
    required this.name,
    required this.specialization,
  });

  factory AssignedTMO.fromJson(Map<String, dynamic> json) {
    return AssignedTMO(
      id: json['id'] as String,
      name: json['name'] as String,
      specialization: json['specialization'] as String,
    );
  }
}

class PatientModel extends Equatable {
  final String userId;
  final DateTime dateOfBirth;
  final String gender;
  final String fatherName;
  final String phoneNumber;
  final String address;
  final String? assignedTMOId;
  final AssignedTMO? assignedTMO;

  const PatientModel({
    required this.userId,
    required this.dateOfBirth,
    required this.gender,
    required this.fatherName,
    required this.phoneNumber,
    required this.address,
    this.assignedTMOId,
    this.assignedTMO,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      userId: json['userId'] as String,
      dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
      gender: json['gender'] as String,
      fatherName: json['fatherName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      address: json['address'] as String,
      assignedTMOId: json['assignedTMOId'] as String?,
      assignedTMO: json['assignedTMO'] != null
          ? AssignedTMO.fromJson(json['assignedTMO'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'fatherName': fatherName,
      'phoneNumber': phoneNumber,
      'address': address,
      'assignedTMOId': assignedTMOId,
    };
  }

  PatientModel copyWith({
    String? userId,
    DateTime? dateOfBirth,
    String? gender,
    String? fatherName,
    String? phoneNumber,
    String? address,
    String? assignedTMOId,
    AssignedTMO? assignedTMO,
  }) {
    return PatientModel(
      userId: userId ?? this.userId,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      fatherName: fatherName ?? this.fatherName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      assignedTMOId: assignedTMOId ?? this.assignedTMOId,
      assignedTMO: assignedTMO ?? this.assignedTMO,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        dateOfBirth,
        gender,
        fatherName,
        phoneNumber,
        address,
        assignedTMOId,
        assignedTMO,
      ];
}
