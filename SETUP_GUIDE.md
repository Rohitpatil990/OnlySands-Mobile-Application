# OnlySands Mobile - Quick Setup Guide

## 🎯 Quick Start (3 Minutes)

### Option 1: Demo Mode (No Setup Required)
```bash
flutter pub get
flutter run
```
The app will automatically run in Demo Mode, generating sample data every 7 seconds.

### Option 2: With Supabase Backend

#### Step 1: Create Supabase Project
1. Go to [supabase.com](https://supabase.com) and create an account
2. Create a new project
3. Copy your project URL and anon key

#### Step 2: Set Up Database
1. In Supabase dashboard, go to **SQL Editor**
2. Open `supabase_seed.sql` from this project
3. Copy all contents and paste into SQL Editor
4. Click **Run** to create tables and seed data

#### Step 3: Enable Realtime
1. Go to **Database > Replication**
2. Enable replication for **events** table
3. This allows real-time crash/tilt notifications

#### Step 4: Run the App
```bash
flutter pub get

flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

## 📱 Google Maps Setup (Optional)

### Android
1. Get API key from [Google Cloud Console](https://console.cloud.google.com/)
2. Edit `android/app/src/main/AndroidManifest.xml`
3. Replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual key

### iOS
1. Edit `ios/Runner/AppDelegate.swift`
2. Add at the top:
```swift
import GoogleMaps

GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
```

## 🔧 Troubleshooting

### "No connection to database"
- **Solution**: Enable Demo Mode in Connect tab, or add Supabase credentials

### Build errors
```bash
flutter clean
flutter pub get
flutter run
```

### Maps not working
- Add Google Maps API key (see above)
- Maps are optional - app works without them

## 📊 Testing MPU6050 Events

Insert test events in Supabase SQL Editor:

```sql
-- Test tilt event
INSERT INTO public.events (event_type, angle)
VALUES ('tilt', 70.5);

-- Test crash event
INSERT INTO public.events (event_type, impact)
VALUES ('crash', 2.8);
```

Events should appear in the Dashboard screen immediately.

## ✅ Verification Checklist

- [ ] App runs without errors
- [ ] Dashboard shows statistics
- [ ] Database tab shows samples
- [ ] Search works
- [ ] Sample detail opens with image
- [ ] Demo Mode generates samples every 7 seconds
- [ ] Events appear in Dashboard (if using Supabase)

## 🎉 You're All Set!

The app is now ready to use. Check the main README.md for detailed documentation.
