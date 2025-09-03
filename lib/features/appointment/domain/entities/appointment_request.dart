class AppointmentRequest {
  final String id;
  final String patientId;
  final DateTime requestedDate;
  final String requestedTime;
  final String reason;
  final String status;
  final DateTime requestedAt;

  AppointmentRequest({
    required this.id,
    required this.patientId,
    required this.requestedDate,
    required this.requestedTime,
    required this.reason,
    required this.status,
    required this.requestedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'requestedDate': requestedDate.toIso8601String(),
      'requestedTime': requestedTime,
      'reason': reason,
      'status': status,
      'requestedAt': requestedAt.toIso8601String(),
    };
  }

  factory AppointmentRequest.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic dateValue) {
      if (dateValue is DateTime) {
        return dateValue;
      } else if (dateValue is String) {
        return DateTime.tryParse(dateValue) ?? DateTime.now();
      } else {
        return DateTime.now();
      }
    }

    return AppointmentRequest(
      id: json['id'] as String? ?? '',
      patientId: json['patientId'] as String? ?? '',
      requestedDate: parseDate(json['requestedDate']),
      requestedTime: json['requestedTime'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      status: json['status'] as String? ?? '',
      requestedAt: parseDate(json['requestedAt']),
    );
  }
}
