# 📂 OnlySands Mobile - All Files & Features Overview

## Project Structure

```
lib/
├── main.dart                          ← App entry point
├── screens/                           ← All UI screens
│   ├── home_screen.dart               🏠 Home screen
│   ├── connect_screen.dart            🔗 Connect/configuration screen
│   ├── map_run_screen.dart            🗺️ Map selection screen
│   ├── run_live_screen.dart           📷 Live run progress
│   ├── run_results_screen.dart        📋 Run results & summary
│   ├── visual_history_screen.dart     🎯 VISUAL HISTORY WITH TABS ⭐
│   ├── dashboard_screen.dart          📊 Statistics dashboard
│   ├── database_screen.dart           💾 Database view
│   ├── field_sampling_screen.dart     🗑️ (Orphaned - not used)
│   └── sample_detail_screen.dart      🔍 Sample details
├── models/                            ← Data models
│   ├── event.dart                     Event model
│   ├── sample.dart                    Sample model
│   ├── run.dart                       Run model
│   ├── run_image.dart                 Run image model
│   ├── division_analysis.dart         📊 Division data model ⭐
│   └── [other models]
├── providers/                         ← State management
│   ├── app_provider.dart              App-wide state
│   ├── run_provider.dart              Run state (with divisions) ⭐
│   └── sample_provider.dart           Sample state
├── services/                          ← Business logic
│   ├── supabase_service.dart          Supabase integration
│   ├── api_service.dart               API calls
│   ├── demo_service.dart              Demo mode
│   └── [other services]
└── widgets/                           ← Reusable UI components
    ├── stat_card.dart                 Statistics card widget
    ├── event_list.dart                Events list widget
    └── [other widgets]

assets/
├── icons/                             App icons
└── images/                            App images

android/                               Android configuration
ios/                                   iOS configuration
```

---

## 🎯 VISUAL HISTORY SCREEN FILES

### Main File
- **`lib/screens/visual_history_screen.dart`** (376 lines)
  - Contains the entire Visual History screen with tabs
  - **TabBar** (Lines 78-94) - The two tabs at top
  - **TabBarView** (Lines 95-111) - Tab content switcher
  - **_buildMap()** (Lines 115-190) - Analyze tab content
  - **_buildDivisionsList()** (Lines 214-266) - Visual History tab content

### Supporting Files
- **`lib/models/division_analysis.dart`** - Data model for divisions
- **`lib/providers/run_provider.dart`** - Contains `fetchDivisionAnalyses()` method

---

## 📱 All Screens & Their Files

| Screen | File | Purpose |
|--------|------|---------|
| 🏠 **Home** | `home_screen.dart` | Welcome, stats, activity |
| 🔗 **Connect** | `connect_screen.dart` | Start new run, coordinates, divisions |
| 🗺️ **Map Run** | `map_run_screen.dart` | Select Point A & B, show divisions |
| 📷 **Run Live** | `run_live_screen.dart` | Live progress, image counter |
| 📋 **Run Results** | `run_results_screen.dart` | Summary, analysis, results |
| 🎯 **Visual History** | `visual_history_screen.dart` | **TABS: Analyze + Visual History** ⭐ |
| 📊 **Dashboard** | `dashboard_screen.dart` | Stats, connection, events |
| 💾 **Database** | `database_screen.dart` | Database viewer |
| 🔍 **Sample Detail** | `sample_detail_screen.dart` | Individual sample view |

---

## 🔄 Data Models (models/)

| Model | File | Purpose |
|-------|------|---------|
| Event | `event.dart` | Sensor events |
| Sample | `sample.dart` | Grain samples |
| Run | `run.dart` | Field run session |
| RunImage | `run_image.dart` | Images in a run |
| **DivisionAnalysis** | `division_analysis.dart` | **Division-level data** ⭐ |

---

## 🛠️ State Providers (providers/)

| Provider | File | Manages |
|----------|------|---------|
| AppProvider | `app_provider.dart` | Global app state, samples, connection |
| **RunProvider** | `run_provider.dart` | **Run state + `fetchDivisionAnalyses()`** ⭐ |
| SampleProvider | `sample_provider.dart` | Sample operations |

---

## 🌐 Services (services/)

| Service | File | Purpose |
|---------|------|---------|
| SupabaseService | `supabase_service.dart` | Database integration |
| ApiService | `api_service.dart` | REST API calls |
| DemoService | `demo_service.dart` | Demo mode data |

---

## 🧩 Reusable Widgets (widgets/)

| Widget | File | Purpose |
|--------|------|---------|
| StatCard | `stat_card.dart` | Statistics display card |
| EventList | `event_list.dart` | List of events |

