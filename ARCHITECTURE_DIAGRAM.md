# Visual History Architecture Diagram

## System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                     OnlySands Mobile App                         │
└─────────────────────────────────────────────────────────────────┘

┌──────────────────────────┐
│   MapRunScreen           │
│  ┌────────────────────┐  │
│  │ Point A (Bot GPS)  │  │ ← Fetched from Supabase bot_location
│  │ Point B (User Tap) │  │ ← User selects on map
│  │ Divisions (1-4)    │  │ ← User input
│  └────────────────────┘  │
│         │ │ │            │
│    Calculate equal       │
│    distance waypoints    │
│         │ │ │            │
│    Display on map        │
│         │                │
└────────────┬─────────────┘
             │
        User captures
        image at each
        division
             │
┌────────────▼─────────────────────────────┐
│  Image Upload & Processing               │
│  ┌──────────────────────────────────────┐│
│  │ Firebase/Supabase Storage            ││
│  │ Returns: image_url                   ││
│  └──────────────────────────────────────┘│
│  ┌──────────────────────────────────────┐│
│  │ Grain Analysis (D50, D70, etc.)      ││
│  │ Returns: analysis_data (JSON)        ││
│  └──────────────────────────────────────┘│
└────────────┬─────────────────────────────┘
             │
┌────────────▼─────────────────────────────┐
│  DivisionAnalysis Record Created         │
│  ┌──────────────────────────────────────┐│
│  │ {                                    ││
│  │   runId: 'run_2025-12-10_...'       ││
│  │   division_number: 1                 ││
│  │   latitude: 19.103                   ││
│  │   longitude: 72.863                  ││
│  │   distance_covered_km: 0.67          ││
│  │   image_url: 'https://storage/...'  ││
│  │   analysis_data: {                   ││
│  │     d50: 0.25,                       ││
│  │     d70: 0.35,                       ││
│  │     ...                              ││
│  │   }                                  ││
│  │ }                                    ││
│  └──────────────────────────────────────┘│
└────────────┬─────────────────────────────┘
             │
┌────────────▼─────────────────────────────────────────┐
│        ☁️ SUPABASE CLOUD DATABASE                    │
│                                                      │
│  division_analysis Table                            │
│  ┌────────┬──────────┬────────────┬──────────────┐  │
│  │ run_id │ div_num  │ location   │ image_url    │  │
│  ├────────┼──────────┼────────────┼──────────────┤  │
│  │ run_1  │    0     │ (19.1,...)│ null         │  │
│  │ run_1  │    1     │ (19.103..)│ https://...  │  │
│  │ run_1  │    2     │ (19.107..)│ https://...  │  │
│  │ run_1  │    3     │ (19.11...)│ https://...  │  │
│  │ run_1  │    4     │ (19.113..)│ null         │  │
│  └────────┴──────────┴────────────┴──────────────┘  │
│                                                      │
│  [Persistent, Backed Up, Multi-Device Accessible]   │
└────────────┬────────────────────────────────────────┘
             │
             │ RunProvider.fetchDivisionAnalyses(runId)
             │
┌────────────▼──────────────────────────────────────┐
│  VisualHistoryScreen                              │
│  ┌──────────────────────────────────────────────┐│
│  │  Map View                                    ││
│  │  ─────────────────────────────────────────   ││
│  │  🟢 Point A (start)                         ││
│  │  ─ route line ─                             ││
│  │  🔵 Div 1 @ 0.67km        🔵 = clickable    ││
│  │  🔵 Div 2 @ 1.33km                          ││
│  │  🔵 Div 3 @ 2.00km                          ││
│  │  ─ route line ─                             ││
│  │  🔴 Point B (end)                           ││
│  └──────────────────────────────────────────────┘│
│  ┌──────────────────────────────────────────────┐│
│  │  List View                                   ││
│  │  ─────────────────────────────────────────   ││
│  │  [1] Division 1      0.67 km   📷 clickable ││
│  │  [2] Division 2      1.33 km   📷 clickable ││
│  │  [3] Division 3      2.00 km   📷 clickable ││
│  │                                              ││
│  │  Click any item → Modal with:                ││
│  │  • Full image (zoom-able)                    ││
│  │  • Exact coordinates                         ││
│  │  • Distance from start                       ││
│  │  • Analysis metrics                          ││
│  └──────────────────────────────────────────────┘│
└────────────────────────────────────────────────────┘
```

---

## Data Model Relationships

```
┌─────────────────────────────────────────────────────────────────┐
│                     Supabase Tables                               │
└─────────────────────────────────────────────────────────────────┘

runs Table                      division_analysis Table
┌──────────────────────────┐    ┌──────────────────────────────┐
│ id (UUID) ◄──────────────┼────│ run_id (UUID) [FK]           │
│ user_id                  │    │ division_number (INT)        │
│ created_at               │    │ latitude (DOUBLE)            │
│ divisions (INT)          │    │ longitude (DOUBLE)           │
│ total_distance_km        │    │ distance_covered_km (DOUBLE) │
│ avg_d50, avg_d70         │    │ image_url (TEXT)             │
└──────────────────────────┘    │ analysis_data (JSONB)        │
                                │ created_at (TIMESTAMP)       │
                                └──────────────────────────────┘
        1:N relationship (One run has many divisions)
