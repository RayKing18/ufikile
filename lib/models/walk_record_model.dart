/// Enum representing the state of a safety walk session.
enum WalkStatus {
  active,
  completed,
  canceled,
  timedOut,
  panicTriggered;

  String toMapValue() => name;

  static WalkStatus fromMapValue(String value) {
    return WalkStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => WalkStatus.completed,
    );
  }
}

/// Represents a walk/commute session log.
class WalkRecord {
  final String id;
  final String destination;
  final DateTime startTime;
  final int expectedDurationMinutes;
  final DateTime? actualEndTime;
  final WalkStatus status;
  final String? startAddress;
  final String? endAddress;
  final double? startLatitude;
  final double? startLongitude;

  const WalkRecord({
    required this.id,
    required this.destination,
    required this.startTime,
    required this.expectedDurationMinutes,
    this.actualEndTime,
    required this.status,
    this.startAddress,
    this.endAddress,
    this.startLatitude,
    this.startLongitude,
  });

  /// Calculates scheduled end time based on start time + expected duration
  DateTime get scheduledEndTime =>
      startTime.add(Duration(minutes: expectedDurationMinutes));

  /// Checks whether the walk timer has expired
  bool get isExpired => DateTime.now().isAfter(scheduledEndTime);

  /// Returns remaining duration or Duration.zero if expired
  Duration get remainingTime {
    final now = DateTime.now();
    if (now.isAfter(scheduledEndTime)) return Duration.zero;
    return scheduledEndTime.difference(now);
  }

  /// Creates a copy with updated fields
  WalkRecord copyWith({
    String? id,
    String? destination,
    DateTime? startTime,
    int? expectedDurationMinutes,
    DateTime? actualEndTime,
    WalkStatus? status,
    String? startAddress,
    String? endAddress,
    double? startLatitude,
    double? startLongitude,
  }) {
    return WalkRecord(
      id: id ?? this.id,
      destination: destination ?? this.destination,
      startTime: startTime ?? this.startTime,
      expectedDurationMinutes:
          expectedDurationMinutes ?? this.expectedDurationMinutes,
      actualEndTime: actualEndTime ?? this.actualEndTime,
      status: status ?? this.status,
      startAddress: startAddress ?? this.startAddress,
      endAddress: endAddress ?? this.endAddress,
      startLatitude: startLatitude ?? this.startLatitude,
      startLongitude: startLongitude ?? this.startLongitude,
    );
  }

  /// Serializes WalkRecord to JSON Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'destination': destination,
      'startTime': startTime.toIso8601String(),
      'expectedDurationMinutes': expectedDurationMinutes,
      'actualEndTime': actualEndTime?.toIso8601String(),
      'status': status.toMapValue(),
      'startAddress': startAddress,
      'endAddress': endAddress,
      'startLatitude': startLatitude,
      'startLongitude': startLongitude,
    };
  }

  /// Restores WalkRecord from JSON Map
  factory WalkRecord.fromJson(Map<String, dynamic> json) {
    return WalkRecord(
      id: json['id'] as String,
      destination: json['destination'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      expectedDurationMinutes: json['expectedDurationMinutes'] as int,
      actualEndTime: json['actualEndTime'] != null
          ? DateTime.parse(json['actualEndTime'] as String)
          : null,
      status: WalkStatus.fromMapValue(json['status'] as String),
      startAddress: json['startAddress'] as String?,
      endAddress: json['endAddress'] as String?,
      startLatitude: (json['startLatitude'] as num?)?.toDouble(),
      startLongitude: (json['startLongitude'] as num?)?.toDouble(),
    );
  }
}
