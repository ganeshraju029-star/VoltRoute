# VoltRoute Mobile — Flutter App

Smart EV Trip Planner for Android & iOS, sharing the same Firebase backend as the web app.

## Quick Start

### 1. Install Flutter
Download from https://flutter.dev/docs/get-started/install/windows
Then verify: `flutter doctor`

### 2. Connect Firebase (CRITICAL — do this first)
```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=voltroute-e972a
```
This auto-fills `lib/firebase_options.dart` with real API keys.

### 3. Add Google Maps API Key
In `android/app/src/main/AndroidManifest.xml`, replace:
```
REPLACE_WITH_GOOGLE_MAPS_API_KEY
```
Get key from: https://console.cloud.google.com → APIs → Maps SDK for Android

### 4. Install dependencies
```bash
flutter pub get
```

### 5. Run
```bash
# Android (with emulator or device connected)
flutter run

# Build APK
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

## Architecture
- **State**: Riverpod
- **Navigation**: go_router (Stack + Bottom Tabs)
- **Backend**: Firebase Realtime Database (same as web)
- **Maps**: google_maps_flutter
- **Routing**: OSRM (free, same as web)
- **Geocoding**: Nominatim (free, same as web)
- **Voice**: speech_to_text

## Screens
| Screen | Route |
|--------|-------|
| Splash | `/splash` |
| Login | `/login` |
| Signup | `/signup` |
| Home | `/home` |
| Trip Planner | `/trip` |
| Map + Results | `/map` |
| Stations | `/stations` |
| Bill Details | `/billing` |
| History | `/history` |
| Profile | `/profile` |

## Data Flow
All data reads/writes go to `voltroute-e972a` Firebase RTDB:
- `users/{uid}/trips` — trip history
- `users/{uid}/vehicles` — saved vehicles
- `users/{uid}` — profile
