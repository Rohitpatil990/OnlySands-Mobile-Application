import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/sample.dart';
import '../models/alert.dart';
import '../services/supabase_service.dart';
import '../services/demo_service.dart';

class AppProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService.instance;
  final DemoService _demoService = DemoService();

  bool _isDemoMode = false;
  bool _isLoading = false;
  String? _error;

  List<Sample> _samples = [];
  int _currentOffset = 0;
  bool _hasMore = true;
  String _searchQuery = '';

  int _totalCount = 0;
  double _globalAvgGrainSize = 0.0;
  double _datasetD50 = 0.0;
  double _datasetD70 = 0.0;

  RealtimeChannel? _alertChannel;
  final List<Alert> _recentAlerts = [];

  // Getters
  bool get isDemoMode => _isDemoMode;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Sample> get samples => _samples;
  bool get hasMore => _hasMore;
  int get totalCount => _totalCount;
  double get globalAvgGrainSize => _globalAvgGrainSize;
  double get datasetD50 => _datasetD50;
  double get datasetD70 => _datasetD70;
  List<Alert> get recentAlerts => _recentAlerts;
  bool get isConnected => _supabaseService.isInitialized && !_isDemoMode;

  Future<void> initialize() async {
    await _supabaseService.initialize();

    if (!_supabaseService.isInitialized) {
      _isDemoMode = true;
      _startDemoMode();
    }

    notifyListeners();
  }

  void toggleDemoMode(bool enabled) {
    _isDemoMode = enabled;

    if (enabled) {
      _startDemoMode();
    } else {
      _stopDemoMode();
      // DISABLED: Auto-loading causes ANR
      // Users can pull-to-refresh to load Supabase data
      /*
      if (_supabaseService.isInitialized) {
        loadSamples(refresh: true);
        subscribeToAlerts();
      }
      */
    }

    notifyListeners();
  }

  void _startDemoMode() {
    _demoService.startDemoMode();
    // `allDemoSamples` returns an unmodifiable list — copy it so we can insert
    // new samples locally without causing an UnsupportedError at runtime.
    _samples = List<Sample>.from(_demoService.allDemoSamples);
    _updateDashboardStats();

    _demoService.sampleStream.listen((sample) {
      _samples.insert(0, sample);
      _updateDashboardStats();
      notifyListeners();
    });
  }

  void _stopDemoMode() {
    _demoService.stopDemoMode();
    _samples.clear();
    _currentOffset = 0;
    _hasMore = true;
  }

  void _updateDashboardStats() {
    if (_isDemoMode) {
      _totalCount = _demoService.totalCount;
      _globalAvgGrainSize = _demoService.globalAvgGrainSize;
      _datasetD50 = _demoService.datasetD50;
      _datasetD70 = _demoService.datasetD70;
    }
  }

  Future<void> loadSamples({bool refresh = false}) async {
    if (_isDemoMode) {
      _samples = _demoService.searchSamples(_searchQuery);
      _updateDashboardStats();
      notifyListeners();
      return;
    }

    if (refresh) {
      _currentOffset = 0;
      _hasMore = true;
      _samples.clear();
    }

    if (!_hasMore || _isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newSamples = await _supabaseService.fetchSamples(
        limit: 20,
        offset: _currentOffset,
        query: _searchQuery.isNotEmpty ? _searchQuery : null,
      );

      if (newSamples.length < 20) {
        _hasMore = false;
      }

      if (refresh) {
        _samples = newSamples;
      } else {
        _samples.addAll(newSamples);
      }

      _currentOffset += newSamples.length;

      _currentOffset += newSamples.length;

      // DISABLED: Stats loading causes ANR
      // Users can manually refresh Dashboard if needed
      /*
      if (refresh) {
        _loadDashboardStats();
      }
      */
    } catch (e) {
      _error = e.toString();
      print('Error loading samples: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadDashboardStats() async {
    try {
      _totalCount = await _supabaseService.getTotalSampleCount();
      _globalAvgGrainSize = await _supabaseService.getGlobalAvgGrainSize();
      _datasetD50 = await _supabaseService.getDatasetD50();
      _datasetD70 = await _supabaseService.getDatasetD70();
      notifyListeners(); // Update UI when stats are ready
    } catch (e) {
      print('Error loading dashboard stats: $e');
    }
  }

  void searchSamples(String query) {
    _searchQuery = query;
    loadSamples(refresh: true);
  }

  Future<Sample?> getSampleById(String id) async {
    if (_isDemoMode) {
      return _demoService.getSampleById(id);
    }

    try {
      return await _supabaseService.fetchSampleById(id);
    } catch (e) {
      print('Error fetching sample: $e');
      return null;
    }
  }

  void subscribeToAlerts() {
    if (_isDemoMode || !_supabaseService.isInitialized) return;

    try {
      _alertChannel = _supabaseService.subscribeToAlerts((alert) {
        _recentAlerts.insert(0, alert);
        if (_recentAlerts.length > 50) {
          _recentAlerts.removeLast();
        }
        notifyListeners();
      });
      print('✅ Subscribed to alerts');
    } catch (e) {
      print('Error subscribing to alerts: $e');
    }
  }

  void unsubscribeFromAlerts() {
    if (_alertChannel != null) {
      _supabaseService.unsubscribeFromChannel(_alertChannel!);
      _alertChannel = null;
      print('🛑 Unsubscribed from alerts');
    }
  }

  @override
  void dispose() {
    _demoService.dispose();
    unsubscribeFromAlerts();
    super.dispose();
  }
}
