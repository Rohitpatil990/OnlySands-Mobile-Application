import 'package:flutter/material.dart';
import '../services/api_service.dart';

/// Minimal SampleProvider used by `FieldSamplingScreen` when available.
/// If your app has a more complete provider (e.g. using Supabase), replace
/// this with the project's real implementation.
class SampleProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  /// Trigger a capture at the given coordinates.
  Future<void> triggerCaptureAt(double lat, double lng, {String? note}) async {
    await _api.captureAtCoordinates(lat: lat, lng: lng, note: note);
  }
}
