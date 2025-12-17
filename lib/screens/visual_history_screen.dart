// lib/widgets/visual_history_map_widget.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/run_provider.dart';
import '../models/bot_location.dart';

class VisualHistoryMapWidget extends StatefulWidget {
  final String runId;
  final LatLng? pointA;
  final LatLng? pointB;
  final bool isLiveTracking;

  const VisualHistoryMapWidget({
    super.key,
    required this.runId,
    required this.pointA,
    required this.pointB,
    this.isLiveTracking = false,
  });

  @override
  _VisualHistoryMapWidgetState createState() => _VisualHistoryMapWidgetState();
}

class _VisualHistoryMapWidgetState extends State<VisualHistoryMapWidget> {
  List<LatLng> _trail = [];
  LatLng? _botPosition;
  double? _botHeading;
  GoogleMapController? _mapController;
  bool _subscribed = false;
  static const LatLng _defaultCenter = LatLng(19.0760, 72.8777);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initSubscription());
  }

  // return Future<void> (not void) because this function is async
  Future<void> _initSubscription() async {
    final rp = Provider.of<RunProvider>(context, listen: false);

    _trail = rp.botLocationTrail
        .map((b) => LatLng(b.latitude, b.longitude))
        .toList();
    if (rp.currentBotLocation != null) {
      _botPosition = LatLng(
          rp.currentBotLocation!.latitude, rp.currentBotLocation!.longitude);
      _botHeading = rp.currentBotLocation!.heading != null
          ? double.tryParse(rp.currentBotLocation!.heading!)
          : null;
    }

    if (widget.isLiveTracking && widget.runId.isNotEmpty) {
      try {
        rp.subscribeToBotLocation(
          runId: widget.runId,
          onLocationUpdate: (BotLocation loc) {
            if (!mounted) return;
            setState(() {
              _trail.add(LatLng(loc.latitude, loc.longitude));
              _botPosition = LatLng(loc.latitude, loc.longitude);
              _botHeading =
                  loc.heading != null ? double.tryParse(loc.heading!) : null;
              if (_trail.length > 1000) _trail.removeAt(0);
            });
          },
        );
        _subscribed = true;
        debugPrint('VisualHistoryMapWidget: subscribed to run ${widget.runId}');
      } catch (e) {
        debugPrint('VisualHistoryMapWidget: subscribe failed: $e');
      }
    } else {
      debugPrint(
          'VisualHistoryMapWidget: skipping subscription (runId empty or not live)');
    }

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    if (_subscribed) {
      final rp = Provider.of<RunProvider>(context, listen: false);
      rp.unsubscribeFromBotLocation();
      debugPrint(
          'VisualHistoryMapWidget: unsubscribed from run ${widget.runId}');
    }

    // dispose the map controller so it's considered 'used' and to avoid resource leaks
    _mapController?.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final center =
        _botPosition ?? widget.pointA ?? widget.pointB ?? _defaultCenter;

    final markers = <Marker>{
      if (widget.pointA != null)
        Marker(
            markerId: const MarkerId('pointA'),
            position: widget.pointA!,
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueGreen)),
      if (widget.pointB != null)
        Marker(
            markerId: const MarkerId('pointB'),
            position: widget.pointB!,
            icon:
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed)),
    };

    if (_botPosition != null) {
      markers.add(Marker(
        markerId: const MarkerId('bot'),
        position: _botPosition!,
        rotation: _botHeading ?? 0,
        anchor: const Offset(0.5, 0.5),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ));
    }

    final polygons = <Polygon>{};
    if (widget.pointA != null && widget.pointB != null) {
      final minLat = widget.pointA!.latitude < widget.pointB!.latitude
          ? widget.pointA!.latitude
          : widget.pointB!.latitude;
      final maxLat = widget.pointA!.latitude > widget.pointB!.latitude
          ? widget.pointA!.latitude
          : widget.pointB!.latitude;
      final minLon = widget.pointA!.longitude < widget.pointB!.longitude
          ? widget.pointA!.longitude
          : widget.pointB!.longitude;
      final maxLon = widget.pointA!.longitude > widget.pointB!.longitude
          ? widget.pointA!.longitude
          : widget.pointB!.longitude;
      const buffer = 0.0005;
      polygons.add(Polygon(
        polygonId: const PolygonId('area'),
        points: [
          LatLng(minLat - buffer, minLon - buffer),
          LatLng(minLat - buffer, maxLon + buffer),
          LatLng(maxLat + buffer, maxLon + buffer),
          LatLng(maxLat + buffer, minLon - buffer),
        ],
        fillColor: Colors.green.withOpacity(0.12),
        strokeColor: Colors.green.withOpacity(0.7),
        strokeWidth: 2,
      ));
    }

    final showPlaceholder = widget.pointA == null &&
        widget.pointB == null &&
        _trail.isEmpty &&
        _botPosition == null;

    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: center, zoom: 14),
          markers: markers,
          polylines: {
            if (_trail.isNotEmpty)
              Polyline(
                  polylineId: const PolylineId('trail'),
                  points: _trail,
                  width: 4,
                  color: Colors.blue),
          },
          polygons: polygons,
          myLocationEnabled: false,
          zoomControlsEnabled: false,
          compassEnabled: false,
          onMapCreated: (c) => _mapController = c,
        ),
        if (showPlaceholder)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.04),
              alignment: Alignment.center,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.map_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('Default map — set Point A and Point B to mark area',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class VisualHistoryScreen extends StatelessWidget {
  const VisualHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final runId = args?['runId'] as String? ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Visual History')),
      body: VisualHistoryMapWidget(
        runId: runId,
        pointA: null,
        pointB: null,
      ),
    );
  }
}