---

## 📊 Complete Feature Checklist

### ✅ Implemented Features

**Navigation & Screens:**
- ✅ Home screen with stats
- ✅ Connect screen for run setup
- ✅ Map screen for Point A & B selection
- ✅ Run Live screen with progress
- ✅ Run Results screen
- ✅ **Visual History screen with 2 tabs** ⭐
- ✅ Dashboard with statistics
- ✅ Database viewer

**Functionality:**
- ✅ Supabase integration
- ✅ Point A (bot GPS) auto-loading
- ✅ Point B (user tap) selection
- ✅ Equal-distance division calculation
- ✅ Division marker display on map
- ✅ Real-time Supabase queries
- ✅ Provider-based state management
- ✅ **Division data model (DivisionAnalysis)** ⭐
- ✅ **Visual History tabs (Analyze + List)** ⭐

**Data Storage:**
- ✅ Supabase database integration
- ✅ Division analysis table structure
- ✅ Image URL hyperlinks
- ✅ Analysis data (D50, D70, grain metrics)

---

## 🔗 Navigation Paths

```
Main App Entry
    ↓
HomeScreen (3-tab bottom navigation)
├─→ Home Tab (home_screen.dart)
├─→ Connect Tab (connect_screen.dart)
│   └─→ Map Screen (map_run_screen.dart)
│       └─→ Run Live (run_live_screen.dart)
│           └─→ Run Results (run_results_screen.dart)
│               └─→ Visual History (visual_history_screen.dart) ⭐
│                   ├─ Tab 1: Analyze (Map view)
│                   └─ Tab 2: Visual History (List view)
└─→ Dashboard Tab (dashboard_screen.dart)
```

---

## 🎯 Key Features by Location

| Feature | File | Type |
|---------|------|------|
| Bottom Navigation | `home_screen.dart` | UI |
| Field Run Workflow | `connect_screen.dart` | Logic |
| Map with Divisions | `map_run_screen.dart` | UI/Logic |
| Division Data Model | `division_analysis.dart` | Data |
| Division Fetching | `run_provider.dart` | Logic |
| **Visual History Tabs** | `visual_history_screen.dart` | **UI** ⭐ |
| Analyze Tab (Map) | `visual_history_screen.dart` | **UI** ⭐ |
| Visual History Tab (List) | `visual_history_screen.dart` | **UI** ⭐ |
| Division Details Modal | `visual_history_screen.dart` | **UI** ⭐ |
| Image Display | `visual_history_screen.dart` | **UI** ⭐ |

---

## 📈 Code Statistics

| Category | Count |
|----------|-------|
| Screen files | 9 |
| Model files | 6+ |
| Provider files | 3 |
| Service files | 3 |
| Widget files | 2+ |
| Total Dart files | 25+ |
| Lines in visual_history_screen.dart | 376 |

---

## 🚀 How to Navigate the App

### From Home Screen:

**To use Map & Run workflow:**
```
🏠 Home → 🔗 Connect → [Open Map] → 🗺️ Map → [Start Run] → 📷 Run Live → [Stop] → 📋 Results → [View Visual History] → 🎯 Visual History ⭐
```

**To check stats:**
```
🏠 Home → 📊 Dashboard
```

**To view specific samples:**
```
🏠 Home → 🔍 Sample Detail
```

---

## 💾 Database Tables

### Supabase Tables Used

| Table | Purpose |
|-------|---------|
| `bot_location` | Bot's GPS locations |
| `runs` | Field run sessions |
| `run_images` | Images captured during runs |
| **`division_analysis`** | **Division-level data (location, distance, images)** ⭐ |
| `samples` | Grain samples |
| `events` | Sensor events |

---

## 🎨 Design Pattern

The app uses:
- **Provider Pattern** - State management with `ChangeNotifier`
- **Screen/Route Pattern** - Navigation between screens
- **Model-Service-Provider** - Data flow architecture
- **TabBar/TabView Pattern** - Visual History tabs ⭐

---

## 📝 Summary

**Total Screens:** 9
- 3 main bottom-tab screens (Home, Connect, Dashboard)
- 5 workflow screens (Map, Run Live, Results, Visual History, Detail)
- 1 database viewer

**Key Feature:** Visual History with 2 tabs (Analyze + List)
- Located in: `visual_history_screen.dart`
- Accessed from: Run Results screen
- Shows: Divisions on map and in list with images

**Databases:** Supabase (cloud)
- Stores divisions, runs, images, analysis
- Real-time queries with timeouts
- Persistent storage with backups
