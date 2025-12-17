# Visual History Data Storage Architecture

## Overview
Visual History replaces the Field Sampling map and provides a division-based GPS tracking system with image analysis linking.

## Database Storage

### Supabase Table: `division_analysis`

**Purpose**: Store per-division GPS location, distance, and image data during field analysis runs.

**Schema**:
```sql
CREATE TABLE division_analysis (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  run_id UUID NOT NULL REFERENCES runs(id) ON DELETE CASCADE,
  division_number INT NOT NULL COMMENT '0=start, 1..n=divisions, n+1=end',
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  distance_covered_km DOUBLE PRECISION NOT NULL COMMENT 'cumulative distance from start',
  image_url TEXT COMMENT 'URL to captured image for this division',
  analysis_data JSONB COMMENT 'grain size, D50, D70, metadata',
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(run_id, division_number)
);
```

### Data Structure in App

**DivisionAnalysis Model** (`lib/models/division_analysis.dart`):
```dart
class DivisionAnalysis {
  final int divisionNumber;        // 0, 1, 2, 3, etc.
  final LatLng location;           // GPS coordinates
  final double distanceCoveredKm;  // Distance from Point A
  final String? imageUrl;          // Link to division image
  final Map<String, dynamic>? analysisData; // Grain analysis
  final DateTime? timestamp;
}
```

### Storage Flow

1. **During Run**:
   - User selects Point A (bot GPS) and Point B (map tap)
   - Enter number of divisions (1-4)
   - App calculates equal-distance division points
   - Each division waypoint stored temporarily in `divisionPoints` list

2. **After Each Division Captured**:
   - Image captured and uploaded to storage (Firebase/Supabase)
   - `DivisionAnalysis` record created with:
     - `run_id` (links to parent run)
     - `division_number` (0-indexed)
     - GPS coordinates (from interpolated point or bot update)
     - `distance_covered_km` (calculated from total distance × fraction)
     - `image_url` (Supabase file URL)
     - `analysis_data` (grain size metrics)
   - Inserted into `division_analysis` table

3. **Visual History Display**:
   - Loads run's division_analysis records via `fetchDivisionAnalyses(runId)`
   - Renders markers on map for each completed division
   - Shows distance and division number in popup
   - Click marker → view image and analysis data
   - Real-time updates via Supabase listener (future enhancement)

## File Locations

- **Visual History Screen**: `lib/screens/visual_history_screen.dart`
- **Data Model**: `lib/models/division_analysis.dart`
- **Provider Method**: `lib/providers/run_provider.dart` → `fetchDivisionAnalyses()`
- **Removed Screen**: `lib/screens/field_sampling_screen.dart` (DELETED)

## Key Differences from Field Sampling

| Feature | Field Sampling (Old) | Visual History (New) |
|---------|------|-----------|
| Data Source | Manual location input + map | Bot GPS (Point A) + User tap (Point B) |
| Tracking | Free-form samples | Equal-distance divisions |
| Storage | Supabase `samples` table | Supabase `division_analysis` table |
| UI | Standalone map screen | Integrated post-run visualization |
| Image Linking | Sample → image | Division → image (via imageUrl) |
| Navigation | Dashboard button | Run results screen |

## Accessing Visual History

**From Run Results**:
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => VisualHistoryScreen(
      runId: runId,
      pointA: pointA,
      pointB: pointB,
      totalDivisions: divisions,
    ),
  ),
);
```

## Integration Checklist

- [x] Create `division_analysis` Supabase table
- [x] Create `VisualHistoryScreen` widget
- [x] Create `DivisionAnalysis` model with JSON serialization
- [x] Add `fetchDivisionAnalyses()` method to RunProvider
- [ ] Integrate with `RunResultsScreen` (add button to view Visual History)
- [ ] Add image capture and storage per division in map run workflow
- [ ] Add real-time listener for division completion updates
- [ ] Add hyperlink functionality from markers to images
