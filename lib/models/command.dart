class Command {
  final String id;
  final String? runId;
  final String commandType;
  final List<dynamic> waypoints;
  final DateTime createdAt;

  Command({
    required this.id,
    this.runId,
    required this.commandType,
    required this.waypoints,
    required this.createdAt,
  });

  factory Command.fromJson(Map<String, dynamic> json) {
    return Command(
      id: json['id'] as String,
      runId: json['run_id'] as String?,
      commandType: json['command_type'] as String,
      waypoints: json['waypoints'] as List<dynamic>? ?? [],
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
