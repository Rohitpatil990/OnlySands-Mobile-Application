# OnlySands Mobile App - Complete Feature Map

## 🏠 HOME SCREEN (Main Entry Point)

### Location: `lib/screens/home_screen.dart`

**Navigation Tabs at Bottom:**
```
┌─────────────────────────────────────┐
│     OnlySands Mobile                │
├─────────────────────────────────────┤
│                                     │
│   [Main Content Area]               │
│                                     │
├─────────────────────────────────────┤
│  🏠 Home │ 🔗 Connect │ 📊 Dashboard│  ← BOTTOM TABS
└─────────────────────────────────────┘
```

**Features on Home Tab:**
- Welcome message
- Statistics overview
- Recent activity
- Quick action buttons

---

## 🔗 CONNECT SCREEN

### Location: `lib/screens/connect_screen.dart`

**What it does:**
- Start a new field analysis run
- Select divisions (1-4)
- Input Point A & Point B coordinates
- Opens MapRunScreen for map-based selection

**UI Layout:**
```
┌─────────────────────────────────────┐
│  Connect                            │
├─────────────────────────────────────┤
│                                     │
│  [Coordinates Input Area]           │
│  • Point A (Latitude)               │
│  • Point A (Longitude)              │
│  • Point B (Latitude)               │
│  • Point B (Longitude)              │
│                                     │
│  [Divisions Selector]               │
│  🔢 Select divisions: [1] [2] [3]  │
│                                     │
│  [Buttons]                          │
│  [ Open Map ]  [ Start Run ]        │
│                                     │
└─────────────────────────────────────┘
```

---

## 🗺️ MAP RUN SCREEN

### Location: `lib/screens/map_run_screen.dart`

**What it does:**
- Shows interactive map (OpenStreetMap)
- Point A (Green marker) = Bot's GPS location (auto-loaded from Supabase)
- User taps to select Point B (Red marker)
- Shows distance calculation
- Displays equal-distance division waypoints (Blue markers)

**UI Layout:**
```
┌─────────────────────────────────────┐
│  Select Route A → B        ✓        │
├─────────────────────────────────────┤
│                                     │
│     [Interactive Map]               │
│     🟢 Point A (Bot GPS)           │
│     ─ route line ─                  │
│     🔵 Division 1                   │
│     🔵 Division 2                   │
│     🔵 Division 3                   │
│     ─ route line ─                  │
│     🔴 Point B (User tap)          │
│                                     │
├─────────────────────────────────────┤
│  [Info Panel]                       │
│  A: 19.10, 72.85                   │
│  B: 19.13, 72.90                   │
│  Distance: 2.67 km                 │
│  Divisions: [1][2][3][4]           │
│  [ Use ]                            │
│                                     │
└─────────────────────────────────────┘
```

**After selecting Point B:**
- Dialog appears asking "Select Number of Divisions"
- User can choose 1, 2, 3, or 4 divisions
- Shows total images = n+2 (start + divisions + end)

---

## 📊 DASHBOARD SCREEN

### Location: `lib/screens/dashboard_screen.dart`

**What it shows:**
- Statistics cards (Total Samples, Avg Grain Size, D-50, D-70)
- Connection status banner (Demo Mode / Connected / Offline)
- Recent events list from MPU6050 sensor

**UI Layout:**
```
┌─────────────────────────────────────┐
│  Dashboard                          │
├─────────────────────────────────────┤
│                                     │
│  [Connection Status Banner]         │
│  🟢 Connected to Supabase           │
│                                     │
│  [Statistics Cards - 2x2 Grid]      │
│  ┌──────────┬──────────┐            │
│  │ Samples  │ Grain    │            │
│  │   120    │ 0.25 mm  │            │
│  ├──────────┼──────────┤            │
│  │ D-50     │ D-70     │            │
│  │ 0.25 mm  │ 0.35 mm  │            │
│  └──────────┴──────────┘            │
│                                     │
│  [Recent Events]                    │
│  • Event 1 (timestamp)              │
│  • Event 2 (timestamp)              │
│  • Event 3 (timestamp)              │
│                                     │
└─────────────────────────────────────┘
```

---

## 🎯 RUN LIVE SCREEN

### Location: `lib/screens/run_live_screen.dart`

**What it shows:**
- Live progress during a field run
- Images captured counter (e.g., 3/5 images)
- Real-time statistics
- Progress bar