```

---

## State Management Flow

```
┌──────────────────────────────────────────────┐
│         RunProvider (State Management)         │
│  ┌────────────────────────────────────────┐  │
│  │ Properties:                            │  │
│  │ • currentRun: Run?                     │  │
│  │ • images: List<RunImage>               │  │
│  │ • expected: int (divisions + 2)        │  │
│  │ • _channel: RealtimeChannel?           │  │
│  └────────────────────────────────────────┘  │
│  ┌────────────────────────────────────────┐  │
│  │ Methods:                               │  │
│  │ • startRun()                           │  │
│  │ • fetchDivisionAnalyses(runId)  ← NEW │  │
│  │ • disposeRun()                         │  │
│  │ • average(), avgD50, avgD70            │  │
│  └────────────────────────────────────────┘  │
└──────────────────────────────────────────────┘
           │
           │ Used by
           ▼
┌──────────────────────────────────────────────┐
│    VisualHistoryScreen (UI)                  │
│  ┌────────────────────────────────────────┐  │
│  │ initState:                             │  │
│  │ • runProvider.fetchDivisionAnalyses() │  │
│  │   → List<DivisionAnalysis>             │  │
│  └────────────────────────────────────────┘  │
│  ┌────────────────────────────────────────┐  │
│  │ build:                                 │  │
│  │ • Render map with markers               │  │
│  │ • Render list with divisions            │  │
│  │ • Handle user interactions              │  │
│  └────────────────────────────────────────┘  │
└──────────────────────────────────────────────┘
```

---

## User Interaction Flow

```
START: Run Completed, Results Shown
    │
    ▼
┌─────────────────────────────────────┐
│  User taps "View Visual History"    │
│  (Button on RunResultsScreen)       │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│  VisualHistoryScreen Initialized    │
│  └─ fetchDivisionAnalyses(runId)   │
│     └─ Queries Supabase            │
│        └─ Returns List<Division>   │
└──────────────┬──────────────────────┘
               │
               ▼
        ┌──────────────────┐
        │  User views map  │
        └────────┬─────────┘
                 │
      ┌──────────┴──────────┐
      ▼                     ▼
┌──────────────────┐  ┌──────────────────┐
│ Taps on marker   │  │ Clicks list item │
│ (division 1)     │  │ (division 2)     │
└────────┬─────────┘  └────────┬─────────┘
         │                     │
         └──────────┬──────────┘
                    ▼
        ┌─────────────────────────┐
        │  Show Division Modal    │
        │  ┌───────────────────┐  │
        │  │ Division 1        │  │
        │  │ Distance: 0.67 km │  │
        │  │ Lat: 19.103       │  │
        │  │ Lng: 72.863       │  │
        │  │                   │  │
        │  │ [Image Display]   │  │
        │  │ (clickable)       │  │
        │  └───────────────────┘  │
        └────────┬────────────────┘
                 │
      ┌──────────┴──────────┐
      ▼                     ▼
┌──────────────────┐  ┌──────────────────┐
│ Click image      │  │ Close modal      │
│ → Fullscreen     │  │                  │
└──────────────────┘  └──────────────────┘
```

---

## Data Transformation Pipeline

```
MapRunScreen
├─ Point A: LatLng(19.10, 72.85)
├─ Point B: LatLng(19.13, 72.90)
└─ Divisions: 3
   │
   ├─ Calculate total distance: 2.67 km
   │
   ├─ Generate waypoints:
   │  ├─ Div 0: (19.100, 72.850) @ 0.00 km
   │  ├─ Div 1: (19.103, 72.863) @ 0.67 km
   │  ├─ Div 2: (19.107, 72.877) @ 1.33 km
   │  ├─ Div 3: (19.110, 72.890) @ 2.00 km
   │  └─ Div 4: (19.113, 72.903) @ 2.67 km
   │
   └─ For each waypoint:
      ├─ User navigates to location
      ├─ User captures image
      ├─ Image uploaded → returns URL
      ├─ Grain analysis → returns JSON
      │
      └─ Create DivisionAnalysis:
         {
           runId: "run_...",
           division_number: 1,
           location: LatLng(19.103, 72.863),
           distance_covered_km: 0.67,
           image_url: "https://...",
           analysis_data: { d50: 0.25, ... },
           timestamp: DateTime.now()
         }
         │
         └─ Insert into Supabase division_analysis table
            │
            └─ VisualHistoryScreen reads table
               └─ Displays on map with hyperlinks
```

---

## Storage Capacity Estimate

```
Per Division:
├─ Metadata (JSON record): ~500 bytes
├─ Image file (avg): 3 MB
└─ Analysis data (JSON): ~100 bytes
                        ─────────────
Total per division: ~3.0 MB

For 1 Run with 5 divisions (0-4):
├─ Metadata: 5 × 500 b = 2.5 KB
├─ Images: 5 × 3 MB = 15 MB
└─ Analysis: 5 × 100 b = 500 bytes
                        ─────────
Total: ~15 MB

Cost per month (1 user, 10 runs):
├─ Database: ~25 KB = negligible
├─ Storage: 10 runs × 15 MB = 150 MB (~$0.03/month)
└─ Bandwidth: ~$0.1-0.2/month
              ─────────────────
Total: ~$0.30/month per user

Supabase Free Tier Includes:
✅ 1 GB database (15 MB = 1.5% usage)
✅ 5 GB storage (150 MB = 3% usage)
✅ 50,000 API calls/month (plenty)
```

This architecture ensures scalable, persistent, multi-user accessible storage for Visual History data.
