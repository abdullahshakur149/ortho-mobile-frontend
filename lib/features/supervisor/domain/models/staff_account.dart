import 'package:equatable/equatable.dart';

enum StaffRole {
  tmo,
  doctor,
  receptionist,
}

enum StaffStatus {
  active,
  inactive,
  suspended,
}

class StaffAccount extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final StaffRole role;
  final StaffStatus status;
  final DateTime joinDate;
  final DateTime? lastActive;
  final List<StaffActivity> activities;
  final String? department;
  final String? specialization;
  final String? licenseNumber;

  const StaffAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.status,
    required this.joinDate,
    this.lastActive,
    this.activities = const [],
    this.department,
    this.specialization,
    this.licenseNumber,
  });

  StaffAccount copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    StaffRole? role,
    StaffStatus? status,
    DateTime? joinDate,
    DateTime? lastActive,
    List<StaffActivity>? activities,
    String? department,
    String? specialization,
    String? licenseNumber,
  }) {
    return StaffAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      status: status ?? this.status,
      joinDate: joinDate ?? this.joinDate,
      lastActive: lastActive ?? this.lastActive,
      activities: activities ?? this.activities,
      department: department ?? this.department,
      specialization: specialization ?? this.specialization,
      licenseNumber: licenseNumber ?? this.licenseNumber,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'role': role.toString(),
      'status': status.toString(),
      'joinDate': joinDate.toIso8601String(),
      'lastActive': lastActive?.toIso8601String(),
      'activities': activities.map((activity) => activity.toJson()).toList(),
      'department': department,
      'specialization': specialization,
      'licenseNumber': licenseNumber,
    };
  }

  factory StaffAccount.fromJson(Map<String, dynamic> json) {
    return StaffAccount(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phoneNumber: json['phoneNumber'] as String,
      role: StaffRole.values.firstWhere(
        (e) => e.toString() == json['role'],
      ),
      status: StaffStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
      ),
      joinDate: DateTime.parse(json['joinDate'] as String),
      lastActive: json['lastActive'] != null
          ? DateTime.parse(json['lastActive'] as String)
          : null,
      activities: (json['activities'] as List<dynamic>)
          .map((e) => StaffActivity.fromJson(e as Map<String, dynamic>))
          .toList(),
      department: json['department'] as String?,
      specialization: json['specialization'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phoneNumber,
        role,
        status,
        joinDate,
        lastActive,
        activities,
        department,
        specialization,
        licenseNumber,
      ];
}

class StaffActivity extends Equatable {
  final String id;
  final String description;
  final DateTime timestamp;
  final String activityType;
  final String? patientId;
  final String? treatmentId;

  const StaffActivity({
    required this.id,
    required this.description,
    required this.timestamp,
    required this.activityType,
    this.patientId,
    this.treatmentId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'activityType': activityType,
      'patientId': patientId,
      'treatmentId': treatmentId,
    };
  }

  factory StaffActivity.fromJson(Map<String, dynamic> json) {
    return StaffActivity(
      id: json['id'] as String,
      description: json['description'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      activityType: json['activityType'] as String,
      patientId: json['patientId'] as String?,
      treatmentId: json['treatmentId'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        description,
        timestamp,
        activityType,
        patientId,
        treatmentId,
      ];
}