**UI Layout:**
```
┌─────────────────────────────────────┐
│  Run Live                           │
├─────────────────────────────────────┤
│                                     │
│  [Progress Section]                 │
│  Images: 3/5                        │
│  ▓▓▓░░ [Progress Bar]               │
│                                     │
│  [Live Stats]                       │
│  • Distance: 1.5 km                 │
│  • Time Elapsed: 12:34              │
│  • Avg Grain Size: 0.24 mm          │
│                                     │
│  [Image Thumbnails]                 │
│  📷 📷 📷 ⊘ ⊘                      │
│                                     │
│  [Stop Run Button]                  │
│  [ ⏹ Stop Run ]                     │
│                                     │
└─────────────────────────────────────┘
```

---

## 📋 RUN RESULTS SCREEN

### Location: `lib/screens/run_results_screen.dart`

**What it shows:**
- Final run summary
- All captured images
- Analysis results (D-50, D-70, grain distribution)
- Button to view Visual History

**UI Layout:**
```
┌─────────────────────────────────────┐
│  Run Results                        │
├─────────────────────────────────────┤
│                                     │
│  [Summary Section]                  │
│  Run ID: run_2025-12-10_...         │
│  Total Distance: 2.67 km            │
│  Total Images: 5                    │
│  Duration: 15:42                    │
│                                     │
│  [Analysis Results]                 │
│  D-50: 0.25 mm                      │
│  D-70: 0.35 mm                      │
│  Mean Diameter: 0.30 mm             │
│                                     │
│  [Image Gallery]                    │
│  📷 📷 📷 📷 📷                     │
│                                     │
│  [Action Buttons]                   │
│  [ 🗺️ View Visual History ]         │
│  [ 📊 Export Results ]              │
│                                     │
└─────────────────────────────────────┘
```

---

## 🎯 VISUAL HISTORY SCREEN ⭐ (NEW)

### Location: `lib/screens/visual_history_screen.dart`

**This is where the tabs are!**

**Top Section - AppBar with Two Tabs:**
```
┌─────────────────────────────────────┐
│  Field Analysis                     │
├─────┬───────────────────────────────┤
│ 🗺️ Analyze │ 📋 Visual History   │  ← TWO TABS HERE!
├─────────────────────────────────────┤
```

---

### TAB 1️⃣: ANALYZE (Map View)

**Shows interactive map with all divisions:**
```
┌─────────────────────────────────────┐
│  Field Analysis                     │
├─────┬───────────────────────────────┤
│ 🗺️ Analyze │ 📋 Visual History   │
├─────────────────────────────────────┤
│                                     │
│     [Interactive Map]               │
│                                     │
│     🟢 Point A (Start)              │
│     ─ route line ─                  │
│     🔵 Div 1 marker                 │
│     🔵 Div 2 marker                 │
│     🔵 Div 3 marker                 │
│     ─ route line ─                  │
│     🔴 Point B (End)                │
│                                     │
│  [Tap any marker to see details]    │
│                                     │
└─────────────────────────────────────┘
```

**Features:**
- ✅ Shows all completed divisions
- ✅ Click marker → Shows division details in modal
- ✅ Displays distance covered for each division
- ✅ Route line connecting points

---

### TAB 2️⃣: VISUAL HISTORY (List View)

**Shows scrollable list of all divisions:**
```
┌─────────────────────────────────────┐
│  Field Analysis                     │
├─────┬───────────────────────────────┤
│ 🗺️ Analyze │ 📋 Visual History   │
├─────────────────────────────────────┤
│                                     │
│  ┌─ Division 1                      │
│  │ 🔵 Division 1                    │
│  │    📏 0.67 km            📷      │ ← IMAGE ICON
│  │                                  │
│  ├─ Division 2                      │
│  │ 🔵 Division 2                    │
│  │    📏 1.33 km            📷      │
│  │                                  │
│  ├─ Division 3                      │
│  │ 🔵 Division 3                    │
│  │    📏 2.00 km            📷      │
│  │                                  │
│  ├─ Division 4                      │
│  │ 🔵 Division 4                    │
│  │    📏 2.67 km            📷      │
│  │                                  │
│  [Tap any to see full details]      │
│                                     │
└─────────────────────────────────────┘
```

**Features:**
- ✅ List of all completed divisions
- ✅ Division number in blue circle
- ✅ Distance covered from start
- ✅ Image icon (📷) if image captured
- ✅ Click any division → Opens modal with:
  - Full image (zoomable)
  - Division number
  - Distance covered
  - GPS coordinates (latitude/longitude)
  - Analysis data (D50, D70, grain metrics)

