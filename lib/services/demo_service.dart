import 'dart:async';
import 'dart:math';
import '../models/sample.dart';

class DemoService {
  Timer? _timer;
  final List<Sample> _demoSamples = [];
  final _controller = StreamController<Sample>.broadcast();
  int _sampleCounter = 0;

  Stream<Sample> get sampleStream => _controller.stream;

  List<Sample> get allDemoSamples => List.unmodifiable(_demoSamples);

  final List<Map<String, dynamic>> _locations = [
    {'name': 'Mumbai, Maharashtra, India', 'lat': 19.0760, 'lon': 72.8777},
    {'name': 'Goa Beach, Goa, India', 'lat': 15.2993, 'lon': 74.1240},
    {'name': 'Chennai, Tamil Nadu, India', 'lat': 13.0827, 'lon': 80.2707},
    {'name': 'Puri Beach, Odisha, India', 'lat': 19.8135, 'lon': 85.8312},
    {'name': 'Kochi, Kerala, India', 'lat': 9.9312, 'lon': 76.2673},
    {
      'name': 'Visakhapatnam, Andhra Pradesh, India',
      'lat': 17.6868,
      'lon': 83.2185
    },
  ];

  final List<String> _imageUrls = [
    'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=800',
    'https://images.unsplash.com/photo-1505142468610-359e7d316be0?w=800',
    'https://images.unsplash.com/photo-1519046904884-53103b34b206?w=800',
    'https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?w=800',
    'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=800',
  ];

  void startDemoMode() {
    _timer?.cancel();
    _sampleCounter = 0;

    // Generate initial samples
    _generateInitialSamples();

    // Generate new sample every 7 seconds
    _timer = Timer.periodic(const Duration(seconds: 7), (_) {
      final sample = _generateSample();
      _demoSamples.insert(0, sample);
      _controller.add(sample);
    });

    print('✅ Demo Mode started - generating samples every 7 seconds');
  }

  void _generateInitialSamples() {
    _demoSamples.clear();
    for (int i = 0; i < 5; i++) {
      _demoSamples.add(_generateSample());
    }
  }

  Sample _generateSample() {
    final random = Random();
    _sampleCounter++;

    final location = _locations[random.nextInt(_locations.length)];
    final avgGrainSize = 0.5 + random.nextDouble() * 2.0; // 0.5 - 2.5 mm
    final d50 =
        avgGrainSize * (0.85 + random.nextDouble() * 0.15); // 85-100% of avg
    final d70 =
        avgGrainSize * (1.05 + random.nextDouble() * 0.2); // 105-125% of avg

    return Sample(
      id: 'demo_${_sampleCounter.toString().padLeft(3, '0')}',
      timestamp: DateTime.now(),
      avgGrainSize: double.parse(avgGrainSize.toStringAsFixed(2)),
      d50: double.parse(d50.toStringAsFixed(2)),
      d70: double.parse(d70.toStringAsFixed(2)),
      latitude: location['lat'] + (random.nextDouble() - 0.5) * 0.1,
      longitude: location['lon'] + (random.nextDouble() - 0.5) * 0.1,
      altitude: 5.0 + random.nextDouble() * 15.0,
      location: location['name'],
      imageUrl: _imageUrls[random.nextInt(_imageUrls.length)],
      runId: null,
      nodeIndex: null,
      zone: null,
    );
  }

  void stopDemoMode() {
    _timer?.cancel();
    _timer = null;
    print('🛑 Demo Mode stopped');
  }

  bool get isActive => _timer?.isActive ?? false;

  List<Sample> searchSamples(String query) {
    if (query.isEmpty) return _demoSamples;

    final lowerQuery = query.toLowerCase();
    return _demoSamples.where((sample) {
      return sample.id.toLowerCase().contains(lowerQuery) ||
          sample.location.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  Sample? getSampleById(String id) {
    try {
      return _demoSamples.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  int get totalCount => _demoSamples.length;

  double get globalAvgGrainSize {
    if (_demoSamples.isEmpty) return 0.0;
    final sum = _demoSamples.fold<double>(0, (sum, s) => sum + s.avgGrainSize);
    return sum / _demoSamples.length;
  }

  double get datasetD50 {
    if (_demoSamples.isEmpty) return 0.0;
    final values = _demoSamples.map((s) => s.d50).toList()..sort();
    return values[values.length ~/ 2];
  }

  double get datasetD70 {
    if (_demoSamples.isEmpty) return 0.0;
    final values = _demoSamples.map((s) => s.d70).toList()..sort();
    final index = (values.length * 0.7).floor();
    return values[index.clamp(0, values.length - 1)];
  }

  void dispose() {
    stopDemoMode();
    _controller.close();
  }
}
