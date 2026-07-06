# Architecture Documentation — Select Dashboard

## Overview

Select Dashboard follows **Clean Architecture** principles, dividing the codebase into three main layers: **Data**, **Domain**, and **Presentation**. This separation ensures that business logic is fully independent of UI and external services, making the codebase testable, maintainable, and scalable.

State management is handled via the **BLoC pattern** using `flutter_bloc`. Dependency injection is managed by `get_it`, registered in a single `injection_locator.dart` file.

---

## Layer Breakdown

### 1. Domain Layer (innermost — no dependencies)

The heart of the application. Contains pure Dart classes with zero framework dependencies.

**Entities** — plain data objects representing business concepts:
- `LoginEntity`, `UserEntity`, `RestaurantEntity`, `TableEntity`, `OrderEntity`, `ComboEntity`, etc.

**Repository interfaces** — abstract contracts defining what data operations are available:
- `AuthRepository`, `RestaurantRepository`, `MenuManagementRepository`, etc.

**Use Cases** — single-responsibility classes that execute one business operation each:
```
LoginUseCase         → POST /admin/auth/login
GetAllOrdersUseCase  → GET  /admin/orders/GetAll
CreateComboUseCase   → POST /admin/combos/Save
ToggleTableStatusUseCase → PATCH /admin/restaurantTables/ToggleActive
...
```

Each use case receives its repository via constructor injection and returns `Either<Failure, T>` (from `dartz`).

---

### 2. Data Layer (outermost — knows about APIs and local storage)

Implements the domain repository contracts.

**Models** — extend or implement entities; handle JSON serialization:
- `LoginModel`, `OrderModel`, `ComboModel`, `TaxTypeModel`, etc.
- Sub-models (e.g. `OrderItemModel`, `ModifierBriefModel`) are nested within their parent model

**Remote DataSources** — make HTTP calls via `ApiConsumer` (Dio wrapper):
- `AuthDataSource`, `MenuManagementDatasource`, `OrdersRemoteDatasource`, etc.
- Each datasource receives `ApiConsumer` and `CacheHelper` via DI

**Local DataSources** — read/write from `SharedPreferences` via `CacheHelper` (non-sensitive prefs such as theme and locale). The JWT is stored separately in encrypted secure storage via `CacheHelper.saveAuthToken()` / `getAuthToken()` / `deleteAuthToken()`.
- `ThemeLocalDatasource`

**Repository Implementations** — bridge domain interfaces with data sources:
- Catch exceptions, map them to `Failure` objects, return `Either<Failure, T>`

---

### 3. Presentation Layer (outermost — knows about Flutter)

**BLoCs and Cubits** — receive domain use cases, dispatch Events, emit States:
```
AuthBloc         → LoginUseCase, LogoutUseCase
CatalogBloc      → 7 use cases (categories + items)
OrderBloc        → GetAllOrdersUseCase, UpdateOrderStatusUseCase
TaxBloc          → 8 use cases (types + rules CRUD)
DrawerCubit      → manages sidebar open/close state
ThemeBloc        → GetThemeUseCase, SaveThemeUseCase
LanguageBloc     → locale switching
```

**Screens** — full-page widgets, each registered as a GoRouter route

**Widgets** — composable subcomponents within each screen

**Routes** — per-feature route helper files (e.g. `MenuManagementRoute`, `OrdersRoute`)

---

## Dependency Flow

```
Presentation  →  Domain  ←  Data
    │               │          │
  BLoC          UseCase    RepoImpl
  Screen        Repository  DataSource
  Widget        Entity      Model
```

The Domain layer is the only layer that neither imports Presentation nor Data.

---

## Dependency Injection

All registrations are in `lib/injection_locator.dart` using `get_it`.

| Registration Type                              | Used For                                            |
|------------------------------------------------|-----------------------------------------------------|
| `registerFactory`                              | BLoCs and Cubits (new instance per use)             |
| `registerLazySingleton`                        | Use cases, repositories, datasources, core services |
| `registerSingleton` / `registerSingletonAsync` | `SharedPreferences`, `CacheHelper`                  |

