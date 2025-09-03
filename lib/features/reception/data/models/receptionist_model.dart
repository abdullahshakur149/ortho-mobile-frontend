import 'package:equatable/equatable.dart';

class ReceptionistModel extends Equatable {
  final String userId;
  final String shiftPreference;
  final int yearsOfExperience;

  const ReceptionistModel({
    required this.userId,
    required this.shiftPreference,
    required this.yearsOfExperience,
  });

  factory ReceptionistModel.fromJson(Map<String, dynamic> json) {
    return ReceptionistModel(
      userId: json['userId'] as String,
      shiftPreference: json['shiftPreference'] as String,
      yearsOfExperience: json['yearsOfExperience'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'shiftPreference': shiftPreference,
      'yearsOfExperience': yearsOfExperience,
    };
  }

  ReceptionistModel copyWith({
    String? userId,
    String? shiftPreference,
    int? yearsOfExperience,
  }) {
    return ReceptionistModel(
      userId: userId ?? this.userId,
      shiftPreference: shiftPreference ?? this.shiftPreference,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
    );
  }

  @override
  List<Object?> get props => [userId, shiftPreference, yearsOfExperience];
}
