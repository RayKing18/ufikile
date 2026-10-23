enum WalkStatus { active, warning, completed, expired, panic }

class WalkRecord {
  final String id;
  final DateTime startTime;
  final Duration plannedDuration;
  final WalkStatus status;
  final String? startLocation;
  final bool alertsSent;

  WalkRecord({
    required this.id,
    required this.startTime,
    required this.plannedDuration,
    required this.status,
    this.startLocation,
    this.alertsSent = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'startTime': startTime.toIso8601String(),
        'plannedDuration': plannedDuration.inSeconds,
        'status': status.name,
        'startLocation': startLocation,
        'alertsSent': alertsSent,
      };

  factory WalkRecord.fromJson(Map<String, dynamic> json) => WalkRecord(
        id: json['id'] as String,
        startTime: DateTime.parse(json['startTime'] as String),
        plannedDuration: Duration(seconds: json['plannedDuration'] as int),
        status: WalkStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => WalkStatus.completed,
        ),
        startLocation: json['startLocation'] as String?,
        alertsSent: json['alertsSent'] as bool? ?? false,
      );
}
