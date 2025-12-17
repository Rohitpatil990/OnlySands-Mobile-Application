// lib/providers/mpu_provider.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MpuProvider with ChangeNotifier {
  final supabase = Supabase.instance.client;

  double impact = 0; // use double because your column is float8
  DateTime? _lastUpdate;
  RealtimeChannel? _channel;

  void startMonitoring() {
    _channel = supabase.channel('events_changes')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'events',
        callback: (payload) {
          final data = payload.newRecord;
          double newImpact = (data['impact'] as num).toDouble();

          final now = DateTime.now();
          if (_lastUpdate != null &&
              now.difference(_lastUpdate!) <
                  const Duration(milliseconds: 500)) {
            return;
          }

          if (newImpact != impact) {
            impact = newImpact;
            _lastUpdate = now;
            notifyListeners();
            debugPrint("Impact changed: $impact");
          }
        },
      )
      ..subscribe();

    debugPrint('Subscribed to events table for impact updates');
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }
}
