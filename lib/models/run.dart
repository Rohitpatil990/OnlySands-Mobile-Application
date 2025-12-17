class Run {
  final String id;
  final String? userId;
  final int divisions;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final double? avgD50;
  final double? avgD70;

  Run({ required this.id, this.userId, required this.divisions, this.startedAt, this.completedAt, this.avgD50, this.avgD70 });
  factory Run.fromJson(Map<String,dynamic> j) => Run(
    id: j['id'] as String,
    userId: j['user_id'] as String?,
    divisions: (j['divisions'] as num).toInt(),
    startedAt: j['started_at'] != null ? DateTime.parse(j['started_at']) : null,
    completedAt: j['completed_at'] != null ? DateTime.parse(j['completed_at']) : null,
    avgD50: j['avg_d50'] != null ? (j['avg_d50'] as num).toDouble() : null,
    avgD70: j['avg_d70'] != null ? (j['avg_d70'] as num).toDouble() : null,
  );
  Map<String,dynamic> toJson() => { 'id': id, 'user_id': userId, 'divisions': divisions, 'started_at': startedAt?.toIso8601String(), 'completed_at': completedAt?.toIso8601String(), 'avg_d50': avgD50, 'avg_d70': avgD70 };
}
