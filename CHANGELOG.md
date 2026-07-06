Changelog — Select Dashboard
All notable changes to this project are documented here.
Format follows Keep a Changelog.
Versioning follows Semantic Versioning.
---
[Unreleased]
Changed
JWT auth token persistence moved from plain `SharedPreferences` to encrypted `flutter_secure_storage` via `CacheHelper.saveAuthToken()` / `getAuthToken()` / `deleteAuthToken()`, with automatic migration of existing sessions
---
[1.0.0] — 2025
Added
Core Infrastructure
Clean Architecture project scaffold (Data / Domain / Presentation per feature)
GetIt dependency injection via `injection\_locator.dart`
Dio HTTP client with `DioConsumer` wrapper, auth token interceptor, and 401 auto-logout
`CacheHelper` wrapper over SharedPreferences for local persistence
`NetworkInfo` connectivity check using `internet\_connection\_checker\_plus`
`BaseState<T>` generic state class (loading / success / error) for all BLoCs
`handleRepositoryCall` utility for uniform Either-based error propagation
`easy\_localization` integration with English and Arabic support (RTL)
`responsive\_framework` integration with Mobile / Tablet / Desktop / 4K breakpoints
Custom theme system (`AppTheme`, `AppColors`, `AppTextStyles`, `AppRadius`) with dark mode support
`GoRouter`-based navigation with shell route, auth guard, and "Remember Me" session logic
Slide-up + fade page transition animations (400ms)
Global `DrawerCubit` for sidebar open/close state
`ThemeBloc` with persisted theme preference
`LanguageBloc` with persisted locale preference
Auth Feature
Login screen with email/password fields
JWT token stored securely on successful login (encrypted storage, not plain text)
"Remember Me" toggle — clears session on browser reload if unchecked
Logout use case with cache clear
Language selector on login screen
Restaurants Feature
Restaurant list screen with card and list view switcher
Restaurant details screen with editable fields
Add / Update restaurant dialogs
`SelectedRestaurantCubit` — tracks the currently active restaurant across features
Tables Feature
Tables grid view with status indicators (active / inactive / reserved)
Section-based filtering via `SectionsBloc`
Add table dialog, delete table confirmation
Table details side drawer
Reserve table flow with `AddReservationDrawer`
Table status filter bar
Menu Management Feature
Catalog tab: category sidebar + item grid, add category/item dialogs, toggle active, delete item
Modifiers tab: modifier groups list, modifier options table, add group/modifier dialogs, toggle active, delete group
Combos tab: combos list with search and filter, combo detail panel, create/edit/view combo screens with step builder (min/max, item picker)
Orders Feature
Orders list with card and list layout
Order status update (confirm / cancel / complete)
Payment badge per order
Empty state and loading shimmer
Promotions Feature
Promotions table with pagination
Add promotion campaign dialog with item selection
Toggle promotion active status
Delete promotion
Taxes Feature
Tax types list with CRUD operations
Tax rules screen (nested under each tax type)
Create / Edit / Delete dialogs for both types and rules
Users Feature
User list with shimmer loading
Add user dialog
Current user info fetched on app start via `UserInfoBloc`
Error Logs Feature
Error log screen with paginated list from backend
Settings Feature
Change password dialog
---
Planned / Future
Dashboard analytics charts (revenue, orders over time)
Export reports to PDF / CSV
Push notification support
Role-based access control per screen
Unit and widget test coverage