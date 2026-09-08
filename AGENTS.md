# Lagos Konnect Mobile App - Agent Instructions

## Project Structure
```
lagoskonnect-mobile/
├── lib/
│   ├── main.dart              # App entry point
│   ├── app.dart               # MaterialApp + DI
│   ├── core/
│   │   ├── constants/         # Colors, dimensions, text styles, strings
│   │   └── theme/app_theme.dart
│   ├── models/                # Data models (News, Reel, User, etc.)
│   ├── services/              # API client, auth, storage, feature services
│   ├── widgets/               # Reusable UI components
│   └── pages/
│       ├── main_page.dart     # App shell with bottom nav
│       ├── app/               # Home, News, Reels, Chat, Notifications, Profile
│       └── auth/              # Login, Register, VerifyEmail, Setup2FA
├── assets/
│   ├── images/                # App images and icons
│   └── fonts/                 # Inter font family
└── .env                       # Environment config (gitignored)
```

## Commands
- **Analyze**: `flutter analyze`
- **Format**: `dart format lib/`
- **Run (dev)**: `flutter run`
- **Build (release)**: `flutter build apk --release` or `flutter build ios --release`

## API
- Base URL: `http://10.0.2.2:8000/server/api/v1` (Android emulator)
- Auth: JWT Bearer token via `Authorization` header
- Response format: `{ "data": ..., "meta": {...} }` for success, `{ "error": {"code": "...", "message": "..."} }` for errors

## Conventions
- Use `provider` for state management (ChangeNotifier for auth, Provider for services)
- All screens are stateful if they fetch data
- Use `AppDimensions`, `AppColors`, `AppTextStyles` constants
- Use `cached_network_image` for image loading
- Models follow `fromJson`/`toJson` pattern
