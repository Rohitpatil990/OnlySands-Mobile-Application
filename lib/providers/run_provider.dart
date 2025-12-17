// lib/providers/run_provider.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/bot_location.dart';
import '../models/run.dart';
import '../models/run_image.dart';
import '../models/alert.dart';
import '../services/supabase_service.dart';

class RunProvider extends ChangeNotifier {
  final SupabaseClient supabase = Supabase.instance.client;
  RealtimeChannel? _channel; // Location channel
  RealtimeChannel? _samplesChannel; // Samples channel
  RealtimeChannel? _alertsChannel; // Alerts channel

  // Bot location trail stored as BotLocation
  final List<BotLocation> botLocationTrail = [];
  BotLocation? currentBotLocation;
  double totalDistanceMeters = 0.0;
  double? botHeading;
  bool isActive = false;

  // Run lifecycle
  Run? currentRun;
  final List<RunImage> images = [];
  int expected = 0;

  // Alert tracking
  Alert? latestAlert;

  // Points (A/B) set for area marking
  BotLocation? _pointAObj; // internal storage
  BotLocation? _pointBObj;

  final int trailMax = 500;
  final Duration throttleDuration = const Duration(milliseconds: 100);
  DateTime _lastNotify = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _coalesceTimer;
  BotLocation? _pendingPoint;

  Future<void> fetchRecent({int limit = 200}) async {
    try {
      final res = await supabase
          .from('locbot')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      final rows = (res as List).map((e) => e as Map<String, dynamic>).toList();
      botLocationTrail.clear();
      totalDistanceMeters = 0.0;

      final parsed = rows.reversed.map((r) => BotLocation.fromJson(r)).toList();
      for (var p in parsed) {
        _appendPointToTrail(p);
      }
      if (botLocationTrail.isNotEmpty) {
        currentBotLocation = botLocationTrail.last;
        isActive = true;
      } else {
        currentBotLocation = null;
        isActive = false;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('fetchRecent error: $e');
    }
  }

  void _appendPointToTrail(BotLocation p) {
    if (botLocationTrail.isNotEmpty) {
      final last = botLocationTrail.last;
      final dist = _haversineMeters(
          last.latitude, last.longitude, p.latitude, p.longitude);
      totalDistanceMeters += dist;
    }
    botLocationTrail.add(p);
    if (botLocationTrail.length > trailMax) botLocationTrail.removeAt(0);
    currentBotLocation = botLocationTrail.last;
  }

  Future<void> startListening({String? runId, String? botId}) async {
    if (_channel != null) {
      try {
        await supabase.removeChannel(_channel!);
      } catch (_) {}
      _channel = null;
    }

    _channel = supabase.channel('public:locbot');
    _channel!
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'locbot',
          callback: (payload) {
            try {
              final data = payload.newRecord;
              debugPrint('Received locbot update: $data');

              // Temporarily allow all updates for debugging/demo
              /*
              if (data['run_id'] != null &&
                  runId != null &&
                  data['run_id'] != runId) {
                return;
              }
              */

              final point = BotLocation.fromJson(data);
              _onNewPoint(point);
            } catch (e) {
              debugPrint('locbot parse error: $e');
            }
          },
        )
        .subscribe();
  }

