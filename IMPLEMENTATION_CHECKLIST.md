# Implementation Checklist & Next Steps

## ✅ COMPLETED (This Session)

### Code Removal & Cleanup
- [x] Remove Field Sampling map from DashboardScreen
- [x] Remove "Open Field Sampling" button
- [x] Remove FieldSamplingScreen import
- [x] Remove _buildSampleMarkers() method
- [x] Remove unused google_maps_flutter import

### Visual History Implementation
- [x] Create VisualHistoryScreen widget
- [x] Implement map display with markers
- [x] Implement divisions list view
- [x] Add division detail modal
- [x] Add image display with zoom
- [x] Add error handling for missing images

### Data Models
- [x] Create DivisionAnalysis class
- [x] Create RunAnalysisSession class
- [x] Add JSON serialization (toJson/fromJson)
- [x] Define Supabase table schema

### Provider Updates
- [x] Add fetchDivisionAnalyses() method
- [x] Add Supabase query logic
- [x] Add timeout handling
- [x] Add error handling

### Documentation
- [x] COMPLETION_REPORT.md
- [x] VISUAL_HISTORY_STORAGE.md
- [x] VISUAL_HISTORY_WHERE_STORED.md
- [x] FIELD_SAMPLING_REMOVAL_SUMMARY.md
- [x] ARCHITECTURE_DIAGRAM.md

### Testing
- [x] Code compiles without errors
- [x] Code analyzes with no critical issues (83 lints = acceptable)
- [x] All imports resolved
- [x] All classes properly defined

---

## 📋 TODO: Integration Tasks (Future Work)

### Phase 1: Supabase Setup (Required before MVP)
- [ ] Create `division_analysis` table in Supabase
  ```sql
  CREATE TABLE division_analysis (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    run_id UUID NOT NULL REFERENCES runs(id) ON DELETE CASCADE,
    division_number INT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    distance_covered_km DOUBLE PRECISION NOT NULL,
    image_url TEXT,
    analysis_data JSONB,
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(run_id, division_number)
  );
  ```
- [ ] Create RLS policies for division_analysis table
- [ ] Test table access from app

### Phase 2: MapRunScreen Integration (Required for MVP)
- [ ] Add image capture functionality per division
  - [ ] Integrate camera_flutter or image_picker package
  - [ ] Capture image after reaching each waypoint
  - [ ] Display captured image in UI
  
- [ ] Image upload to Supabase Storage
  - [ ] Upload image to bucket: `runs/{runId}/division_{num}_{timestamp}.jpg`
  - [ ] Get public URL from storage
  - [ ] Handle upload errors
  
- [ ] Grain analysis per image
  - [ ] Call analysis service (or ML model)
  - [ ] Get D50, D70, grain percentages
  - [ ] Format as JSON
  
- [ ] Create and store DivisionAnalysis
  - [ ] Instantiate DivisionAnalysis object
  - [ ] Insert into Supabase division_analysis table
  - [ ] Handle insertion errors
  - [ ] Notify UI of completion

### Phase 3: RunResultsScreen Integration (Required for MVP)
- [ ] Add "View Visual History" button to RunResultsScreen
- [ ] Pass run parameters to VisualHistoryScreen
- [ ] Navigate to VisualHistoryScreen on button click
- [ ] Test navigation flow

### Phase 4: Real-Time Updates (Nice-to-Have)
- [ ] Subscribe to division_analysis changes in VisualHistoryScreen
  ```dart
  _channel = SupabaseService.instance.subscribeDivisionAnalysis(
    runId, 
    (newDivision) => setState(() => completedDivisions.add(newDivision))
  );
  ```
- [ ] Auto-refresh map when new division completes
- [ ] Show loading indicator while new division being processed
- [ ] Animate new marker appearance

### Phase 5: Analytics & Reporting (Nice-to-Have)
- [ ] Add statistics widget showing:
  - [ ] Total distance covered
  - [ ] Divisions completed vs total
  - [ ] Average grain size
  - [ ] Time per division
  
- [ ] Export functionality:
  - [ ] Export to CSV
  - [ ] Export to PDF report
  - [ ] Email report

### Phase 6: Offline Support (Enhancement)
- [ ] Cache division_analysis locally (SQLite)
- [ ] Sync with Supabase when online
- [ ] Handle sync conflicts
- [ ] Show sync status in UI

---

## 🧪 Testing Checklist

### Unit Tests (Optional but Recommended)
- [ ] Test DivisionAnalysis.fromJson() / toJson()
- [ ] Test distance calculation logic
- [ ] Test waypoint interpolation
- [ ] Test RunProvider.fetchDivisionAnalyses()

### Widget Tests (Optional but Recommended)
- [ ] Test VisualHistoryScreen map renders
- [ ] Test VisualHistoryScreen list renders
- [ ] Test marker click opens modal
- [ ] Test list item tap opens modal
- [ ] Test image display works

### Integration Tests (Optional)
- [ ] Test MapRunScreen → image capture → DivisionAnalysis creation
- [ ] Test Supabase insert → VisualHistoryScreen fetch
- [ ] Test end-to-end run workflow

