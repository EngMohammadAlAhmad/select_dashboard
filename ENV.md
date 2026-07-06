# Environment & Configuration Reference — Select Dashboard

There is no `.env` file in this project. All configuration is managed via Dart constants. This document describes every configurable value, where it lives, and what it controls.

---

## API Configuration

**File:** `lib/core/databases/api/end_points.dart`

| Constant            | Current Value           | Description                   |
|---------------------|-------------------------|-------------------------------|
| `EndPoints.baseUrl` | `https://select.sy/api` | Base URL for all API requests |

To switch environments, change `baseUrl`:

```dart
// Production
static const String baseUrl = "https://select.sy/api";

// Staging (example)
static const String baseUrl = "http://16.24.232.4:8000";

// Local development (example)
static const String baseUrl = "http://192.168.1.56:8000/api";
```

> These alternative URLs are commented out in the source file for reference.

---

## Cache Keys

**File:** `lib/core/utils/strings.dart`

These keys are used with `CacheHelper`:

| Key Constant              | Storage backend                                         | Purpose                                                 |
|---------------------------|---------------------------------------------------------|---------------------------------------------------------|
| `Strings.LOGGED_KEY`      | `SharedPreferences`                                     | Stores `'true'` when the user is authenticated          |
| `Strings.REMEMBER_ME_KEY` | `SharedPreferences`                                     | Stores `'true'` when "Remember Me" was checked at login |
| `Strings.TOKEN_KEY`       | `flutter_secure_storage` (encrypted, not plain text)    | Stores the JWT auth token via `saveAuthToken()`         |
| `Strings.LANGUAGE_KEY`    | `SharedPreferences`                                     | Stores the active locale code (`'en'` or `'ar'`)        |
| `Strings.THEME_KEY`       | `SharedPreferences`                                     | Stores the active theme type (`'light'` or `'dark'`)    |

On first launch after this change, any JWT previously saved in plain `SharedPreferences` is migrated automatically into secure storage and removed from `SharedPreferences`.

---

## Localization

**File:** `lib/main.dart` and `assets/translations/`

| Setting                   | Value                       |
|---------------------------|-----------------------------|
| Supported locales         | `en`, `ar`                  |
| Default / fallback locale | `en`                        |
| Translation files path    | `assets/translations/`      |
| Loader                    | `CodegenLoader` (generated) |

To add a new language:
1. Add a new `.json` file under `assets/translations/`
2. Add the `Locale` to `supportedLocales` in `main.dart`
3. Re-run `flutter pub run easy_localization:generate`

---

## Responsive Breakpoints

**File:** `lib/main.dart`

| Name      | Range            |
|-----------|------------------|
| `MOBILE`  | 0 – 600px        |
| `TABLET`  | 601 – 900px      |
| `DESKTOP` | 901 – 1200px     |
| `4K`      | 1201px and above |

---

## Theme

Theme preference is persisted locally via `ThemeLocalDatasource` and restored on app launch by `ThemeBloc`. The default is `ThemeType.light`.

**File:** `lib/core/themes/app_theme.dart`

---

## Assets

All assets are declared in `pubspec.yaml`:

| Path                   | Contents                                    |
|------------------------|---------------------------------------------|
| `assets/translations/` | Localization JSON files                     |
| `assets/fonts/`        | `Baloo2-Regular.ttf`, `Beiruti-Regular.ttf` |
| `assets/images/`       | Static images                               |
| `assets/icons/`        | SVG/PNG icon assets                         |

---

## Build & Run Commands

```bash
# Development
flutter run -d chrome

# Production web build
flutter build web --release

# Build with a custom base href (if deployed to a subdirectory)
flutter build web --release --base-href /dashboard/
```

---

## Notes for New Developers

- There is no `.env` file. To switch environments, edit `EndPoints.baseUrl` directly.
- If deploying behind a reverse proxy, ensure the API base URL and CORS headers are configured correctly on the backend.
- The app uses path-based URL strategy (`usePathUrlStrategy()`) — your web server must be configured to serve `index.html` for all routes (e.g. Nginx `try_files` directive).
