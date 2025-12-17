import 'package:flutter/foundation.dart';

/// Minimal placeholder API service used by some screens during capture flows.
/// Replace with real backend integration (Supabase/HTTP) as needed.
class ApiService {
  ApiService();

  /// Capture at coordinates: placeholder implementation that logs the call.
  Future<void> captureAtCoordinates({required double lat, required double lng, String? note}) async {
    debugPrint('ApiService.captureAtCoordinates -> lat:$lat, lng:$lng, note:$note');
    // simulate a short network delay
    await Future.delayed(const Duration(milliseconds: 200));
  }
}
