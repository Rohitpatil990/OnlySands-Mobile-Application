import 'package:latlong2/latlong.dart';

class DivisionAnalysis {
  final int divisionNumber; // 0 = start, n = end, 1..n-1 = divisions
  final LatLng location;
  final String imageUrl;
  final String analysisData; // JSON or raw analysis text
  final DateTime timestamp;
  final double distanceCoveredKm;

  DivisionAnalysis({
    required this.divisionNumber,
    required this.location,
    required this.imageUrl,
    required this.analysisData,
    required this.timestamp,
    required this.distanceCoveredKm,
  });

  Map<String, dynamic> toJson() => {
    'division_number': divisionNumber,
    'latitude': location.latitude,
    'longitude': location.longitude,
    'image_url': imageUrl,
    'analysis_data': analysisData,
    'timestamp': timestamp.toIso8601String(),
    'distance_covered_km': distanceCoveredKm,
  };

  factory DivisionAnalysis.fromJson(Map<String, dynamic> json) {
    return DivisionAnalysis(
      divisionNumber: json['division_number'] as int,
      location: LatLng(json['latitude'] as double, json['longitude'] as double),
      imageUrl: json['image_url'] as String,
      analysisData: json['analysis_data'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      distanceCoveredKm: json['distance_covered_km'] as double,
    );
  }
}

class RunAnalysisSession {
  final String runId;
  final LatLng pointA;
  final LatLng pointB;
  final int totalDivisions;
  final double totalDistanceKm;
  final List<DivisionAnalysis> completedDivisions;
  final DateTime startedAt;

  RunAnalysisSession({
    required this.runId,
    required this.pointA,
    required this.pointB,
    required this.totalDivisions,
    required this.totalDistanceKm,
    required this.completedDivisions,
    required this.startedAt,
  });

  Map<String, dynamic> toJson() => {
    'run_id': runId,
    'point_a_lat': pointA.latitude,
    'point_a_lng': pointA.longitude,
    'point_b_lat': pointB.latitude,
    'point_b_lng': pointB.longitude,
    'total_divisions': totalDivisions,
    'total_distance_km': totalDistanceKm,
    'completed_divisions': completedDivisions.map((d) => d.toJson()).toList(),
    'started_at': startedAt.toIso8601String(),
  };

  factory RunAnalysisSession.fromJson(Map<String, dynamic> json) {
    return RunAnalysisSession(
      runId: json['run_id'] as String,
      pointA: LatLng(json['point_a_lat'] as double, json['point_a_lng'] as double),
      pointB: LatLng(json['point_b_lat'] as double, json['point_b_lng'] as double),
      totalDivisions: json['total_divisions'] as int,
      totalDistanceKm: json['total_distance_km'] as double,
      completedDivisions: (json['completed_divisions'] as List)
          .map((d) => DivisionAnalysis.fromJson(d as Map<String, dynamic>))
          .toList(),
      startedAt: DateTime.parse(json['started_at'] as String),
    );
  }
}
