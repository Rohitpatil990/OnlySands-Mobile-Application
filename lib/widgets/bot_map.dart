// lib/widgets/bot_map.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class BotMap extends StatefulWidget {
  final List<LatLng> trail;
  final LatLng? botPosition;
  final double? botHeading; // degrees

  const BotMap(
      {required this.trail,
      required this.botPosition,
      this.botHeading,
      super.key});

  @override
  _BotMapState createState() => _BotMapState();
}

class _BotMapState extends State<BotMap> {
  @override
  Widget build(BuildContext context) {
    final center = widget.botPosition ?? const LatLng(19.0760, 72.8777);

    final markers = <Marker>{};
    if (widget.trail.isNotEmpty) {
      markers.add(Marker(
        markerId: const MarkerId('start'),
        position: widget.trail.first,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ));
    }
    if (widget.botPosition != null) {
      // If you want a rotated icon, you need a BitmapDescriptor from asset and rotation applied to marker.
      markers.add(Marker(
        markerId: const MarkerId('bot'),
        position: widget.botPosition!,
        rotation: widget.botHeading ?? 0.0,
        anchor: const Offset(0.5, 0.5),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ));
      markers.add(Marker(
        markerId: const MarkerId('end'),
        position: widget.botPosition!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ));
    }

    return GoogleMap(
      initialCameraPosition: CameraPosition(target: center, zoom: 15),
      markers: markers,
      polylines: {
        if (widget.trail.isNotEmpty)
          Polyline(
            polylineId: const PolylineId('trail'),
            points: widget.trail,
            width: 4,
          )
      },
    );
  }
}
