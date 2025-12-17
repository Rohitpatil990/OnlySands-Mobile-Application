// lib/services/fetch_recent.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/bot_location.dart';

Future<List<BotLocation>> fetchRecentPoints(SupabaseClient supabase,
    {int limit = 200}) async {
  final rows = await supabase
      .from('locbot')
      .select()
      .order('created_at', ascending: false)
      .limit(limit) as List<dynamic>;

  final data = rows.map((e) => e as Map<String, dynamic>).toList();
  // reverse so oldest-first
  return data.reversed.map((r) => BotLocation.fromJson(r)).toList();
}
