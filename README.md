# Select Dashboard

A Flutter web admin dashboard for managing restaurant operations, built with Clean Architecture and BLoC state management.

---

## Overview

Select Dashboard is a comprehensive restaurant management platform that provides administrators with full control over:

- **Restaurants** — create and manage multiple restaurant branches
- **Tables** — floor plan management, sections, and reservations
- **Menu Management** — categories, items, modifiers, modifier groups, and combos
- **Orders** — real-time order tracking and status updates
- **Promotions** — campaign management with item targeting
- **Taxes** — tax types and rule configuration per restaurant
- **Users** — admin user management
- **Error Logs** — system-level error monitoring
- **Settings** — account settings and password management

---

## Tech Stack

| Layer                  | Technology                                    |
|------------------------|-----------------------------------------------|
| Framework              | Flutter (Web)                                 |
| Language               | Dart `^3.12.0`                                |
| State Management       | flutter_bloc + BLoC pattern                   |
| Navigation             | go_router                                     |
| HTTP Client            | Dio                                           |
| Local Storage          | shared_preferences                            |
| DI Container           | get_it                                        |
| Functional Programming | dartz (Either)                                |
| Localization           | easy_localization                             |
| Responsive Layout      | responsive_framework                          |
| Image Handling         | cached_network_image, image_picker            |
| Forms                  | flutter_form_builder, form_builder_validators |

---

## Getting Started

### Prerequisites

- Flutter SDK `^3.44.0`
- Dart SDK `3.12.0`
- A running instance of the Select backend API

### Installation

```bash
# Clone the repository
git clone https://m.alahmad1@bitbucket.org/likecard/select-frontend.git
cd select_dashboard

# Install dependencies
flutter pub get

# Run on web (development)
flutter run -d chrome

# Build for production
flutter build web --release
```

### Environment Configuration

The base API URL is configured in:

```
lib/core/databases/api/end_points.dart
```

Change the `baseUrl` constant to point to the changed backend:

```dart
static const String baseUrl = "https://select.sy/api";
```

---

## Project Structure

```
lib/
├── core/                         # Shared infrastructure
│   ├── blocs/                    # Global cubits (DrawerCubit)
│   ├── connection/               # Network connectivity
│   ├── databases/
│   │   ├── api/                  # Dio consumer, interceptors, endpoints
│   │   └── cache/                # SharedPreferences + secure JWT storage
│   ├── errors/                   # Failure, Exception, ErrorModel
│   ├── params/                   # Shared request parameter classes
│   ├── routes/                   # AppRouter, RouteNames, RoutePaths
│   ├── themes/                   # AppTheme, colors, text styles, radii
│   ├── translations/             # easy_localization generated files
│   ├── utils/                    # BaseState, helpers, responsive utils
│   └── widgets/                  # Shared UI components
│
├── features/                     # One folder per feature
│   ├── auth/
│   ├── dashboard/
│   ├── error_log/
│   ├── language/
│   ├── menu_management/
│   ├── orders/
│   ├── promotions/
│   ├── restaurants/
│   ├── settings/
│   ├── tables/
│   ├── taxes/
│   ├── theme/
│   └── users/
│
├── injection_locator.dart        # GetIt DI registration
├── providers.dart                # Global BLoC providers tree
└── main.dart                     # App entry point
```

Each feature follows the Clean Architecture structure:
```
feature/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── blocs/
    ├── routes/
    ├── screens/
    └── widgets/
```

---

## Localization

The app supports **English** and **Arabic** (RTL).

Translation files are located in `assets/translations/`. The app uses `easy_localization` with code-generated keys via `locale_keys.g.dart`.

---

## Responsive Breakpoints

| Name    | Range        |
|---------|--------------|
| MOBILE  | 0 – 600px    |
| TABLET  | 601 – 900px  |
| DESKTOP | 901 – 1200px |
| 4K      | 1201px+      |

---

## Authentication Flow

- JWT token-based authentication
- Token stored in encrypted secure storage (`flutter_secure_storage`) via `CacheHelper.saveAuthToken()` — not in plain `SharedPreferences`
- "Remember Me" support — session is cleared on browser reload if not checked
- Auth guard implemented via `GoRouter` redirect
- Automatic redirect to `/login` on token expiry (handled in `DioConsumer`)

---

## Fonts

| Font    | Usage                          |
|---------|--------------------------------|
| Baloo2  | Latin (English) interface text |
| Beiruti | Arabic interface text          |

---

## Development

Mohammad Alahmad

## Contact

✉ [eng.mma6@gmail.com](mailto:eng.mma6@gmail.com)
☎ +963 953423390

---

## License

Private — All rights reserved. Exa Company