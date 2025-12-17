import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;

import '../providers/run_provider.dart';
import '../models/run_image.dart';

class RunLiveScreen extends StatefulWidget {
  const RunLiveScreen({super.key});

  @override
  State<RunLiveScreen> createState() => _RunLiveScreenState();
}

class _RunLiveScreenState extends State<RunLiveScreen> {
  final MapController _mapController = MapController();
  bool _autoCenter = true;
  bool _completionShown = false;
  int? _lastAlertId; // Track last shown alert to avoid duplicates

  @override
  void initState() {
    super.initState();
    // Start listening to location updates for the current run
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<RunProvider>(context, listen: false);
      if (provider.currentRun != null) {
        provider.startListening(runId: provider.currentRun!.id);
      }
      _injectDemoData(provider);
    });
  }

  void _injectDemoData(RunProvider provider) {
    if (provider.images.isNotEmpty) return;

    provider.expected = 3;
    final url =
        'https://res.cloudinary.com/dpd4tdsng/image/upload/v1765350893/beach_sand_analysis/odvovvkr6sypwcex9ssq.jpg';

    final images = [
      RunImage(
          id: 'demo_1',
          runId: 'demo_run',
          divisionIndex: 0,
          timestamp: DateTime.now(),
          imageUrl: url,
          d50: 0.45,
          d70: 0.60,
          latitude: 19.0760,
          longitude: 72.8777,
          location: 'Juhu Beach'),
      RunImage(
          id: 'demo_2',
          runId: 'demo_run',
          divisionIndex: 1,
          timestamp: DateTime.now(),
          imageUrl: url,
          d50: 0.42,
          d70: 0.58,
          latitude: 19.0762,
          longitude: 72.8779,
          location: 'Juhu Beach Center'),
      RunImage(
          id: 'demo_3',
          runId: 'demo_run',
          divisionIndex: 2,
          timestamp: DateTime.now(),
          imageUrl: url,
          d50: 0.48,
          d70: 0.65,
          latitude: 19.0764,
          longitude: 72.8781,
          location: 'Juhu Beach North'),
    ];

    for (var img in images) {
      provider.addImage(img);
    }
  }

  @override
  void dispose() {
    // Stop listening is handled by provider.disposeRun() usually,
    // but if we just pop, we should ensure we stop listening if needed.
    // However, the Abort button calls disposeRun.
    _mapController.dispose();
    super.dispose();
  }

  String _labelForIndex(int i, int last) {
    if (i == 0) return 'A';
    if (i == last) return 'B';
    return '$i';
  }

  // ... _captureAndUploadImage method remains unchanged ...

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Run — Live')),
      body: Consumer<RunProvider>(
        builder: (context, runProvider, child) {
          final expected = runProvider.expected;
          final images = runProvider.images;
          final lastIndex = expected - 1;

          // Check completion
          if (runProvider.isComplete && !_completionShown) {
            _completionShown = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Success'),
                  content: const Text('Location Reached Successfully'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('OK'))
                  ],
                ),
              );
            });
          }

          // Check for new tilt alerts
          if (runProvider.latestAlert != null &&
              runProvider.latestAlert!.id != _lastAlertId) {
            _lastAlertId = runProvider.latestAlert!.id;
            final alert = runProvider.latestAlert!;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (ctx) => AlertDialog(
                  backgroundColor: alert.isTilted
                      ? Colors.red.shade50
                      : Colors.green.shade50,
                  title: Row(
                    children: [
                      Icon(
                        alert.isTilted
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle,
                        color: alert.isTilted ? Colors.red : Colors.green,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          alert.title,
                          style: TextStyle(
                            color: alert.isTilted
                                ? Colors.red.shade900
                                : Colors.green.shade900,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  content: Text(
                    alert.displayMessage,
                    style: TextStyle(
                      fontSize: 16,
                      color: alert.isTilted
                          ? Colors.red.shade700
                          : Colors.green.shade700,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            });
          }

          // Map Data Preparation
          final pointA = runProvider.pointA;
          final pointB = runProvider.pointB;
          final botLoc = runProvider.currentBotLocationCompat;

          final markers = <Marker>[];
          // A
          if (pointA != null) {
            markers.add(Marker(
              point: ll.LatLng(pointA.latitude, pointA.longitude),
              width: 40,
              height: 40,
              child:
                  const Icon(Icons.location_on, color: Colors.green, size: 40),
            ));
          }
          // B
          if (pointB != null) {
            markers.add(Marker(
              point: ll.LatLng(pointB.latitude, pointB.longitude),
              width: 40,
              height: 40,
              child: const Icon(Icons.flag, color: Colors.red, size: 40),
            ));
          }
          // Captured Images Markers
          for (var img in images) {
            if (img.latitude != null &&
                img.longitude != null &&
                img.latitude != 0 &&
                img.longitude != 0) {
              markers.add(Marker(
                point: ll.LatLng(img.latitude!, img.longitude!),
                width: 32,
                height: 32,
                child: Tooltip(
                  message:
                      'Node ${img.divisionIndex}\nD50: ${img.d50?.toStringAsFixed(2)}\nD70: ${img.d70?.toStringAsFixed(2)}',
                  triggerMode: TooltipTriggerMode.tap,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.black, size: 16),
                  ),
                ),
              ));
            }
          }
          // Bot
          if (botLoc != null) {
            final botPos = ll.LatLng(botLoc.latitude, botLoc.longitude);
            markers.add(Marker(
              point: botPos,
              width: 30,
              height: 30,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 4)
                  ],
                ),
                child:
                    const Icon(Icons.navigation, color: Colors.white, size: 16),
              ),
            ));

            if (_autoCenter) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _mapController.move(botPos, _mapController.camera.zoom);
              });
            }
          }

          final trail = runProvider.botTrail
              .map((p) => ll.LatLng(p.latitude, p.longitude))
              .toList();
          final polylines = <Polyline>[
            Polyline(points: trail, strokeWidth: 4.0, color: Colors.blue),
            if (pointA != null && pointB != null)
              Polyline(
                points: [
                  ll.LatLng(pointA.latitude, pointA.longitude),
                  ll.LatLng(pointB.latitude, pointB.longitude)
                ],
                strokeWidth: 2.0,
                color: Colors.grey.withOpacity(0.5),
                isDotted: true,
              ),
          ];

          return Column(
            children: [
              // 1. LIVE MAP SECTION (32% Height)
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.32,
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: pointA != null
                            ? ll.LatLng(pointA.latitude, pointA.longitude)
                            : const ll.LatLng(19.0, 72.0),
                        initialZoom: 16,
                      ),
                      children: [
                        TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
                        PolylineLayer(polylines: polylines),
                        MarkerLayer(markers: markers),
                      ],
                    ),
                    // Zoom Controls
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Column(
                        children: [
                          FloatingActionButton.small(
                            heroTag: 'zoom_in',
                            backgroundColor: Colors.white,
                            onPressed: () {
                              final z = _mapController.camera.zoom;
                              _mapController.move(
                                  _mapController.camera.center, z + 1);
                            },
                            child: const Icon(Icons.add, color: Colors.black87),
                          ),
                          const SizedBox(height: 8),
                          FloatingActionButton.small(
                            heroTag: 'zoom_out',
                            backgroundColor: Colors.white,
                            onPressed: () {
                              final z = _mapController.camera.zoom;
                              _mapController.move(
                                  _mapController.camera.center, z - 1);
                            },
                            child:
                                const Icon(Icons.remove, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                    // Auto Center
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: FloatingActionButton.small(
                        heroTag: 'auto_center',
                        backgroundColor:
                            _autoCenter ? Colors.blue : Colors.white,
                        child: Icon(Icons.my_location,
                            color: _autoCenter ? Colors.white : Colors.black54),
                        onPressed: () =>
                            setState(() => _autoCenter = !_autoCenter),
                      ),
                    ),
                  ],
                ),
              ),

              // TILT ALERT BANNER
              if (runProvider.latestAlert != null)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  color: runProvider.latestAlert!.isTilted
                      ? Colors.red.shade100
                      : Colors.green.shade100,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        runProvider.latestAlert!.isTilted
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle,
                        color: runProvider.latestAlert!.isTilted
                            ? Colors.red.shade700
                            : Colors.green.shade700,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              runProvider.latestAlert!.isTilted
                                  ? 'TILT DETECTED'
                                  : 'BOT STABLE',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: runProvider.latestAlert!.isTilted
                                    ? Colors.red.shade900
                                    : Colors.green.shade900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              runProvider.latestAlert!.isTilted
                                  ? 'The bot has tilted. Please check the terrain.'
                                  : 'Bot is operating normally.',
                              style: TextStyle(
                                fontSize: 13,
                                color: runProvider.latestAlert!.isTilted
                                    ? Colors.red.shade700
                                    : Colors.green.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              const Divider(height: 1),

              // 2. STATUS & CONTENT (Remaining Height)
              Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12.0, vertical: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(
                                  'Captured ${images.length} / $expected',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold))),
                          if (runProvider.currentRun != null)
                            Text(
                                runProvider.currentRun!.id
                                    .split('T')
                                    .first
                                    .replaceAll('run_', ''),
                                style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),