---

## 📱 COMPLETE APP NAVIGATION FLOW

```
Start App
    ↓
┌─────────────────────────┐
│   HOME SCREEN           │
│  (Bottom Tab Bar)       │
│ 🏠 Home | 🔗 Connect   │ 📊 Dashboard
│                         │
└────────────┬────────────┘
             │
             ├─→ 🏠 HOME TAB
             │   (Welcome, stats)
             │
             ├─→ 🔗 CONNECT TAB
             │   ├─ Enter coordinates
             │   ├─ Select divisions
             │   └─ [Open Map Button]
             │       ↓
             │   🗺️ MAP RUN SCREEN
             │   ├─ Shows Point A (bot GPS)
             │   ├─ User taps for Point B
             │   ├─ Shows distance
             │   ├─ Shows division waypoints
             │   └─ [Use Button]
             │       ↓
             │   📷 RUN LIVE SCREEN
             │   ├─ Capture images
             │   ├─ Live progress
             │   └─ [Stop Run Button]
             │       ↓
             │   📋 RUN RESULTS SCREEN
             │   ├─ Summary
             │   ├─ Analysis
             │   └─ [View Visual History Button]
             │       ↓
             │   🎯 VISUAL HISTORY SCREEN ⭐
             │   ├─ 🗺️ Analyze Tab (Map view)
             │   │   └─ Shows all divisions on map
             │   │
             │   └─ 📋 Visual History Tab (List view)
             │       └─ Shows all divisions in list
             │           └─ Click any → Full image & details
             │
             └─→ 📊 DASHBOARD TAB
                 ├─ Statistics
                 ├─ Connection status
                 └─ Recent events
```

---

## 🔍 WHERE TO FIND EACH FEATURE

| Feature | Location | File |
|---------|----------|------|
| 📍 **Home Screen** | Bottom tab bar | `lib/screens/home_screen.dart` |
| 🔗 **Connect Screen** | Bottom tab bar | `lib/screens/connect_screen.dart` |
| 📊 **Dashboard** | Bottom tab bar | `lib/screens/dashboard_screen.dart` |
| 🗺️ **Map (Point A & B selection)** | Open from Connect screen | `lib/screens/map_run_screen.dart` |
| 📷 **Run Live** | After using map | `lib/screens/run_live_screen.dart` |
| 📋 **Run Results** | After run completes | `lib/screens/run_results_screen.dart` |
| 🎯 **Visual History with Tabs** | Open from Run Results | `lib/screens/visual_history_screen.dart` |
| ├─ 🗺️ Analyze Tab | Tab 1 in Visual History | Lines 85-94 (TabBar) + `_buildMap()` |
| └─ 📋 Visual History Tab | Tab 2 in Visual History | Lines 95-111 (TabBarView) + `_buildDivisionsList()` |

---

## ✅ HOW TO ACCESS VISUAL HISTORY TABS

**Step-by-Step:**

1. **Open app** → Home screen appears
2. **Tap "Connect" tab** (bottom) → Connect screen
3. **Tap "Open Map" button** → Map screen opens
4. **Tap on map** → Select Point B
5. **Select divisions** → Dialog appears, choose 1-4
6. **Tap "Use" button** → Returns to Connect screen
7. **Tap "Start Run"** → Begins data collection
8. **After run completes** → Run Results screen
9. **Tap "View Visual History"** → **Visual History screen opens**
10. **NOW YOU SEE THE TABS:**
    - **🗺️ Analyze** - Shows map with division markers
    - **📋 Visual History** - Shows list of divisions with distance and images

---

## 📊 DATA STORAGE (Backend)

All division data stored in **Supabase** table: `division_analysis`
- ✅ Division number
- ✅ GPS coordinates (latitude, longitude)
- ✅ Distance covered
- ✅ Image URL (hyperlink to image)
- ✅ Analysis data (D50, D70, grain metrics)
- ✅ Timestamp

---

## 🎯 SUMMARY

**The Visual History Tabs are located at:**
- **File**: `lib/screens/visual_history_screen.dart`
- **Accessed from**: Run Results Screen → "View Visual History" button
- **Contains 2 tabs**:
  1. 🗺️ **Analyze** - Interactive map view with division markers
  2. 📋 **Visual History** - Scrollable list of completed divisions with images

When you run the app and complete a field run, you'll see the Visual History screen with both tabs available to switch between!
