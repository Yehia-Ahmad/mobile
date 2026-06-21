# Kapomatic Mobile

Flutter migration of the Angular inventory, sales, customer, and e-commerce administration application in the repository root.

## Requirements

- Flutter 3.44 or newer
- Dart 3.12 or newer
- Android Studio/Xcode for the target platform
- A reachable Kapomatic backend API

## Setup

```bash
cd flutter_app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api/
```

`10.0.2.2` reaches the host machine from the Android emulator. For an iOS simulator use `http://127.0.0.1:5000/api/`; for a physical device use the development machine's LAN address. The URL must include the trailing `/`.

Production example:

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=https://example.com/api/
```

## Architecture

- `lib/core`: environment, routing, API client, global settings
- `lib/data/models`: normalized API models
- `lib/data/services`: Dio services and Riverpod providers
- `lib/features`: screens grouped by business feature
- `lib/shared/theme`: light/dark visual system migrated from Angular/Tailwind
- `lib/shared/widgets`: responsive shell, navigation, loading/error/empty states

API requests use the same endpoints and payload field names as Angular. If `access_token` exists in `SharedPreferences`, Dio sends it as a Bearer token. Angular's route guards and HTTP interceptors are disabled in the source application, so the Flutter app likewise does not force login.

## Validation

```bash
flutter analyze
flutter test
```

The application supports responsive phone/tablet layouts, light/dark mode, English/Arabic locale state, CRUD screens, sales forms, customer credit actions, reports, storefront settings, and image selection.
