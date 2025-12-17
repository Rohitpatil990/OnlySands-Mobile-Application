# Visual History Data Storage - Quick Reference

## WHERE Will Visual History Data Be Stored?

### Primary Storage: **Supabase** (Cloud Database)

**Table Name**: `division_analysis`

Each completed division creates ONE record with:
- **run_id** - Links back to parent run
- **division_number** - 0 for start, 1 for div1, 2 for div2, etc.
- **latitude, longitude** - GPS coordinates of this division waypoint
- **distance_covered_km** - How far from start (e.g., 0.5 km, 1.0 km, 1.5 km, 2.0 km)
- **image_url** - Hyperlink to captured image (stored in Firebase/Supabase Storage)
- **analysis_data** - JSON with grain size metrics (D50, D70, etc.)
- **created_at** - Timestamp when this division was completed

### Example Data Structure

For a run with **Point A at (19.10, 72.85)** and **Point B at (19.12, 72.87)** with **3 divisions**:

```
division_analysis table:
┌──────────────────────┬─────────┬──────────┬──────────┬───────────────┬─────────────┐
│ run_id               │ div_num │ latitude │ longitude│ distance_km   │ image_url   │
├──────────────────────┼─────────┼──────────┼──────────┼───────────────┼─────────────┤
│ run_2025-12-10_... │    0    │  19.100  │  72.850  │     0.00      │ null        │ (Start)
│ run_2025-12-10_... │    1    │  19.103  │  72.863  │     0.67      │ https://... │ (Div 1)
│ run_2025-12-10_... │    2    │  19.107  │  72.877  │     1.33      │ https://... │ (Div 2)
│ run_2025-12-10_... │    3    │  19.110  │  72.890  │     2.00      │ https://... │ (Div 3)
│ run_2025-12-10_... │    4    │  19.113  │  72.903  │     2.67      │ null        │ (End)
└──────────────────────┴─────────┴──────────┴──────────┴───────────────┴─────────────┘
```

## How Visual History Uses This Data

1. **Visual History Screen Opens**:
   - Calls `RunProvider.fetchDivisionAnalyses(runId)`
   - Queries Supabase `division_analysis` table
   - Gets all divisions sorted by `division_number`

2. **Map Display**:
   - Shows markers for each division on OpenStreetMap
   - Green marker = Point A (start)
   - Red marker = Point B (end)
   - Blue markers with labels = Divisions 1, 2, 3, etc.

3. **List Display**:
   - Shows each division with distance covered
   - Clicking item opens modal with image
   - Image displayed via `image_url` hyperlink

4. **User Interaction**:
   - Tap marker on map → shows division details
   - Click division in list → shows details
   - Details include: location, distance, image (clickable)

## Why Store in Supabase vs Local?

| Aspect | Supabase (Cloud) | Local Storage |
|--------|------------------|---------------|
| **Persistence** | Survives app uninstall ✓ | Lost on reinstall ✗ |
| **Sharing** | Can share run with team ✓ | Only on device ✗ |
| **Sync** | Multi-device sync possible ✓ | Single device only ✗ |
| **Backup** | Automatic backups ✓ | Manual backup needed ✗ |
| **Access Anywhere** | Via web/app ✓ | Local only ✗ |

## Real-World Workflow

```
1. Bot GPS at (19.10, 72.85) → Set as Point A
2. User taps map at (19.13, 72.90) → Set as Point B
3. Distance calculated: 2.67 km
4. User selects 3 divisions
   
   App calculates waypoints:
   - Div 1: (19.103, 72.863) at 0.67 km
   - Div 2: (19.107, 72.877) at 1.33 km
   - Div 3: (19.113, 72.903) at 2.00 km

5. For each division:
   - User navigates to waypoint
   - Takes photo (uploaded to Supabase Storage)
   - App stores image URL in division_analysis
   - Grain analysis performed (D50, D70 stored in analysis_data)
   - Record inserted into division_analysis table

6. Run completes
   - User views Visual History
   - Map shows all division markers with images
   - Can click each to view photo and metrics
   - All data persisted in Supabase for future reference
```

## Storage Details

### Image Files
- **Location**: Supabase Storage bucket (or Firebase Storage)
- **Naming**: `runs/{runId}/division_{divisionNumber}_{timestamp}.jpg`
- **Access**: Public URL in `image_url` field

### Analysis Data (JSON Example)
```json
{
  "d50": 0.25,
  "d70": 0.35,
  "d90": 0.45,
  "mean_diameter": 0.30,
  "sand_percentage": 85.5,
  "notes": "Fine sand, well-sorted"
}
```

### Total Storage Cost
- Per division record: ~500 bytes (metadata)
- Per image: ~2-5 MB (typical smartphone photo)
- 1 run with 5 divisions: ~10-25 MB in Supabase Storage
- Metadata: Minimal, negligible cost

## Accessing Your Data

### In App
```dart
// Load division history for a run
final divisions = await runProvider.fetchDivisionAnalyses(runId);

// Access specific division
final div1 = divisions.firstWhere((d) => d.divisionNumber == 1);
print('Division 1 at: ${div1.location}');
print('Image: ${div1.imageUrl}');
```

### In Supabase Console
```sql
-- View all divisions for a run
SELECT * FROM division_analysis WHERE run_id = 'run_...' ORDER BY division_number;

-- View all runs with division count
SELECT run_id, COUNT(*) as division_count 
FROM division_analysis 
GROUP BY run_id;

-- Export data
SELECT * FROM division_analysis 
WHERE created_at > NOW() - INTERVAL '7 days';
```

## Data Retention

- **Automatic Cleanup**: Configure Supabase retention policies
- **Manual Cleanup**: User can delete runs via app (cascades to divisions)
- **Backup**: Supabase automatically backs up database

## Security

- **Row-Level Security**: Configure RLS policies per user
- **API Keys**: Only app API key can access (not exposing service role key)
- **Image URLs**: Use signed URLs if images are private