// Thumbnails horizontal (Reduced Height 110)
                    SizedBox(
                      height: 110,
                      child: images.isEmpty
                          ? Center(
                              child: Text(
                                'Waiting for samples...',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            )
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: images.length,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              itemBuilder: (context, i) {
                                final img = images[i];

                                return Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: Column(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          // Handle tap if needed, e.g. open full screen
                                        },
                                        child: Container(
                                          width: 80, // Reduced width
                                          height: 60, // Reduced height
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            color: Colors.grey[200],
                                            border: Border.all(
                                                color: Colors.grey[300]!),
                                          ),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: CachedNetworkImage(
                                              imageUrl: img.imageUrl ?? '',
                                              fit: BoxFit.cover,
                                              memCacheWidth: 200,
                                              placeholder: (_, __) => const Center(
                                                  child:
                                                      CircularProgressIndicator(
                                                          strokeWidth: 2)),
                                              errorWidget: (_, __, ___) =>
                                                  const Icon(Icons.broken_image,
                                                      size: 20),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _labelForIndex(
                                            img.divisionIndex, lastIndex),
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${(img.d50 ?? 0).toStringAsFixed(1)}/${(img.d70 ?? 0).toStringAsFixed(1)}',
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),

                    const SizedBox(height: 8),

                    const Spacer(),

                    // Footer actions
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Data received successfully'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                                Navigator.pushNamed(context, '/run_results');
                              },
                              icon: const Icon(Icons.show_chart),
                              label: const Text('View Results'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: () {
                              // Abort run: stop listening and go back
                              runProvider.disposeRun();
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.cancel),
                            label: const Text('Abort'),
                            style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
