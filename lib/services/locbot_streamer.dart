import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/bot_location.dart';

class LocbotStreamer {
  final SupabaseClient supabase;
  RealtimeChannel? _channel;

  LocbotStreamer(this.supabase);

  /// onNewPoint delivers a BotLocation model
  void start(void Function(BotLocation) onNewPoint) {
    _channel = supabase.channel('public:locbot')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'locbot',
        callback: (payload) {
          final record = payload.newRecord;
          if (record.isNotEmpty) {
            try {
              final point = BotLocation.fromJson(record);
              onNewPoint(point);
            } catch (e, st) {
              // safe: log parse failures
              // ignore: avoid_print
              print('locbot parse error: $e\n$st');
            }
          }
        },
      )
      ..subscribe();
  }

  void stop() {
    if (_channel != null) {
      supabase.removeChannel(_channel!);
      _channel = null;
    }
  }
}
