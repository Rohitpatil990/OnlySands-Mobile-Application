# OnlySands Mobile v2.0

A Flutter application for sand-grain analysis with Supabase integration, real-time MPU6050 crash/tilt detection, and comprehensive data visualization.

## 🎯 Features

### Core Functionality
- **Supabase Integration**: Complete database service layer with offline fallback
- **Enhanced Analytics**: Display D-50, D-70, and location metrics
- **Real-time Events**: MPU6050 crash and tilt detection with live notifications
- **Demo Mode**: Generate mock samples every 7 seconds for testing
- **Infinite Scroll**: Smooth pagination for large datasets
- **Search Capability**: Filter samples by ID or location
- **Google Maps**: Interactive location visualization

### Screens
1. **Dashboard**: Statistics overview with total samples, avg grain size, D-50, D-70, and recent events
2. **Database**: Sample listing with search, infinite scroll, and pull-to-refresh
3. **Sample Detail**: Full HD image zoom, metrics panel, map view, share/download functionality
4. **Connect**: Demo mode toggle, connection status, and configuration instructions

## 📋 Prerequisites

- Flutter SDK (>=3.0.0)
- Dart (>=3.0.0)
- Android Studio / Xcode (for mobile development)
- Supabase account (optional, Demo Mode available)
- Google Maps API key (for map features)

## 🚀 Installation

### 1. Clone and Install Dependencies

```bash
cd onlysands_mobile
flutter pub get
```

### 2. Set Up Supabase (Optional)

If you want to use real Supabase backend:

1. Create a project at [supabase.com](https://supabase.com)
2. Run the SQL schema in your Supabase SQL Editor:
   ```bash
   # Copy content from supabase_seed.sql and run in Supabase SQL Editor
   ```
3. Enable Realtime for the `events` table:
   - Go to **Database > Replication**
   - Enable replication for `events` table

### 3. Configure Google Maps (Optional)

#### Android
Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
```

#### iOS
Edit `ios/Runner/AppDelegate.swift` and add:
```swift
GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
```

## ▶️ Running the App

### With Supabase Credentials

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

### Without Supabase (Demo Mode)

```bash
flutter run
```

The app will automatically detect missing credentials and enable Demo Mode.

## 🗂️ Project Structure

```
onlysands_mobile/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/
│   │   ├── sample.dart              # Sample data model
│   │   └── event.dart               # Sensor event model
│   ├── services/
│   │   ├── supabase_service.dart    # Supabase integration
│   │   └── demo_service.dart        # Demo mode generator
│   ├── providers/
│   │   └── app_provider.dart        # State management
│   ├── screens/
│   │   ├── home_screen.dart         # Main navigation
│   │   ├── dashboard_screen.dart    # Statistics dashboard
│   │   ├── database_screen.dart     # Sample listing
│   │   ├── sample_detail_screen.dart # Sample details
│   │   └── connect_screen.dart      # Settings
│   └── widgets/
│       ├── sample_card.dart         # Sample list item
│       ├── stat_card.dart           # Dashboard stat card
│       ├── event_list.dart          # Event list
│       └── sample_shimmer.dart      # Loading shimmer
├── android/                         # Android configuration
├── ios/                             # iOS configuration
├── assets/                          # Images and icons
├── supabase_seed.sql               # Database schema & seed data
├── pubspec.yaml                    # Dependencies
└── README.md                       # This file
```

## 📊 Data Models

### Sample Model
```json
{
  "id": "sample_001",
  "timestamp": "2025-12-01T10:00:00Z",
  "avg_grain_size": 1.25,
  "d50": 1.10,
  "d70": 1.40,
  "latitude": 19.0760,
  "longitude": 72.8777,
  "altitude": 14.0,
  "location": "Mumbai, Maharashtra, India",
  "image_url": "https://example.com/sample_001.jpg"
}
```

### Event Model
```json
{
  "id": 1,
  "event_type": "tilt",
  "angle": 65.5,
  "impact": null,
  "timestamp": "2025-12-09T10:30:00Z"
}
```

## 🔧 Configuration

### Environment Variables

The app uses `--dart-define` for configuration:

- `SUPABASE_URL`: Your Supabase project URL
- `SUPABASE_ANON_KEY`: Your Supabase anonymous key

### Demo Mode

Demo Mode automatically activates when Supabase credentials are not provided. Features:
- Generates new sample every 7 seconds
- Realistic grain size metrics (0.5 - 2.5 mm)
- Various Indian coastal locations
- D-50: 85-100% of average grain size
- D-70: 105-125% of average grain size

## 📱 Features in Detail

### 1. Database Screen
- **Search**: Filter by sample ID or location
- **Infinite Scroll**: Load more samples as you scroll
- **Pull-to-Refresh**: Update data with pull gesture
- **Sample Cards**: Show ID, location, timestamp, and metrics

### 2. Sample Detail Screen
- **Full Image**: Tap to view full-screen with zoom
- **Metrics Panel**: Avg, D-50, D-70 with color coding
- **Location Info**: Address, coordinates, altitude
- **Map View**: Interactive Google Maps marker
- **Actions**: Share and download buttons

### 3. Dashboard Screen
- **Statistics Cards**: Total samples, avg size, D-50, D-70
- **Connection Status**: Visual banner showing connection state
- **Recent Events**: Latest MPU6050 crash/tilt alerts
- **Refresh**: Pull-to-refresh for updated stats

### 4. Connect Screen
- **Demo Mode Toggle**: Enable/disable demo sample generation
- **Connection Status**: Visual feedback on Supabase connection
- **Configuration Guide**: Instructions for setup
- **About Section**: App version and information

## 🔔 MPU6050 Real-time Notifications

The app subscribes to Supabase Realtime for MPU6050 sensor events:

### Event Types
1. **Tilt Warning**: Triggered when bot tilts > 60°
   - Shows angle measurement
   - Orange warning indicator

2. **Crash Alert**: Triggered when impact > 2g
   - Shows impact force
   - Red alert indicator

### Backend Implementation (Raspberry Pi)
The backend should insert events into the `events` table:

```sql
INSERT INTO public.events (event_type, angle, impact)
VALUES ('tilt', 65.5, NULL);

INSERT INTO public.events (event_type, impact, angle)
VALUES ('crash', NULL, 2.8);
```

The mobile app will receive these in real-time and display notifications.

## 🛠️ Development

### Running in Development

```bash
# Hot reload enabled
flutter run

# With Supabase credentials
flutter run \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-key
```

### Building for Production

#### Android APK
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-key
```

#### iOS
```bash
flutter build ios --release \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-key
```

## 🧪 Testing

### Test Demo Mode
1. Run app without credentials
2. Navigate to Connect tab
3. Enable Demo Mode toggle
4. Check Database tab for auto-generated samples

### Test Supabase Integration
1. Set up Supabase with seed data
2. Run app with credentials
3. Verify samples load from database
4. Test search and pagination

### Test Real-time Events
1. Insert test event in Supabase:
   ```sql
   INSERT INTO events (event_type, angle)
   VALUES ('tilt', 70.0);
   ```
2. Check Dashboard for event notification

## 📦 Dependencies

### Core
- `supabase_flutter: ^2.5.0` - Supabase client
- `provider: ^6.1.2` - State management
- `google_fonts: ^6.2.1` - Typography

### UI Components
- `cached_network_image: ^3.3.1` - Image caching
- `photo_view: ^0.14.0` - Image zoom
- `shimmer: ^3.0.0` - Loading animations
- `flutter_spinkit: ^5.2.1` - Loading indicators

### Maps & Utilities
- `google_maps_flutter: ^2.6.1` - Map integration
- `intl: ^0.19.0` - Date formatting
- `share_plus: ^7.2.2` - Share functionality
- `url_launcher: ^6.2.5` - URL handling

## 🐛 Troubleshooting

### Issue: App shows "No Connection"
- **Solution**: Check if Supabase credentials are correct, or enable Demo Mode

### Issue: Maps not showing
- **Solution**: Add Google Maps API key in Android/iOS configuration

### Issue: Events not appearing
- **Solution**: Enable Realtime replication for `events` table in Supabase

### Issue: Build errors
- **Solution**: Run `flutter clean && flutter pub get`

## 📄 License

This project is part of the OnlySands sand analysis system.

## 👥 Support

For issues or questions:
1. Check this README thoroughly
2. Review the Supabase seed SQL file
3. Verify all configuration steps

## 🎉 Version History

### v2.0.0 (Current)
- ✅ Supabase integration with service layer
- ✅ D-50, D-70, Location metrics
- ✅ MPU6050 real-time crash/tilt detection
- ✅ Demo Mode with 7-second sample generation
- ✅ Enhanced UI with shimmer loading
- ✅ Infinite scroll and search
- ✅ Google Maps integration
- ✅ Share and download functionality

---

**Built with Flutter 💙 | Powered by Supabase ⚡**
