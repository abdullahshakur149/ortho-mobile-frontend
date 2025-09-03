class Appointment {
  final String id;
  final String patientId;
  final String tmoId;
  final DateTime date;
  final String time;
  final String status;
  final String notes;

  Appointment({
    required this.id,
    required this.patientId,
    required this.tmoId,
    required this.date,
    required this.time,
    required this.status,
    required this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'tmoId': tmoId,
      'date': date.toIso8601String(),
      'time': time,
      'status': status,
      'notes': notes,
    };
  }

  factory Appointment.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    if (json['date'] is DateTime) {
      parsedDate = json['date'] as DateTime;
    } else if (json['date'] is String) {
      parsedDate = DateTime.tryParse(json['date'] as String) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now(); // Default if neither DateTime nor String
    }

    // Extract time from the parsedDate
    final String timeString =
        '${parsedDate.hour.toString().padLeft(2, '0')}:${parsedDate.minute.toString().padLeft(2, '0')}';

    return Appointment(
      id: json['id'] as String? ?? '',
      patientId: json['patientId'] as String? ?? '',
      tmoId: json['tmoId'] as String? ?? '',
      date: parsedDate,
      time: timeString, // Use the extracted timeString
      status: json['status'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }
}
