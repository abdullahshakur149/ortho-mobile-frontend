import 'package:equatable/equatable.dart';

enum ReceptionistStatus {
  active,
  onLeave,
  inactive,
}

class Receptionist extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final ReceptionistStatus status;
  final DateTime joinDate;
  final DateTime? lastActive;
  final List<ReceptionistActivity> activities;

  const Receptionist({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.status,
    required this.joinDate,
    this.lastActive,
    this.activities = const [],
  });

  Receptionist copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    ReceptionistStatus? status,
    DateTime? joinDate,
    DateTime? lastActive,
    List<ReceptionistActivity>? activities,
  }) {
    return Receptionist(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      status: status ?? this.status,
      joinDate: joinDate ?? this.joinDate,
      lastActive: lastActive ?? this.lastActive,
      activities: activities ?? this.activities,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'status': status.toString(),
      'joinDate': joinDate.toIso8601String(),
      'lastActive': lastActive?.toIso8601String(),
      'activities': activities.map((activity) => activity.toJson()).toList(),
    };
  }

  factory Receptionist.fromJson(Map<String, dynamic> json) {
    return Receptionist(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phoneNumber: json['phoneNumber'] as String,
      status: ReceptionistStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
      ),
      joinDate: DateTime.parse(json['joinDate'] as String),
      lastActive: json['lastActive'] != null
          ? DateTime.parse(json['lastActive'] as String)
          : null,
      activities: (json['activities'] as List<dynamic>)
          .map((e) => ReceptionistActivity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phoneNumber,
        status,
        joinDate,
        lastActive,
        activities,
      ];
}

class ReceptionistActivity extends Equatable {
  final String id;
  final String description;
  final DateTime timestamp;
  final String patientId;
  final String activityType;

  const ReceptionistActivity({
    required this.id,
    required this.description,
    required this.timestamp,
    required this.patientId,
    required this.activityType,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'patientId': patientId,
      'activityType': activityType,
    };
  }

  factory ReceptionistActivity.fromJson(Map<String, dynamic> json) {
    return ReceptionistActivity(
      id: json['id'] as String,
      description: json['description'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      patientId: json['patientId'] as String,
      activityType: json['activityType'] as String,
    );
  }

  @override
  List<Object?> get props =>
      [id, description, timestamp, patientId, activityType];
}
