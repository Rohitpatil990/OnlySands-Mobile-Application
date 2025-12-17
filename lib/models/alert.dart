// lib/models/alert.dart
class Alert {
  final int id;
  final String type;
  final int retVal; // 0 = OK, 1 = TILT
  final int? runId;
  final DateTime createdAt;

  Alert({
    required this.id,
    required this.type,
    required this.retVal,
    this.runId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'] as int,
      type: json['type'] as String? ?? 'unknown',
      retVal: json['ret_val'] as int? ?? 0,
      runId: json['run_id'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  bool get isTilted => retVal == 1;
  bool get isStable => retVal == 0;

  String get title => isTilted ? 'TILT ALERT' : 'STATUS OK';

  String get displayMessage =>
      isTilted ? 'Bot has tilted - Check terrain' : 'Bot is operating normally';
}
