// lib/screens/tracking_screen.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/bot_location.dart';
import '../services/fetch_recent.dart';
import '../services/locbot_streamer.dart';
import '../widgets/bot_map.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});
  @override
  _TrackingScreenState createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final supabase = Supabase.instance.client;
  late LocbotStreamer streamer;

  final List<LatLng> trail = [];
  LatLng? botPosition;
  double? lastHeading;

  @override
  void initState() {
    super.initState();
    streamer = LocbotStreamer(supabase);
    loadHistory();
    startRealtime();
  }

  Future<void> loadHistory() async {
    final points = await fetchRecentPoints(supabase);
    for (final p in points) {
      trail.add(LatLng(p.position.latitude, p.position.longitude));
    }
    if (points.isNotEmpty) {
      botPosition =
          LatLng(points.last.position.latitude, points.last.position.longitude);
      lastHeading = points.last.heading != null
          ? double.tryParse(points.last.heading!)
          : null;
    }
    setState(() {});
  }

  void startRealtime() {
    streamer.start((BotLocation p) {
      setState(() {
        // update trail & bot position
        trail.add(LatLng(p.position.latitude, p.position.longitude));
        // compute heading if not provided
        if (trail.length >= 2) {
          final from = trail[trail.length - 2];
          final to = trail[trail.length - 1];
          lastHeading = BotLocation.calculateHeading(
            latlong.LatLng(from.latitude, from.longitude),
            latlong.LatLng(to.latitude, to.longitude),
          );
        } else {
          lastHeading = p.heading != null ? double.tryParse(p.heading!) : null;
        }
        botPosition = LatLng(p.position.latitude, p.position.longitude);
      });
    });
  }

  @override
  void dispose() {
    streamer.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Bot Tracking')),
      body: BotMap(
        trail: trail,
        botPosition: botPosition,
        botHeading: lastHeading,
      ),
    );
  }
}
