import 'package:equatable/equatable.dart';
import 'package:orthorec/features/auth/models/user_model.dart';
import 'package:orthorec/features/tmo/models/tmo_model.dart';

class TMO extends Equatable {
  final User user;
  final TmoModel tmoInfo;
  final TMOStatus status;
  final String? assignedPatientId;
  final String? assignedPatientName;
  final bool isAssigned;

  const TMO({
    required this.user,
    required this.tmoInfo,
    required this.status,
    this.assignedPatientId,
    this.assignedPatientName,
    this.isAssigned = false,
  });

  // Getters for commonly accessed fields
  String get id => user.id;
  String get name => user.name;

  factory TMO.fromUserAndTmoModel(
    User user,
    TmoModel tmoModel, {
    required TMOStatus status,
    String? assignedPatientId,
    String? assignedPatientName,
    bool? isAssigned,
  }) {
    return TMO(
      user: user,
      tmoInfo: tmoModel,
      status: status,
      assignedPatientId: assignedPatientId,
      assignedPatientName: assignedPatientName,
      isAssigned: isAssigned ?? tmoModel.isAssigned,
    );
  }

  factory TMO.fromJson(Map<String, dynamic> json) {
    final user = User.fromJson(json['user'] as Map<String, dynamic>);
    final tmoModel = TmoModel.fromJson(json['tmoInfo'] as Map<String, dynamic>);

    return TMO(
      user: user,
      tmoInfo: tmoModel,
      status: TMOStatus.values.firstWhere(
        (e) => e.toString() == 'TMOStatus.${json['status']}',
        orElse: () => TMOStatus.free,
      ),
      assignedPatientId: json['assignedPatientId'] as String?,
      assignedPatientName: json['assignedPatientName'] as String?,
      isAssigned: json['isAssigned'] as bool? ?? tmoModel.isAssigned,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'tmoInfo': tmoInfo.toJson(),
      'status': status.toString().split('.').last,
      'assignedPatientId': assignedPatientId,
      'assignedPatientName': assignedPatientName,
      'isAssigned': isAssigned,
    };
  }

  TMO copyWith({
    User? user,
    TmoModel? tmoInfo,
    TMOStatus? status,
    String? assignedPatientId,
    String? assignedPatientName,
    bool? isAssigned,
  }) {
    return TMO(
      user: user ?? this.user,
      tmoInfo: tmoInfo ?? this.tmoInfo,
      status: status ?? this.status,
      assignedPatientId: assignedPatientId ?? this.assignedPatientId,
      assignedPatientName: assignedPatientName ?? this.assignedPatientName,
      isAssigned: isAssigned ?? this.isAssigned,
    );
  }

  @override
  List<Object?> get props => [
        user,
        tmoInfo,
        status,
        assignedPatientId,
        assignedPatientName,
        isAssigned,
      ];
}
