import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ImageService {
  static final ImagePicker _imagePicker = ImagePicker();
  static final _supabase = Supabase.instance.client;

  /// Pick image from camera
  static Future<XFile?> captureImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      debugPrint('Error capturing image: $e');
      return null;
    }
  }

  /// Pick image from gallery
  static Future<XFile?> pickImageFromGallery() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  /// Upload image to Supabase storage and return public URL
  static Future<String?> uploadImageToSupabase({
    required XFile imageFile,
    required String runId,
    required int divisionIndex,
  }) async {
    try {
      final fileName =
          'run_${runId}_div_${divisionIndex}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = 'run_images/$runId/$fileName';

      // Upload to Supabase storage
      await _supabase.storage.from('run-images').upload(
            filePath,
            File(imageFile.path),
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      // Get public URL
      final publicUrl =
          _supabase.storage.from('run-images').getPublicUrl(filePath);

      debugPrint('Image uploaded successfully: $publicUrl');
      return publicUrl;
    } catch (e) {
      debugPrint('Error uploading image to Supabase: $e');
      return null;
    }
  }

  /// Create division analysis record in Supabase
  static Future<bool> createDivisionAnalysis({
    required String runId,
    required int divisionNumber,
    required double latitude,
    required double longitude,
    required double distanceCoveredKm,
    required String? imageUrl,
    required Map<String, dynamic>? analysisData,
  }) async {
    try {
      await _supabase.from('division_analysis').insert({
        'run_id': runId,
        'division_number': divisionNumber,
        'lat': latitude,
        'lng': longitude,
        'distance_covered_km': distanceCoveredKm,
        'image_url': imageUrl,
        'analysis_data': analysisData,
        'created_at': DateTime.now().toIso8601String(),
      });

      debugPrint('Division analysis record created for division $divisionNumber');
      return true;
    } catch (e) {
      debugPrint('Error creating division analysis: $e');
      return false;
    }
  }
}
