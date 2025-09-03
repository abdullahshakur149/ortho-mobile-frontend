import 'package:equatable/equatable.dart';

class SupervisorModel extends Equatable {
  final String supervisorId;
  final String department;
  final List<String> managedStaffIds;

  const SupervisorModel({
    required this.supervisorId,
    required this.department,
    required this.managedStaffIds,
  });

  factory SupervisorModel.fromJson(Map<String, dynamic> json) {
    return SupervisorModel(
      supervisorId: json['supervisorId'] as String,
      department: json['department'] as String,
      managedStaffIds:
          (json['managedStaffIds'] as List<dynamic>).cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'supervisorId': supervisorId,
      'department': department,
      'managedStaffIds': managedStaffIds,
    };
  }

  SupervisorModel copyWith({
    String? userId,
    String? department,
    List<String>? managedStaffIds,
  }) {
    return SupervisorModel(
      supervisorId: userId ?? this.supervisorId,
      department: department ?? this.department,
      managedStaffIds: managedStaffIds ?? this.managedStaffIds,
    );
  }

  @override
  List<Object?> get props => [supervisorId, department, managedStaffIds];
}
