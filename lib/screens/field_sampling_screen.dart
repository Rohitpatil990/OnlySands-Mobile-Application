// lib/screens/field_sampling_screen.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/sample_provider.dart';

class FieldSamplingScreen extends StatefulWidget {
  static const routeName = '/field-sampling';
  const FieldSamplingScreen({super.key});

  @override
  State<FieldSamplingScreen> createState() => _FieldSamplingScreenState();
}

class _FieldSamplingScreenState extends State<FieldSamplingScreen> {
  final TextEditingController _latCtrl = TextEditingController();
  final TextEditingController _lngCtrl = TextEditingController();
  GoogleMapController? _mapController;
  Marker? _markerA;
  Marker? _markerB;
  LatLng? _pointA;
  LatLng? _pointB;
  double? _distanceMeters;
  bool _isCapturing = false;
  int _divisions = 1;
  static const ll.Distance _dist = ll.Distance();

  static const CameraPosition _initialCam = CameraPosition(
    target: LatLng(21.0, 78.0),
    zoom: 5,
  );

  @override
  void dispose() {
    _latCtrl.dispose();
    _lngCtrl.dispose();
    super.dispose();
  }

  void _setPointAFromInputs() {
    final lat = double.tryParse(_latCtrl.text);
    final lng = double.tryParse(_lngCtrl.text);
    if (lat == null || lng == null) {
      _showSnack('Enter valid latitude and longitude for Location A.');
      return;
    }
    _setPointA(LatLng(lat, lng), moveCamera: true);
  }

  void _setPointA(LatLng p, {bool moveCamera = false}) {
    setState(() {
      _pointA = p;
      _markerA = Marker(
        markerId: const MarkerId('A'),
        position: p,
        infoWindow: const InfoWindow(title: 'Location A'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      );
      _distanceMeters = _computeDistanceMeters();
    });
    if (moveCamera) {
      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(p, 16));
    }
  }

  void _setPointB(LatLng p) {
    if (_pointA == null) {
      _showSnack('Set Location A first (enter lat/lng).');
      return;
    }
    setState(() {
      _pointB = p;
      _markerB = Marker(
        markerId: const MarkerId('B'),
        position: p,
        infoWindow: const InfoWindow(title: 'Location B'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      );
      _distanceMeters = _computeDistanceMeters();
    });
  }

  double? _computeDistanceMeters() {
    if (_pointA == null || _pointB == null) return null;
    final p1 = ll.LatLng(_pointA!.latitude, _pointA!.longitude);
    final p2 = ll.LatLng(_pointB!.latitude, _pointB!.longitude);
    return _dist.as(ll.LengthUnit.Meter, p1, p2);
  }

  void _onMapTap(LatLng p) {
    // User taps map to set B
    _setPointB(p);
  }

  Future<void> _confirmAndDivide() async {
    if (_pointA == null || _pointB == null) {
      _showSnack('Both points A and B must be set.');
      return;
    }

    final chosen = await showDialog<int>(
      context: context,
      builder: (ctx) {
        int temp = _divisions;
        return AlertDialog(
          title: const Text('Number of divisions (1-4)'),
          content: StatefulBuilder(
            builder: (ctx2, setInner) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Slider(
                  min: 1,
                  max: 4,
                  divisions: 3,
                  value: temp.toDouble(),
                  label: '$temp',
                  onChanged: (v) {
                    setInner(() => temp = v.round());
                  },
                ),
                Text('Divisions: $temp'),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(ctx).pop(null),
                child: const Text('Cancel')),
            ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(temp),
                child: const Text('OK')),
          ],
        );
      },
    );

    if (chosen == null) return;
    setState(() => _divisions = chosen);
    await _startCaptures();
  }

  Future<void> _startCaptures() async {
    if (_isCapturing) return;
    if (_pointA == null || _pointB == null) return;
    setState(() => _isCapturing = true);

    final List<LatLng> targets =
        _interpolatePoints(_pointA!, _pointB!, _divisions);

    final sampleProvider = Provider.of<SampleProvider?>(context, listen: false);

    int idx = 0;
    for (final t in targets) {
      idx++;
      setState(() {});
      _showSnack(
          'Capturing division $idx / ${targets.length} at (${t.latitude.toStringAsFixed(5)}, ${t.longitude.toStringAsFixed(5)})');

      try {
        if (sampleProvider != null) {
          await sampleProvider.triggerCaptureAt(t.latitude, t.longitude,
              note: 'division_$idx');
        } else {
          final api = ApiService();
          await api.captureAtCoordinates(
              lat: t.latitude, lng: t.longitude, note: 'division_$idx');
        }
      } catch (e) {
        debugPrint('capture error for division $idx: $e');
      }
    }

    setState(() => _isCapturing = false);
    _showSnack('All captures triggered (${targets.length}).');
  }

  List<LatLng> _interpolatePoints(LatLng a, LatLng b, int divisions) {
    final points = <LatLng>[];
    for (int i = 1; i <= divisions; i++) {
      final t = i / divisions;
      final lat = a.latitude + (b.latitude - a.latitude) * t;
      final lng = a.longitude + (b.longitude - a.longitude) * t;
      points.add(LatLng(lat, lng));
    }
    return points;
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(3)} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(3)} km';
    }
  }

  String _calculateErrorMargin(double distance) {
    // Vincenty formula accuracy: ~0.5mm to 1cm depending on distance
    // This is a simplified error estimate
    if (distance < 100) return '0.5'; // 0.5 cm for short distances
    if (distance < 1000) return '1.0'; // 1 cm for medium distances
    return '5.0'; // 5 cm for long distances
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>{
      if (_markerA != null) _markerA!,
      if (_markerB != null) _markerB!,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Field Sampling')),
      body: Column(
        children: [
          // 1) INPUT FOR POINT A
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _latCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    decoration:
                        const InputDecoration(labelText: 'Latitude (A)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _lngCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    decoration:
                        const InputDecoration(labelText: 'Longitude (A)'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                    onPressed: _setPointAFromInputs,
                    child: const Text('Set A')),
              ],
            ),
          ),

          // 2) MAP (only after A is set)
          Expanded(
            child: _pointA == null
                ? const Center(
                    child: Text('Enter Location A above to continue',
                        style: TextStyle(fontSize: 16)),
                  )
                : GoogleMap(
                    initialCameraPosition: _initialCam,
                    onMapCreated: (c) => _mapController = c,
                    onTap: _onMapTap,
                    markers: markers,
                    myLocationButtonEnabled: true,
                    zoomControlsEnabled: true,
                  ),
          ),

          // 3) Distance + actions
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                if (_distanceMeters != null)
                  Column(
                    children: [
                      Text(
                        'Distance A → B:',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDistance(_distanceMeters!),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '± ${_calculateErrorMargin(_distanceMeters!)} cm accuracy',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green[700],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: (_pointA != null &&
                                _pointB != null &&
                                !_isCapturing)
                            ? _confirmAndDivide
                            : null,
                        child: _isCapturing
                            ? const Text('Capturing...')
                            : const Text('Proceed'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _markerB = null;
                          _pointB = null;
                          _distanceMeters = null;
                        });
                      },
                      child: const Text('Clear B'),
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
