import 'package:equatable/equatable.dart';

enum TMOStatus {
  assigned,
  free,
  offDuty,
  onCall,
}

class TmoModel extends Equatable {
  final String tmoId;
  final TMOStatus status;
  final String? assignedPatientId;
  final String? assignedPatientName;
  final bool isAssigned;

  const TmoModel({
    required this.tmoId,
    required this.status,
    this.assignedPatientId,
    this.assignedPatientName,
    this.isAssigned = false,
  });

  factory TmoModel.fromJson(Map<String, dynamic> json) {
    return TmoModel(
      tmoId: json['tmoId'] as String,
      status: TMOStatus.values.firstWhere(
        (e) => e.toString() == 'TMOStatus.${json['status']}',
        orElse: () => TMOStatus.free,
      ),
      assignedPatientId: json['assignedPatientId'] as String?,
      assignedPatientName: json['assignedPatientName'] as String?,
      isAssigned: json['isAssigned'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tmoId': tmoId,
      'status': status.toString().split('.').last,
      'assignedPatientId': assignedPatientId,
      'assignedPatientName': assignedPatientName,
      'isAssigned': isAssigned,
    };
  }

  TmoModel copyWith({
    String? userId,
    String? medicalDegree,
    List<String>? certifications,
    String? licenseNumber,
    TMOStatus? status,
    String? assignedPatientId,
    String? assignedPatientName,
    bool? isAssigned,
  }) {
    return TmoModel(
      tmoId: userId ?? this.tmoId,
      status: status ?? this.status,
      assignedPatientId: assignedPatientId ?? this.assignedPatientId,
      assignedPatientName: assignedPatientName ?? this.assignedPatientName,
      isAssigned: isAssigned ?? this.isAssigned,
    );
  }

  @override
  List<Object?> get props => [
        tmoId,
        status,
        assignedPatientId,
        assignedPatientName,
        isAssigned,
      ];
}