Initialization order in `init()`:
1. External (Dio, SharedPreferences, InternetConnection)
2. Core (NetworkInfo, LanguageInterceptor, ApiConsumer, CacheHelper)
3. BLoCs
4. Use Cases
5. Repositories
6. DataSources

`await sl.allReady()` is called at the end to ensure async singletons are fully initialized before the app starts.

---

## Navigation

Navigation is handled by `go_router` via `AppRouter`.

**Shell Route** wraps all authenticated screens inside `HomeShell`, which renders the sidebar (`NavigationRail`) and top bar.

**Auth Guard** is implemented as a `redirect` callback:
- On first load: checks `isLoggedIn` + `rememberMe` flags from cache
- If not logged in → redirect to `/login`
- If logged in but "Remember Me" was not checked → force logout on reload
- In-app navigation: standard logged-in/out guard

All page transitions use a **slide-up + fade** animation (400ms).

**Route Tree:**
```
/                         → redirect to /dashboard
/login                    → LoginScreen (outside shell)
/dashboard                → DashboardScreen
/tables                   → TablesScreen
/menu-management          → MenuManagementScreen
  /create-new-combo       → CreateNewComboScreen
  /edit-combo             → EditComboScreen
  /view-combo             → ViewComboScreen
/promotions               → PromotionsScreen
/orders                   → OrdersScreen
/taxes                    → TaxesScreen
  /rules/:taxTypeName     → TaxRulesScreen
/users                    → UsersScreen
/error-logs               → ErrorLogScreen
/settings                 → SettingsScreen
```

---

## Core Infrastructure

### API Consumer (`DioConsumer`)

Wraps Dio with:
- `LanguageInterceptor` — injects `Accept-Language` header based on current locale
- Auth token read from secure storage via `CacheHelper.getAuthToken()` and passed to API calls
- 401 handling — clears session and redirects to log in via `navigatorKey`
- Error mapping to `ServerException` and `Failure`

### Error Handling

```
ServerException / CacheException
         ↓
    Failure (ServerFailure / CacheFailure)
         ↓
    Either<Failure, T>  (returned by repository)
         ↓
    BLoC maps to BaseState<T> (loading / success / error)
```

### BaseState

A generic state class used across all BLoCs:
```dart
class BaseState<T> {
  final RequestState requestState;  // loading | success | error
  final T? data;
  final String? errorMessage;
}
```

### Responsive Layout

`responsive_framework` is used with four breakpoints (Mobile / Tablet / Desktop / 4K). `ResponsiveUtils` and `Dimens` helpers are used inside widgets to adapt layout per breakpoint.

---

## Feature List

| Feature         | BLoC(s)                                                              | Key Entities                                                        |
|-----------------|----------------------------------------------------------------------|---------------------------------------------------------------------|
| auth            | `AuthBloc`                                                           | `LoginEntity`                                                       |
| restaurants     | `RestaurantBloc`, `RestaurantDetailsBloc`, `SelectedRestaurantCubit` | `RestaurantEntity`                                                  |
| tables          | `TablesBloc`, `SectionsBloc`                                         | `TableEntity`, `SectionEntity`                                      |
| menu_management | `CatalogBloc`, `ModifierBloc`, `ComboBloc`                           | `ItemEntity`, `MainCategoryEntity`, `ModifierEntity`, `ComboEntity` |
| orders          | `OrderBloc`                                                          | `OrderEntity`, `OrderItemEntity`                                    |
| promotions      | `PromotionsBloc`, `PromotionItemsBloc`                               | `PromotionEntity`                                                   |
| taxes           | `TaxBloc`                                                            | `TaxTypeEntity`, `TaxRuleEntity`                                    |
| users           | `UserInfoBloc`, `UserManagementBloc`                                 | `UserEntity`                                                        |
| error_log       | `ErrorLogBloc`                                                       | `ErrorLogEntity`                                                    |
| settings        | `SettingsBloc`                                                       | —                                                                   |
| theme           | `ThemeBloc`                                                          | `ThemeEntity`                                                       |
| language        | `LanguageBloc`                                                       | `LanguageEntity`                                                    |
