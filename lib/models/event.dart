class SensorEvent {
  final int id;
  final String eventType;
  final double? angle;
  final double? impact;
  final DateTime timestamp;

  SensorEvent({
    required this.id,
    required this.eventType,
    this.angle,
    this.impact,
    required this.timestamp,
  });

  factory SensorEvent.fromJson(Map<String, dynamic> json) {
    return SensorEvent(
      id: json['id'] as int,
      eventType: json['event_type'] as String,
      angle: (json['angle'] as num?)?.toDouble(),
      impact: (json['impact'] as num?)?.toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'event_type': eventType,
      'angle': angle,
      'impact': impact,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  String get displayMessage {
    if (eventType == 'tilt') {
      return 'Bot tilted beyond safe angle (${angle?.toStringAsFixed(1)}°)';
    } else if (eventType == 'crash') {
      return 'Crash detected — impact recorded (${impact?.toStringAsFixed(2)}g)';
    }
    return 'Unknown event type';
  }

  String get title {
    if (eventType == 'tilt') {
      return '⚠️ Tilt Warning';
    } else if (eventType == 'crash') {
      return '🚨 Crash Alert';
    }
    return 'Sensor Event';
  }
}