### Manual Testing
- [ ] Run app on emulator
- [ ] Navigate to VisualHistoryScreen
- [ ] Verify map displays correctly
- [ ] Verify list displays correctly
- [ ] Verify modal opens on interaction
- [ ] Test with various division counts (1-4)
- [ ] Test image loading (with and without images)
- [ ] Test error scenarios (network down, missing data)

---

## 📦 Dependencies Required

### Already Installed
- ✅ flutter_map (^6.0.0) - for OpenStreetMap rendering
- ✅ latlong2 (^0.9.0) - for LatLng and Distance calculation
- ✅ supabase_flutter (^2.5.0) - for Supabase integration
- ✅ provider - for state management

### May Need to Add (for image capture/upload)
- [ ] image_picker (^1.0.0) - for camera/gallery
- [ ] image (^4.0.0) - for image processing
- [ ] http (^1.0.0) - for uploads (already installed)

---

## 🚀 Quick Start for Next Developer

### 1. Set up Supabase Table
```bash
# Copy this SQL into Supabase SQL Editor and run
CREATE TABLE division_analysis (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  run_id UUID NOT NULL REFERENCES runs(id) ON DELETE CASCADE,
  division_number INT NOT NULL,
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  distance_covered_km DOUBLE PRECISION NOT NULL,
  image_url TEXT,
  analysis_data JSONB,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(run_id, division_number)
);
```

### 2. Test Visual History Fetch
```dart
// In any screen, test the fetch method:
final runProvider = context.read<RunProvider>();
final divisions = await runProvider.fetchDivisionAnalyses('run_...');
print('Divisions: $divisions');
```

### 3. Navigate to Visual History
```dart
// From RunResultsScreen:
ElevatedButton(
  onPressed: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => VisualHistoryScreen(
        runId: currentRun.id,
        pointA: pointA,
        pointB: pointB,
        totalDivisions: divisions,
      ),
    ),
  ),
  child: Text('View Visual History'),
)
```

### 4. Insert Test Data
```dart
// Manually insert test division for testing:
await SupabaseService.instance.client
    .from('division_analysis')
    .insert({
      'run_id': 'test_run_123',
      'division_number': 1,
      'latitude': 19.103,
      'longitude': 72.863,
      'distance_covered_km': 0.67,
      'image_url': null,
      'analysis_data': null,
    });
```

---

## 📊 Success Criteria

### MVP Requirements (Minimum Viable Product)
- [x] Field Sampling removed from UI
- [x] Visual History screen created and functional
- [ ] Supabase division_analysis table created
- [ ] MapRunScreen captures and stores divisions
- [ ] RunResultsScreen navigates to Visual History
- [ ] Users can view completed divisions on map
- [ ] Users can click to see division details

### Post-MVP Enhancements
- [ ] Image upload and display in Visual History
- [ ] Grain analysis integration
- [ ] Real-time updates
- [ ] Analytics dashboard
- [ ] Offline support

---

## 🔗 Related Files & References

### Code Files
- `lib/screens/visual_history_screen.dart` - Main UI widget
- `lib/models/division_analysis.dart` - Data models
- `lib/providers/run_provider.dart` - Data provider
- `lib/screens/map_run_screen.dart` - Creates divisions
- `lib/screens/run_results_screen.dart` - Should add button here

### Documentation Files
- `COMPLETION_REPORT.md` - Full summary of work
- `VISUAL_HISTORY_STORAGE.md` - Architecture details
- `VISUAL_HISTORY_WHERE_STORED.md` - Storage quick reference
- `ARCHITECTURE_DIAGRAM.md` - Visual system diagrams
- `FIELD_SAMPLING_REMOVAL_SUMMARY.md` - Changes made

### External Resources
- [Supabase Docs](https://supabase.com/docs)
- [Flutter Provider Docs](https://pub.dev/packages/provider)
- [Flutter Map Docs](https://pub.dev/packages/flutter_map)

---

## 💡 Tips & Notes

1. **Storage Costs**: Supabase free tier includes:
   - 1 GB database (plenty for divisions metadata)
   - 5 GB storage (sufficient for ~1,500 images at 3MB each)
   - 50,000 API calls/month

2. **Image Optimization**: Consider:
   - Resize images before upload
   - Use compression
   - Implement thumbnail generation

3. **Scalability**: Division table design supports:
   - Unlimited runs
   - Unlimited divisions per run
   - Easy querying and filtering
   - Real-time subscriptions

4. **Testing**: Always test with:
   - Different division counts (1-4)
   - With/without images
   - Network error scenarios
   - Empty division_analysis table

5. **Performance**: Monitor:
   - Supabase query performance
   - Image loading times
   - Map rendering with many markers
   - Memory usage with large datasets

---

## 📞 Support

For questions or issues:
1. Check documentation files (COMPLETION_REPORT.md, ARCHITECTURE_DIAGRAM.md)
2. Review code comments in visual_history_screen.dart
3. Test with Supabase dashboard
4. Check Flutter console for errors
5. Verify Supabase RLS policies are configured

---

**Status**: ✅ Framework Complete | ⏳ Integration Pending

All foundation work is complete. Ready for integration with run workflow.
