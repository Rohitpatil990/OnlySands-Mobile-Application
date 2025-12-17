class Sample {
  final String id;
  final DateTime timestamp;
  final double avgGrainSize;
  final double d50;
  final double d70;
  final double latitude;
  final double longitude;
  final double altitude;
  final String location;
  final String imageUrl;
  final String? runId;
  final int? nodeIndex;
  final String? zone;

  Sample({
    required this.id,
    required this.timestamp,
    required this.avgGrainSize,
    required this.d50,
    required this.d70,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.imageUrl,
    this.runId,
    this.nodeIndex,
    this.zone,
    required this.location,
  });

  factory Sample.fromJson(Map<String, dynamic> json) {
    return Sample(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      avgGrainSize: (json['avg_grain_size'] as num?)?.toDouble() ?? 0.0,
      d50: (json['d50'] as num?)?.toDouble() ?? 0.0,
      d70: (json['d70'] as num?)?.toDouble() ?? 0.0,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      altitude: (json['altitude'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['image_url'] as String? ?? '',
      runId: json['run_id'] as String?,
      nodeIndex: (json['node_index'] as num?)?.toInt(),
      zone: json['zone'] as String?,
      location: json['location_name'] as String? ?? 'Unknown Location',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'avg_grain_size': avgGrainSize,
      'd50': d50,
      'd70': d70,
      'latitude': latitude,
      'longitude': longitude,
      'altitude': altitude,
      'image_url': imageUrl,
      'run_id': runId,
      'node_index': nodeIndex,
      'zone': zone,
      'location_name': location,
    };
  }

  Sample copyWith({
    String? id,
    DateTime? timestamp,
    double? avgGrainSize,
    double? d50,
    double? d70,
    double? latitude,
    double? longitude,
    double? altitude,
    String? location,
    String? imageUrl,
    String? runId,
    int? nodeIndex,
    String? zone,
  }) {
    return Sample(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      avgGrainSize: avgGrainSize ?? this.avgGrainSize,
      d50: d50 ?? this.d50,
      d70: d70 ?? this.d70,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      altitude: altitude ?? this.altitude,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      runId: runId ?? this.runId,
      nodeIndex: nodeIndex ?? this.nodeIndex,
      zone: zone ?? this.zone,
    );
  }
}
