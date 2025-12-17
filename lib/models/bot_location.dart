// lib/models/bot_location.dart
import 'dart:math' as math;
import 'package:latlong2/latlong.dart';

class BotLocation {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final String? heading;

  BotLocation({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.heading,
  });

  LatLng get position => LatLng(latitude, longitude);

  factory BotLocation.fromJson(Map<String, dynamic> json) {
    final lonValue = json['longitude'] ?? json['long'];
    final latValue = json['lat'];
    final created = json['created_at'];

    final double lat = latValue is String ? double.parse(latValue) : (latValue as num).toDouble();
    final double lon = lonValue is String ? double.parse(lonValue) : (lonValue as num).toDouble();
    final DateTime ts = created != null ? DateTime.parse(created.toString()) : DateTime.now();

    return BotLocation(
      latitude: lat,
      longitude: lon,
      timestamp: ts,
      heading: json['heading']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'lat': latitude,
        'longitude': longitude,
        'created_at': timestamp.toIso8601String(),
        'heading': heading,
      };

  static double calculateHeading(LatLng from, LatLng to) {
    final lat1 = from.latitude * math.pi / 180;
    final lat2 = to.latitude * math.pi / 180;
    final dLng = (to.longitude - from.longitude) * math.pi / 180;

    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);

    var heading = math.atan2(y, x) * 180 / math.pi;
    heading = (heading + 360) % 360;
    return heading;
  }
}
