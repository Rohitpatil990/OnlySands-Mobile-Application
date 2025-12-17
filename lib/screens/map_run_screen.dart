import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../providers/run_provider.dart';
import '../services/supabase_service.dart';

class MapRunScreen extends StatefulWidget {
  final int initialDivisions;
  final double? initialALat;
  final double? initialALng;
  final double? initialBLat;
  final double? initialBLng;
  final String piIp;

  const MapRunScreen({
    super.key,
    this.initialDivisions = 3,
    this.initialALat,
    this.initialALng,
    this.initialBLat,
    this.initialBLng,
    this.piIp = '',
  });

  @override
  State<MapRunScreen> createState() => _MapRunScreenState();
}

class _MapRunScreenState extends State<MapRunScreen> {
  LatLng? pointA;
  LatLng? pointB;
  List<LatLng> divisionPoints = [];
  int divisions = 3;
  bool _loadingLocation = false;
  String _distanceText = '';
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    divisions = widget.initialDivisions;

    // Use passed coordinates if available
    if (widget.initialALat != null && widget.initialALng != null) {
      pointA = LatLng(widget.initialALat!, widget.initialALng!);
      if (widget.initialBLat != null && widget.initialBLng != null) {
        pointB = LatLng(widget.initialBLat!, widget.initialBLng!);
        _calculateDivisions();
      }
      // Center map on A with delay for map readiness
      Future.delayed(const Duration(milliseconds: 300), () {
        _mapController.move(pointA!, 16);
      });
    } else {
      // Logic to get current location if A is not provided
      _getBotGpsLocation();
    }
  }

  Future<void> _getBotGpsLocation() async {
    setState(() => _loadingLocation = true);

    try {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      debugPrint('Current permission: $permission');

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        debugPrint('Permission requested: $permission');
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        debugPrint('Location permission denied');
        if (mounted) {
          setState(() {
            pointA = const LatLng(13.0827, 80.2707); // Chennai fallback
            _loadingLocation = false;
          });
          Future.delayed(const Duration(milliseconds: 300), () {
            _mapController.move(pointA!, 16);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Location permission denied. Using default.')),
          );
        }
        return;
      }

      // Get current position with extended timeout
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: const Duration(seconds: 15),
      );

      debugPrint('Got GPS location: ${pos.latitude}, ${pos.longitude}');

      if (mounted) {
        setState(() {
          pointA = LatLng(pos.latitude, pos.longitude);
          _loadingLocation = false;
        });
        Future.delayed(const Duration(milliseconds: 300), () {
          _mapController.move(pointA!, 16);
        });
      }
    } catch (e) {
      debugPrint('GPS error: $e');
      // Fallback to Chennai
      if (mounted) {
        setState(() {
          pointA = const LatLng(13.0827, 80.2707);
          _loadingLocation = false;
        });
        Future.delayed(const Duration(milliseconds: 300), () {
          _mapController.move(pointA!, 16);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Using Chennai location (GPS failed: $e)')),
        );
      }
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _onMapTap(LatLng tapped) {
    if (pointA == null) return;
    if (pointB == null) {
      setState(() {
        pointB = tapped;
        _calculateDivisions();
      });
      // Show divisions dialog after point B is selected
      Future.delayed(const Duration(milliseconds: 300), () {
        _showDivisionsSelectionDialog();
      });
    } else {
      setState(() {
        pointB = tapped;
        _calculateDivisions();
      });
    }
  }

  void _showDivisionsSelectionDialog() {
    int tempDivisions = divisions;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Select Number of Segments'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Choose how many segments you want\n(total images will be n+1)',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),
            StatefulBuilder(
              builder: (context, setStateDialog) => Column(
                children: [
                  Text('Segments: $tempDivisions',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: tempDivisions > 1
                            ? () {
                                setStateDialog(() => tempDivisions--);
                              }
                            : null,
                        child: const Icon(Icons.remove),
                      ),
                      ...List.generate(
                        4,
                        (i) {
                          final num = i + 1;
                          return OutlinedButton(
                            onPressed: () {
                              setStateDialog(() => tempDivisions = num);
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: tempDivisions == num
                                  ? Colors.blue
                                  : Colors.transparent,
                            ),
                            child: Text('$num',
                                style: TextStyle(
                                  color: tempDivisions == num
                                      ? Colors.white
                                      : Colors.blue,
                                )),
                          );
                        },
                      ),
                      ElevatedButton(
                        onPressed: tempDivisions < 4
                            ? () {
                                setStateDialog(() => tempDivisions++);
                              }
                            : null,
                        child: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Total images: ${tempDivisions + 1} (start + ${tempDivisions - 1} intermediates + end)',
                    style: TextStyle(fontSize: 11, color: Colors.teal[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => divisions = tempDivisions);
              Navigator.pop(context);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _calculateDivisions() {
    divisionPoints.clear();
    if (pointA == null || pointB == null) {
      _distanceText = '';
      return;
    }

    try {
      const distance = Distance();
      final totalDistance = distance.as(LengthUnit.Meter, pointA!, pointB!);

      if (divisions <= 0) {
        _distanceText = 'Invalid divisions';
        return;
      }

      final distancePerDivision = totalDistance / divisions;

      for (int i = 1; i < divisions; i++) {
        final fraction = i / divisions;
        final lat =
            pointA!.latitude + (pointB!.latitude - pointA!.latitude) * fraction;
        final lng = pointA!.longitude +
            (pointB!.longitude - pointA!.longitude) * fraction;
        divisionPoints.add(LatLng(lat, lng));
      }

      _distanceText =
          'Total: ${(totalDistance / 1000).toStringAsFixed(2)} km | Per Segment: ${(distancePerDivision / 1000).toStringAsFixed(3)} km';
    } catch (e) {
      debugPrint('Division calculation error: $e');
      _distanceText = 'Distance: Error calculating';
    }
  }

  Future<void> _startRunDirectly() async {
    if (pointA == null || pointB == null) return;

    final runProvider = Provider.of<RunProvider>(context, listen: false);
    setState(() => _loadingLocation = true);

    try {
      // 1. Start Run in Provider (creates DB record)
      await runProvider.startRun(divisions);

      // Trigger 'approve' table high -> 1
      await SupabaseService.instance.triggerApproveHigh();

      runProvider.setRunLocation(
        aLat: pointA!.latitude,
        aLng: pointA!.longitude,
        bLat: pointB!.latitude,
        bLng: pointB!.longitude,
      );

      final runId = runProvider.currentRun?.id;
      if (runId == null) throw Exception('Failed to create run');

      // 2. Construct Nodes (Start + Intermediates + End)
      final allPoints = [pointA!, ...divisionPoints, pointB!];
      final nodesPayload = allPoints
          .asMap()
          .entries
          .map((e) => {
                'index': e.key,
                'lat': e.value.latitude,
                'lng': e.value.longitude,
              })
          .toList();

      final payload = {
        'run_id': runId,
        'nodes': nodesPayload,
        'expected': allPoints.length,
      };

      // 3. Send to Pi
      if (widget.piIp.isNotEmpty && widget.piIp != '<PI_IP_HERE>') {
        final piUrl = Uri.parse('http://${widget.piIp}:5000/start_run');
        final resp = await http
            .post(
              piUrl,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            )
            .timeout(const Duration(seconds: 5));

        if (resp.statusCode >= 300) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Pi Error: ${resp.statusCode}')),
          );
        }
      }

      // 4. Navigate to Live Screen (Remove until home, then push Live)
      Navigator.of(context).popUntil((route) => route.isFirst);
      Navigator.pushNamed(context, '/run_live');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Start failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  void _applyAndReturn() {
    final res = <String, double>{};
    if (pointA != null) {
      res['aLat'] = pointA!.latitude;
      res['aLng'] = pointA!.longitude;
    }
    if (pointB != null) {
      res['bLat'] = pointB!.latitude;
      res['bLng'] = pointB!.longitude;
    }
    Navigator.of(context).pop(res);
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];
    if (pointA != null) {
      markers.add(Marker(
          point: pointA!,
          width: 40,
          height: 40,
          child: const Icon(Icons.location_on, color: Colors.green, size: 40)));
    }
    if (pointB != null) {
      markers.add(Marker(
          point: pointB!,
          width: 40,
          height: 40,
          child: const Icon(Icons.location_on, color: Colors.red, size: 40)));
    }
    for (var dp in divisionPoints) {
      markers.add(Marker(
          point: dp,
          width: 16,
          height: 16,
          child: const Icon(Icons.circle, color: Colors.blue, size: 10)));
    }

    final polylines = <Polyline>[];
    if (pointA != null && pointB != null) {
      polylines.add(Polyline(
          points: [pointA!, pointB!], strokeWidth: 3.0, color: Colors.purple));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Route A → B'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed:
                (pointA != null && pointB != null) ? _applyAndReturn : null,
            tooltip: 'Apply and return',
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loadingLocation
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Getting your location...')
                      ],
                    ),
                  )
                : Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: pointA ?? const LatLng(19.07, 72.87),
                          initialZoom: 16,
                          interactionOptions: const InteractionOptions(
                            flags: InteractiveFlag.all,
                          ),
                          onTap: (tapPos, point) => _onMapTap(point),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.onlysands.mobile',
                          ),
                          MarkerLayer(markers: markers),
                          PolylineLayer(polylines: polylines),
                        ],
                      ),
                      // Zoom controls
                      Positioned(
                        right: 16,
                        bottom: 16,
                        child: Column(
                          children: [
                            FloatingActionButton(
                              heroTag: 'zoom_in',
                              mini: true,
                              onPressed: () {
                                _mapController.move(
                                  _mapController.camera.center,
                                  _mapController.camera.zoom + 1,
                                );
                              },
                              child: const Icon(Icons.add),
                            ),
                            const SizedBox(height: 8),
                            FloatingActionButton(
                              heroTag: 'zoom_out',
                              mini: true,
                              onPressed: () {
                                _mapController.move(
                                  _mapController.camera.center,
                                  _mapController.camera.zoom - 1,
                                );
                              },
                              child: const Icon(Icons.remove),
                            ),
                            const SizedBox(height: 8),
                            FloatingActionButton(
                              heroTag: 'center_location',
                              mini: true,
                              backgroundColor: Colors.green,
                              onPressed: () {
                                if (pointA != null) {
                                  _mapController.move(pointA!, 16);
                                }
                              },
                              child: const Icon(Icons.my_location,
                                  color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey[100],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (pointA != null && pointB == null)
                  const Text(
                    'Tap on map to select destination (B)',
                    style: TextStyle(color: Colors.blue, fontSize: 13),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'A: ${pointA?.latitude.toStringAsFixed(5) ?? "--"}, ${pointA?.longitude.toStringAsFixed(5) ?? "--"}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'B: ${pointB?.latitude.toStringAsFixed(5) ?? "--"}, ${pointB?.longitude.toStringAsFixed(5) ?? "--"}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_distanceText.isNotEmpty)
                  Text(
                    _distanceText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal[700],
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Segments:', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: divisions,
                      items: [1, 2, 3, 4, 5]
                          .map((d) =>
                              DropdownMenuItem(value: d, child: Text('$d')))
                          .toList(),
                      onChanged: pointB != null
                          ? (v) {
                              setState(() {
                                divisions = v ?? 3;
                                _calculateDivisions();
                              });
                            }
                          : null,
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: (pointA != null && pointB != null)
                          ? _startRunDirectly
                          : null,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Start Run'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                    )
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
