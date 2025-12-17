class RunImage {
  final String id;
  final String runId;
  final int divisionIndex;
  final DateTime timestamp;
  final String? imageUrl;
  final double? avgGrainSize;
  final double? d50;
  final double? d70;
  final double? latitude;
  final double? longitude;
  final String? location;
  final String? zone;
  final double? altitude;

  RunImage(
      {required this.id,
      required this.runId,
      required this.divisionIndex,
      required this.timestamp,
      this.imageUrl,
      this.avgGrainSize,
      this.d50,
      this.d70,
      this.latitude,
      this.longitude,
      this.location,
      this.zone,
      this.altitude});

  factory RunImage.fromJson(Map<String, dynamic> j) => RunImage(
        id: j['id'] as String,
        runId: j['run_id'] as String,
        divisionIndex: (j['node_index'] as num).toInt(),
        timestamp: DateTime.parse(j['timestamp']),
        imageUrl: j['image_url'] as String?,
        avgGrainSize: j['avg_grain_size'] != null
            ? (j['avg_grain_size'] as num).toDouble()
            : null,
        d50: j['d50'] != null ? (j['d50'] as num).toDouble() : null,
        d70: j['d70'] != null ? (j['d70'] as num).toDouble() : null,
        latitude:
            j['latitude'] != null ? (j['latitude'] as num).toDouble() : null,
        longitude:
            j['longitude'] != null ? (j['longitude'] as num).toDouble() : null,
        altitude:
            j['altitude'] != null ? (j['altitude'] as num).toDouble() : null,
        location: j['location_name'] as String?,
        zone: j['zone'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'run_id': runId,
        'division_index': divisionIndex,
        'timestamp': timestamp.toIso8601String(),
        'image_url': imageUrl,
        'avg_grain_size': avgGrainSize,
        'd50': d50,
        'd70': d70,
        'latitude': latitude,
        'longitude': longitude,
        'altitude': altitude,
        'location_name': location,
        'zone': zone,
      };
}