  void _subscribeToAlerts({String? runId}) {
    debugPrint('🔔 Starting alert subscription for runId: $runId');

    if (_alertsChannel != null) {
      try {
        supabase.removeChannel(_alertsChannel!);
        debugPrint('🔔 Removed old alerts channel');
      } catch (_) {}
      _alertsChannel = null;
    }

    _alertsChannel = supabase
        .channel('public:alerts:${DateTime.now().millisecondsSinceEpoch}');
    debugPrint('🔔 Created alerts channel');

    _alertsChannel!
        .onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'alerts',
      callback: (payload) {
        try {
          final data = payload.newRecord;
          debugPrint('🚨 Received alert: $data');

          // Temporarily disabled for testing - accept all alerts
          /*
              if (runId != null &&
                  data['run_id'] != null &&
                  data['run_id'] != runId) {
                return;
              }
              */

          final alert = Alert.fromJson(data);
          latestAlert = alert;

          // Vibration temporarily disabled due to package compatibility issues
          // TODO: Re-enable with HapticFeedback.heavyImpact() or platform channels
          /*
              if (alert.isTilted) {
                debugPrint('📳 Triggering vibration for tilt alert');
                _triggerVibration();
              }
              */

          notifyListeners();
        } catch (e) {
          debugPrint('Alert parse error: $e');
        }
      },
    )
        .subscribe((status, error) {
      debugPrint('🔔 Alert subscription status: $status');
      if (error != null) {
        debugPrint('🔔 Alert subscription error: $error');
      }
    });
  }

  void stopListening() {
    if (_channel != null) {
      supabase.removeChannel(_channel!);
      _channel = null;
    }
    if (_samplesChannel != null) {
      supabase.removeChannel(_samplesChannel!);
      _samplesChannel = null;
    }
    if (_alertsChannel != null) {
      supabase.removeChannel(_alertsChannel!);
      _alertsChannel = null;
    }
    _coalesceTimer?.cancel();
    _pendingPoint = null;
  }

  void _onNewPoint(BotLocation p) {
    _pendingPoint = p;
    _coalesceTimer?.cancel();
    _coalesceTimer = Timer(throttleDuration, () {
      final point = _pendingPoint!;
      _pendingPoint = null;

      double heading;
      if (point.heading != null) {
        heading = double.tryParse(point.heading!) ?? 0.0;
      } else if (botLocationTrail.isNotEmpty) {
        heading = BotLocation.calculateHeading(
            botLocationTrail.last.position, point.position);
      } else {
        heading = 0.0;
      }
      botHeading = heading;

      _appendPointToTrail(point);
      isActive = true;

      final now = DateTime.now();
      if (now.difference(_lastNotify) >= throttleDuration) {
        _lastNotify = now;
        notifyListeners();
      } else {
        final wait = throttleDuration - now.difference(_lastNotify);
        Future.delayed(wait, () {
          _lastNotify = DateTime.now();
          notifyListeners();
        });
      }
    });
  }

  /// Public API used by UI to set run start/end coordinates (A/B).
  void setRunLocation(
      {double? aLat, double? aLng, double? bLat, double? bLng}) {
    if (aLat != null && aLng != null) {
      _pointAObj = BotLocation(
          latitude: aLat, longitude: aLng, timestamp: DateTime.now());
    }
    if (bLat != null && bLng != null) {
      _pointBObj = BotLocation(
          latitude: bLat, longitude: bLng, timestamp: DateTime.now());
    }
    notifyListeners();
  }

  double _haversineMeters(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371000.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double get totalDistanceKm => totalDistanceMeters / 1000.0;
  double _deg2rad(double d) => d * pi / 180.0;

  List<LatLng>? get areaPolygon {
    if (_pointAObj == null || _pointBObj == null) return null;
    final minLat = min(_pointAObj!.latitude, _pointBObj!.latitude);
    final maxLat = max(_pointAObj!.latitude, _pointBObj!.latitude);
    final minLon = min(_pointAObj!.longitude, _pointBObj!.longitude);
    final maxLon = max(_pointAObj!.longitude, _pointBObj!.longitude);
    const buffer = 0.0005;
    return [
      LatLng(minLat - buffer, minLon - buffer),
      LatLng(minLat - buffer, maxLon + buffer),
      LatLng(maxLat + buffer, maxLon + buffer),
      LatLng(maxLat + buffer, minLon - buffer),
    ];
  }

  // ---------------- Compatibility / helper getters used by screens ----------------
  List<BotLocation> get botTrail => botLocationTrail;
  BotLocation? get currentBotLocationCompat => currentBotLocation;

  // Expose A/B as google_maps LatLng for widgets
  LatLng? get pointA => _pointAObj != null
      ? LatLng(_pointAObj!.latitude, _pointAObj!.longitude)
      : null;
  LatLng? get pointB => _pointBObj != null
      ? LatLng(_pointBObj!.latitude, _pointBObj!.longitude)
      : null;

  // Run lifecycle helpers
  double get avgD50 {
    final vals = images.map((e) => e.d50 ?? 0.0).where((v) => v > 0).toList();
    if (vals.isEmpty) return 0.0;
    return vals.reduce((a, b) => a + b) / vals.length;
  }

  double get avgD70 {
    final vals = images.map((e) => e.d70 ?? 0.0).where((v) => v > 0).toList();
    if (vals.isEmpty) return 0.0;
    return vals.reduce((a, b) => a + b) / vals.length;
  }

  bool get isComplete => expected > 0 && images.length >= expected;

  Future<void> disposeRun() async {
    try {
      stopListening();
    } catch (_) {}
    currentRun = null;
    images.clear();
    expected = 0;
    notifyListeners();
  }

  /// Create a run record (attempt Supabase, fall back to local object)
  Future<void> startRun(int divisions) async {
    final id = 'run_${DateTime.now().toIso8601String()}';
    final run = Run(
        id: id, userId: null, divisions: divisions, startedAt: DateTime.now());
    try {
      await SupabaseService.instance.createRun(
        runId: id,
        name: 'Run ${id.substring(id.length - 6)}', // Simple name based on ID
        startedBy: 'user_generic', // Placeholder until auth is fully integrated
        notes: 'Created via Mobile App',
      );
    } catch (e) {
      debugPrint('startRun supabase create failed: $e');
    }
    currentRun = run;
    expected = divisions + 1; // nodes include both endpoints

    // Clear previous trail
    botLocationTrail.clear();
    currentBotLocation = null;
    totalDistanceMeters = 0.0;

    // Subscribe to incoming sample images for this run
    try {
      _samplesChannel = SupabaseService.instance.subscribeRunImages(id, (img) {
        addImage(img);
      });
    } catch (e) {
      debugPrint('Error subscribing to run images: $e');
    }

    // Subscribe to alerts for this run
    try {
      _subscribeToAlerts(runId: id);
    } catch (e) {
      debugPrint('Error subscribing to alerts: $e');
    }

    notifyListeners();
  }

  // Called externally when images are uploaded/created by ImageService
  void addImage(RunImage img) {
    images.add(img);
    notifyListeners();
  }

  // Compatibility wrappers for visual/history widgets
  void subscribeToBotLocation(
      {required String runId, void Function(BotLocation)? onLocationUpdate}) {
    startListening(runId: runId);
  }

  void unsubscribeFromBotLocation() {
    stopListening();
  }
}
