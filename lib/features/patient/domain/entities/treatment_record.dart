class TreatmentRecord {
  final String id;
  final String patientId;
  final String tmoId;
  final String condition;
  final DateTime startDate;
  final DateTime? endDate;
  final String status; // 'In Progress', 'Completed', 'Discharged'
  final String priority; // 'High', 'Medium', 'Low'
  final List<TreatmentStage> stages;
  final String? dischargeSummary;
  final DateTime? dischargeDate;

  const TreatmentRecord({
    required this.id,
    required this.patientId,
    required this.tmoId,
    required this.condition,
    required this.startDate,
    this.endDate,
    required this.status,
    required this.priority,
    required this.stages,
    this.dischargeSummary,
    this.dischargeDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'tmoId': tmoId,
      'condition': condition,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'status': status,
      'priority': priority,
      'stages': stages.map((stage) => stage.toJson()).toList(),
      'dischargeSummary': dischargeSummary,
      'dischargeDate': dischargeDate?.toIso8601String(),
    };
  }

  factory TreatmentRecord.fromJson(Map<String, dynamic> json) {
    return TreatmentRecord(
      id: json['id'],
      patientId: json['patientId'],
      tmoId: json['tmoId'],
      condition: json['condition'],
      startDate: DateTime.parse(json['startDate']),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      status: json['status'],
      priority: json['priority'],
      stages: (json['stages'] as List)
          .map((stage) => TreatmentStage.fromJson(stage))
          .toList(),
      dischargeSummary: json['dischargeSummary'],
      dischargeDate: json['dischargeDate'] != null
          ? DateTime.parse(json['dischargeDate'])
          : null,
    );
  }
}

class TreatmentStage {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String performedBy;
  final String? notes;
  final List<String> attachments;

  const TreatmentStage({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.performedBy,
    this.notes,
    required this.attachments,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'performedBy': performedBy,
      'notes': notes,
      'attachments': attachments,
    };
  }

  factory TreatmentStage.fromJson(Map<String, dynamic> json) {
    return TreatmentStage(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      date: DateTime.parse(json['date']),
      performedBy: json['performedBy'],
      notes: json['notes'],
      attachments: List<String>.from(json['attachments']),
    );
  }
}
