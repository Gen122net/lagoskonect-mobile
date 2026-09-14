# LagosKonnect — Mobile

Flutter client for LagosKonnect, the civic-engagement platform for Lagos
residents. It is the mobile counterpart of the production web app and talks to
the same PHP/MySQL REST API (`/server/api/v1`).

Currently targets **Android**. The web version remains the source of truth for
features and API behaviour.

---

## Requirements

| Tool | Version |
|---|---|
| Flutter | 3.47.x (stable), Dart 3.13+ |
| Android SDK | platform 34+ / build-tools 34+ |
| Android NDK | `28.2.13676358` (matches `flutter.ndkVersion`) |
| JDK | 17+ (the JDK bundled with Android Studio is fine) |

The NDK is required and Flutter will not auto-install it reliably on every
machine. If a build fails with `Package ndk not found` / a `sdkmanager` crash,
install it manually:

- Android Studio → **Settings → Languages & Frameworks → Android SDK → SDK Tools**
  → enable *Show Package Details* → **NDK (Side by side)** → `28.2.13676358`.
- Or unzip the [NDK r28c archive](https://developer.android.com/ndk/downloads)
  into `<sdk>/ndk/28.2.13676358/` (the folder's `source.properties` must read
  `Pkg.Revision = 28.2.13676358`).

---

## Setup

```bash
# 1. Environment file (git-ignored, but bundled as an asset — required)
cp assets/.env.example assets/.env
#    edit API_BASE_URL if you are not using production

# 2. Dependencies
flutter pub get

# 3. Generate the android/ project if it is missing from your checkout
flutter create --platforms=android --project-name lagoskonnect .

# 4. Run
flutter run -d <device-or-emulator>
```

`flutter devices` lists connected devices and running emulators.

---

## Configuration

All runtime config lives in `assets/.env` (loaded via `flutter_dotenv` in
`lib/main.dart`).

| Key | Purpose |
|---|---|
| `API_BASE_URL` | Base URL of the REST API, no trailing slash |

- **Production:** `https://lagoskonect.com/server/api/v1` (default)
- **Local backend + Android emulator:** `http://10.0.2.2:8000/server/api/v1`
  (`10.0.2.2` is the emulator's alias for the host machine)

`lib/main.dart` also hard-codes the production URL as a fallback if `.env` is
missing or empty.

> The mobile app is a native client, so CORS does not apply — it can call the
> live API directly. Be mindful that writes (posting, chat, registration, OTP)
> hit real production data and send real messages/emails. For heavy testing,
> point `API_BASE_URL` at a local or staging backend instead.

---

## Project structure

```
lib/
├── main.dart                 # Entry point, dependency wiring, .env load
├── app.dart                  # MaterialApp + provider setup
├── core/
│   ├── constants/            # Colors, dimensions, text styles, strings
│   └── theme/app_theme.dart  # ThemeData (Inter font family)
├── models/                   # Data models with fromJson/toJson
├── services/
│   ├── api_client.dart       # HTTP wrapper — returns ApiResponse<T> { data | error }
│   ├── auth_service.dart     # Token lifecycle (ChangeNotifier)
│   ├── storage_service.dart  # flutter_secure_storage + shared_preferences
│   └── *_service.dart        # One per feature (news, reels, chat, …)
├── pages/
│   ├── auth/                 # Login, register, OTP, 2FA
│   └── app/                  # News, reels, chat list, notifications, profile
└── widgets/                  # Shared UI (buttons, avatar, nav bar, cards)
```

### API contract

Every service method is async and returns an `ApiResponse<T>` that is either
`{ data }` or `{ error: ApiError }` — it never throws. Responses follow the
shared envelope:

```jsonc
{ "data": ... }                                  // success
{ "data": [...], "meta": { "page": 1, ... } }    // paginated
{ "error": { "code": "...", "message": "..." } } // error
```

Protected endpoints take `Authorization: Bearer <jwt>`. A `401` with code
`UNAUTHENTICATED` / `TOKEN_EXPIRED` clears the local session.

---

## Commands

| Task | Command |
|---|---|
| Run (debug) | `flutter run -d <device>` |
| Analyze | `flutter analyze` |
| Format | `dart format lib/` |
| Debug APK | `flutter build apk --debug` |
| Release APK | `flutter build apk --release` |
| Clean (fixes stale Gradle state) | `flutter clean` |

Built APKs land in `build/app/outputs/flutter-apk/`.

---

## Dependencies

Active plugins used by the app:

`http`, `provider`, `flutter_dotenv`, `shared_preferences`,
`flutter_secure_storage`, `cached_network_image`, `intl`, `video_player`,
`chewie`.

`file_picker`, `connectivity_plus`, `image_picker`, `emoji_picker_flutter` and
`path_provider` were removed — their pinned versions do not build against the
current Android Gradle Plugin and nothing in `lib/` imported them. Re-add current
versions (`flutter pub add <name>`) when the features that need them are built.

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| `No supported devices` / emulator not listed | `android/` folder missing — run `flutter create --platforms=android .` |
| `Package ndk not found` / `sdkmanager.bat` exit `-1073740791` | Install NDK `28.2.13676358` manually (see Requirements) |
| `unable to locate asset entry ... assets/fonts/Inter-*.ttf` | Inter font files missing from `assets/fonts/` |
| `unable to locate asset entry ... assets/.env` | `cp assets/.env.example assets/.env` |
| Gradle task fails on `syncDebugLibJars` / `Failed to create MD5 hash` | `flutter clean`, then rebuild |
| App shows `NETWORK_ERROR` | Check `API_BASE_URL`; on emulator use `10.0.2.2`, not `localhost` |
