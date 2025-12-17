import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/sample.dart';
import '../models/run_image.dart';
import '../models/alert.dart';
import '../models/command.dart';

class SupabaseService {
  static SupabaseService? _instance;
  late SupabaseClient _client;
  bool _isInitialized = false;

  SupabaseService._();

  static SupabaseService get instance {
    _instance ??= SupabaseService._();
    return _instance!;
  }

  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    try {
      const supabaseUrlEnv = String.fromEnvironment('SUPABASE_URL');
      const supabaseAnonKeyEnv = String.fromEnvironment('SUPABASE_ANON_KEY');

      const defaultSupabaseUrl = 'https://kjbqvlwxdtvwnqoggdlu.supabase.co';
      const defaultSupabaseAnonKey =
          'sb_secret_oIEpUz0eUmVDiXcbSLxkZA_9jCxAUgd';

      final supabaseUrl =
          supabaseUrlEnv.isNotEmpty ? supabaseUrlEnv : defaultSupabaseUrl;
      final supabaseAnonKey = supabaseAnonKeyEnv.isNotEmpty
          ? supabaseAnonKeyEnv
          : defaultSupabaseAnonKey;

      try {
        await Supabase.initialize(
          url: supabaseUrl,
          anonKey: supabaseAnonKey,
        ).timeout(const Duration(seconds: 10));
      } on TimeoutException {
        print(
            '⚠️ Supabase initialization timed out, falling back to Demo Mode');
        _isInitialized = false;
        return;
      }

      _client = Supabase.instance.client;
      _isInitialized = true;
      print('✅ Supabase initialized successfully');
    } catch (e) {
      print('❌ Failed to initialize Supabase: $e');
      _isInitialized = false;
    }
  }

  SupabaseClient get client {
    if (!_isInitialized) {
      throw Exception('Supabase not initialized. Running in Demo Mode.');
    }
    return _client;
  }

  /// Fetch samples with pagination and search support
  Future<List<Sample>> fetchSamples({
    int limit = 20,
    int offset = 0,
    String? query,
  }) async {
    try {
      if (!_isInitialized) throw Exception('Supabase not initialized');

      var queryBuilder =
          _client.from('samples').select().order('timestamp', ascending: false);

      if (query != null && query.isNotEmpty) {
        // Could add server-side search later
      }

      queryBuilder = queryBuilder.range(offset, offset + limit - 1);
      final response = await queryBuilder;

      return (response as List).map((json) => Sample.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching samples: $e');
      rethrow;
    }
  }

  /// Fetch a single sample by ID
  Future<Sample?> fetchSampleById(String id) async {
    try {
      if (!_isInitialized) throw Exception('Supabase not initialized');

      final response =
          await _client.from('samples').select().eq('id', id).maybeSingle();

      if (response == null) return null;

      return Sample.fromJson(response);
    } catch (e) {
      print('Error fetching sample by ID: $e');
      rethrow;
    }
  }

  /// Get total sample count
  Future<int> getTotalSampleCount() async {
    try {
      if (!_isInitialized) throw Exception('Supabase not initialized');

      final response =
          await _client.from('samples').select('id').count(CountOption.exact);

      return response.count;
    } catch (e) {
      print('Error getting sample count: $e');
      return 0;
    }
  }

  /// Calculate global average grain size
  Future<double> getGlobalAvgGrainSize() async {
    try {
      if (!_isInitialized) throw Exception('Supabase not initialized');

      final response = await _client
          .from('samples')
          .select('avg_grain_size')
          .order('timestamp', ascending: false)
          .limit(1000);

      if ((response as List).isEmpty) return 0.0;

      final samples = (response as List)
          .map((json) => (json['avg_grain_size'] as num?)?.toDouble() ?? 0.0)
          .where((size) => size > 0)
          .toList();

      if (samples.isEmpty) return 0.0;

      return samples.reduce((a, b) => a + b) / samples.length;
    } catch (e) {
      print('Error calculating global avg: $e');
      return 0.0;
    }
  }

  /// Calculate dataset-level D-50
  Future<double> getDatasetD50() async {
    try {
      if (!_isInitialized) throw Exception('Supabase not initialized');

      final response = await _client
          .from('samples')
          .select('d50')
          .order('timestamp', ascending: false)
          .limit(1000);

      if ((response as List).isEmpty) return 0.0;

      final d50Values = (response as List)
          .map((json) => (json['d50'] as num?)?.toDouble() ?? 0.0)
          .where((val) => val > 0)
          .toList();

      if (d50Values.isEmpty) return 0.0;

      d50Values.sort();
      final midIndex = d50Values.length ~/ 2;
      return d50Values[midIndex];
    } catch (e) {
      print('Error calculating dataset D50: $e');
      return 0.0;
    }
  }

  /// Calculate dataset-level D-70
  Future<double> getDatasetD70() async {
    try {
      if (!_isInitialized) throw Exception('Supabase not initialized');

      final response = await _client
          .from('samples')
          .select('d70')
          .order('timestamp', ascending: false)
          .limit(1000);

      if ((response as List).isEmpty) return 0.0;

      final d70Values = (response as List)
          .map((json) => (json['d70'] as num?)?.toDouble() ?? 0.0)
          .where((val) => val > 0)
          .toList();

      if (d70Values.isEmpty) return 0.0;

      d70Values.sort();
      final index70 = (d70Values.length * 0.7).floor();
      return d70Values[index70.clamp(0, d70Values.length - 1)];
    } catch (e) {
      print('Error calculating dataset D70: $e');
      return 0.0;
    }
  }

  /// Subscribe to real-time events (Alerts from MPU6050)
  RealtimeChannel subscribeToAlerts(Function(Alert) onAlert) {
    if (!_isInitialized) throw Exception('Supabase not initialized');

    final channel = _client.channel('public:alerts');

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'alerts',
          callback: (payload) {
            try {
              final alert = Alert.fromJson(payload.newRecord);
              onAlert(alert);
            } catch (e) {
              print('Error parsing alert: $e');
            }
          },
        )
        .subscribe();

    return channel;
  }

  /// Unsubscribe from channel
  Future<void> unsubscribeFromChannel(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }

  /// Insert a sample (for demo purposes)
  Future<void> insertSample(Sample sample) async {
    try {
      if (!_isInitialized) throw Exception('Supabase not initialized');

      await _client.from('samples').insert(sample.toJson());
      print('✅ Sample inserted: ${sample.id}');
    } catch (e) {
      print('Error inserting sample: $e');
      rethrow;
    }
  }

  // -----------------------------------------------------------
  // 🚀 NEW METHODS ADDED HERE (NO OLD CODE WAS MODIFIED)
  // -----------------------------------------------------------

  /// 1️⃣ Create a new run
  Future<void> createRun({
    required String runId,
    required String name,
    required String startedBy,
    String? notes,
  }) async {
    if (!_isInitialized) {
      throw Exception('Supabase not initialized');
    }

    final payload = {
      'run_id': runId,
      'name': name,
      'started_by': startedBy,
      'notes': notes,
      'created_at': DateTime.now().toIso8601String(),
    };

    final response = await _client.from('runs').insert(payload);

    if (response.error != null) {
      throw Exception('Error creating run: ${response.error!.message}');
    }
  }

  /// 2️⃣ Fetch all images for a run
  Future<List<RunImage>> fetchRunImages(String runId) async {
    if (!_isInitialized) {
      throw Exception('Supabase not initialized');
    }

    final response = await _client
        .from('samples')
        .select()
        .eq('run_id', runId)
        .order('node_index', ascending: true);

    return (response as List).map((json) => RunImage.fromJson(json)).toList();
  }

  /// 3️⃣ Subscribe to run-specific new sample inserts
  RealtimeChannel subscribeRunImages(
      String runId, void Function(RunImage) onNewSample) {
    if (!_isInitialized) {
      throw Exception('Supabase not initialized');
    }

    final channel = _client.channel('samples_run_$runId');

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'samples',
          callback: (payload) {
            final data = payload.newRecord;

            if (data['run_id'] == runId) {
              try {
                final img = RunImage.fromJson(data);
                onNewSample(img);
              } catch (e) {
                print('Error parsing realtime sample: $e');
              }
            }
          },
        )
        .subscribe();

    return channel;
  }

  /// 4️⃣ Update run-level averages (D50 & D70) when complete
  Future<void> updateRunAggregates({
    required String runId,
    required double avgD50,
    required double avgD70,
  }) async {
    // NOTE: The 'runs' table schema provided does not support these columns currently.
    // Logic is disabled to prevent crashes.
    /*
    if (!_isInitialized) {
      throw Exception('Supabase not initialized');
    }

    final response = await _client.from('runs').update({
      'avg_d50': avgD50,
      'avg_d70': avgD70,
      'completed_at': DateTime.now().toIso8601String(),
    }).eq('run_id', runId);

    if (response.error != null) {
      throw Exception('Error updating aggregates: ${response.error!.message}');
    }
    */
    print(
        '⚠️ updateRunAggregates skipped: Table schema does not support aggregate columns.');
  }

  /// 5️⃣ Fetch latest command (for automated path loading)
  Future<Command?> fetchLatestCommand() async {
    if (!_isInitialized) {
      throw Exception('Supabase not initialized');
    }

    try {
      final response = await _client
          .from('commands')
          .select()
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;

      return Command.fromJson(response);
    } catch (e) {
      print('Error fetching latest command: $e');
      return null;
    }
  }

  /// 6️⃣ Trigger Approve High (Update table 'approve', set 'high' = 1)
  Future<void> triggerApproveHigh() async {
    if (!_isInitialized) {
      print('Supabase not initialized, skipping triggerApproveHigh');
      return;
    }
    try {
      // Updating 'high' to 1 for rows where it is currently 0.
      await _client.from('approve').update({'high': 1}).eq('high', 0);
      print('✅ Approve table updated: high -> 1');
    } catch (e) {
      print('Error updating approve table: $e');
      // Attempt to update without filter just in case it wasn't 0 but we want 1?
      // For now, sticking to user instruction "update 0 to 1".
    }
  }
}
