# Flutter File Share - Stacked + Neumorphic

A production-ready Flutter project File Share built on **Stacked architecture** (MVVM) with **flutter_neumorphic_plus** theming. Clone it, configure Firebase, and start building - every essential service, component, and pattern is already wired.

## What You Get

- Full authentication flow (email/password + Google Sign-In)
- Reactive connectivity monitoring with global offline banner
- Session management with auto-expiry and restore
- 14 reusable UI components (Neumorphic-styled)
- 16 injectable services (all registered via GetIt)
- Multi-environment configuration (dev / staging / prod)
- Centralized error handling, logging, and snackbar system
- Dark/light theme with persistence
- Firestore CRUD with timeout protection
- Cloudinary media uploads with validation
- Local push notifications
- Platform permission handling
- Form validators and skeleton loaders
- **Watch** – TV channels, Football (live/scheduled), and Movies with search and filters

---

## Watch (TV, Football, Movies)

From **Home**, tap the **Watch** tab to open three sub-tabs:

| Tab | Data source | Config |
|-----|-------------|--------|
| **TV** | Your M3U→JSON backend or mock channels | Set `baseApiUrl` in `EnvironmentConfig` to your API; `GET /api/channels?q=&category=` |
| **Football** | SportSRC (or mock) | Set `baseApiUrl` for SportSRC v2 API; otherwise mock matches are shown |
| **Movies** | TMDB (or mock) | Set `tmdbApiKey` in `EnvironmentConfig` (get a free key at [themoviedb.org](https://www.themoviedb.org/settings/api)); otherwise mock movies |

Each screen has a **search bar** and **filters**. TV/Football streams and movie trailers open in the in-app **Browser** (WebView).

---

## Architecture

Stacked MVVM pattern:

- **Views** - UI widgets
- **ViewModels** - State and logic (extends ReactiveViewModel)
- **Services** - Business logic (injected singletons)
- **Repositories** - Data access layer
- **Models** - Data structures

Every ViewModel extends `AppBaseViewModel`, which provides:

- **Reactive connectivity** - UI auto-rebuilds when network state changes
- `runSafe()` - async operations with loading state, error handling, and snackbar feedback
- `runOnline()` - same as above but blocks when offline
- Pre-wired access to NavigationService, DialogService, BottomSheetService, SnackbarService

---

## Services (19)

| Service | Purpose |
|---|---|
| `AuthenticationService` | Firebase Auth (email/password, Google), auth state listener, user-friendly error mapping |
| `SessionService` | Timed sessions (default 60min), auto-expiry, restore on app resume, lifecycle observer |
| `UserService` | Load/update/clear current AppUser from Firestore via UserRepository |
| `ConnectivityService` | Polls google.com every 30s, exposes reactive isOnline, drives global banner |
| `SharedPreferencesService` | Persists theme, user session, reactive values |
| `ThemeService` | Dark/light mode toggle with persistence |
| `FirestoreService` | Generic Firestore CRUD (getAll, getById, add, update, delete) with streaming support |
| `AppSettingsService` | Remote app config from Firestore app_settings/global document |
| `HttpService` | REST client (http package) with GET/POST/PUT/DELETE, JSON helpers, timeout |
| `MediaUploadService` | Cloudinary uploads via Dio with MIME validation and progress callback |
| `NotificationService` | Local push notifications (Android + iOS) with image support |
| `PermissionService` | Request/check camera, photos, storage, notification, location permissions |
| `LoadingService` | Global loading overlay state |
| `EnvironmentService` | Static env config (dev/staging/prod) with per-env API URLs, Cloudinary keys, logging |
| `ErrorService` | Global Flutter/platform error handler, user-friendly message mapping |
| `LoggerService` | Leveled logging (debug/info/warning/error) with tags, debug-only output |
| `TvChannelsService` | TV channel list from your M3U API or mock data |
| `FootballApiService` | Football fixtures/live scores (SportSRC or mock) |
| `TmdbService` | TMDB movie search, discover, detail, trailers (or mock) |

**Dependency Injection:** Services with no-arg constructors are registered via @StackedApp in app.dart. Services needing constructor injection (UserRepository, UserService) are registered manually in main.dart after setupLocator().

---

## UI Components (14)

| Component | File | Description |
|---|---|---|
| NeumorphicScaffold | neumorphic_bottom_nav.dart | App shell with PageView + bottom nav bar |
| NeumorphicBottomNavBar | neumorphic_bottom_nav.dart | Neumorphic bottom navigation with animated selection |
| NeumorphicFAB | neumorphic_bottom_nav.dart | Neumorphic floating action button |
| NeumorphicSelect | neumorphic_select.dart | Dropdown (single or multi-select, searchable, overlay-based) |
| NeumorphicTabBar / NeumorphicTabBarView | neumorphic_tab_bar.dart | Segmented tab bar + page view variant |
| CustomButton | custom_button.dart | Neumorphic button with loading state, prefix/suffix icons, disabled state |
| CustomInputField | custom_input_field.dart | Neumorphic text field (email, password, phone, number, currency, multiline, date, file picker) |
| CustomChip | custom_chip.dart | Chip with icon, tap, and delete support |
| InfoCard | info_card.dart | Content card with image, title, subtitle, description, status badge, timeago, action button |
| CollapsibleCard | collapse_card.dart | Expandable card with animated expand/collapse |
| SkeletonLoader | skeleton_loader.dart | Shimmer loading placeholders (Line, Circle, Card, ListLoader, GridLoader) |
| TweenAnimatedWrapper | tween_animation_wrapper.dart | Scale + fade entrance animation with configurable delay |
| LogoComponent | logo_component.dart | App logo with fallback icon on missing asset |
| CustomAppBar | custom_app_bar.dart | Gradient app bar with drawer/back button, logo, actions |
| PulseOverlay | loading_overlay.dart | Full-screen pulsing logo overlay for global loading |
| AppGradients | app_gradient.dart | Primary gradient BoxDecoration utility |

---

## Dialogs and Bottom Sheets

| Type | Name | How to Trigger |
|---|---|---|
| Dialog | ErrorDialog | dialogService.showCustomDialog(variant: DialogType.error, ...) |
| Dialog | InfoAlertDialog | dialogService.showCustomDialog(variant: DialogType.infoAlert, data: {'type': 'info'}) |
| Dialog | InfoAlertDialog (success) | dialogService.showCustomDialog(variant: DialogType.infoAlert, data: {'type': 'success'}) |
| Bottom Sheet | NoticeSheet | bottomSheetService.showCustomSheet(variant: BottomSheetType.notice, ...) |

All registered in app.dart annotations and generated into app.dialogs.dart / app.bottomsheets.dart.

---

## Utilities

| Utility | What It Does |
|---|---|
| Validators | Static methods: required, email, password, strongPassword, confirmPassword, phone, minLength, maxLength, numeric |
| SnackbarHelper | success(), error(), warning(), info() - one-line snackbar calls with pre-configured styling |
| ui_helpers.dart | Spacing constants (verticalSpaceSmall, etc.), responsive sizing functions |
| app_colors.dart | Color constants for primary, grey, success, error, warning, info |
| app_enums.dart | UserRole (devAdmin, admin, member, guest), VerificationStatus, SnackBarType |
| firestoreTimeout | firestoreRead() / firestoreWrite() wrappers with 15s/20s timeout protection |

---

## Getting Started

### Prerequisites

- Flutter SDK >= 3.0.3
- Firebase project (for Auth + Firestore)
- Dart SDK >= 3.0.3

### Setup

**1. Clone the File Share**

```
git clone <repo-url> my_app
cd my_app
```

**2. Rename the package**

- Update name in pubspec.yaml
- Find and replace fileshare across all .dart files
- Update Android applicationId in android/app/build.gradle
- Update iOS bundle identifier in ios/Runner.xcodeproj
- Update app display name in AndroidManifest.xml and Info.plist

**3. Install dependencies**

```
flutter pub get
```

**4. Configure Firebase**

```
flutterfire configure
```

This generates a proper firebase_options.dart.

**5. Run code generation (routes, locator, dialogs, sheets)**

```
dart run build_runner build --delete-conflicting-outputs
```

**6. Run the app**

```
flutter run
```

### Environment Configuration

Edit lib/ui/services/environment_service.dart to set your API URLs and Cloudinary credentials:

```dart
factory EnvironmentConfig.dev() => const EnvironmentConfig(
  appName: 'My App (Dev)',
  baseApiUrl: 'https://dev-api.yourapp.com',
  cloudinaryCloudName: 'your_cloud_name',
  cloudinaryUploadPreset: 'your_preset',
  enableLogging: true,
);
```

Switch environments in main.dart:

```dart
EnvironmentService.initialize(Environment.dev); // or staging, prod
```

---

## App Flow

```
main.dart
  Firebase.initializeApp() (with try-catch for graceful failure)
  setupLocator() (Stacked DI)
  Manual registrations (UserRepository, UserService)
  Service init (SharedPreferences, Theme, UserService, Notifications, Connectivity)
  UI registrations (Dialogs, Bottom Sheets, Snackbars)
  runApp(MainApp)
    NeumorphicTheme (global, reactive to ThemeService)
      MaterialApp
        Global Connectivity Banner (auto-shows when offline)
        Global Loading Overlay (PulseOverlay)
        Routes:
          StartupView -> checks auth -> HomeView or LoginView
          HomeView (tab shell):
            Home tab (dashboard with InfoCards, chips, collapsibles, skeletons)
            Profile tab (user info, edit dialog, logout confirmation)
            Settings tab:
              General (theme, notifications, connectivity, data, env)
              Components (NeumorphicSelect, dialogs, bottom sheets)
```

---

## Adding New Features

**New View:**
```
stacked create view my_feature
```
Add route in app.dart, then run build_runner.

**New Service:**
```
stacked create service my_service
```
Or add to app.dart dependencies manually, then run build_runner.

**New Dialog / Bottom Sheet:**
```
stacked create dialog my_dialog
stacked create bottom_sheet my_sheet
```
Run build_runner after.

**After Any Change to app.dart:**
```
dart run build_runner build --delete-conflicting-outputs
```

---

## Key Design Decisions

| Decision | Rationale |
|---|---|
| ReactiveViewModel as base class | All ViewModels auto-rebuild when connectivity changes. Subclasses can add more listenableServices. |
| Manual DI for constructor-injected services | Stacked codegen only supports no-arg constructors. UserRepository and UserService are registered in main.dart after setupLocator(). |
| Firebase wrapped in try-catch | App boots gracefully even without Firebase configured, logging a warning instead of crashing. |
| Global overlays in MaterialApp builder | Connectivity banner and loading overlay live above all routes without per-view wiring. |
| Neumorphic theme at root | Wrapped around MaterialApp so every route has access to NeumorphicTheme data. |
| Polling-based connectivity | Uses InternetAddress.lookup every 30s - no extra packages needed, works on all platforms. |

---

## Project Structure

```
lib/
  main.dart                            Entry point, service init, global overlays
  firebase_options.dart                Firebase config (run flutterfire configure)
  app/
    app.dart                           @StackedApp annotations (routes, DI, dialogs, sheets)
    app.locator.dart                   Generated DI container
    app.router.dart                    Generated routes
    app.dialogs.dart                   Generated dialog registry
    app.bottomsheets.dart              Generated bottom sheet registry
  ui/
    common/
      base_viewmodel.dart              AppBaseViewModel (reactive, connectivity-aware)
      app_colors.dart                  Color constants
      app_strings.dart                 String constants
      ui_helpers.dart                  Spacing, responsive helpers
      model/
        user_model.dart                AppUser (Equatable, Firestore serialization)
        app_settings_model.dart        Remote app settings model
      repo/
        user_repo.dart                 UserRepository (Firestore CRUD)
      utils/
        validators.dart                Form validators (email, password, phone, etc.)
        snackbar_helper.dart           Static snackbar shortcuts
        app_enums.dart                 UserRole, VerificationStatus, SnackBarType
      components/                      14 reusable UI components
    services/                          16 injectable services
    views/
      startup/                         Splash -> auth check -> route to home or login
      login/                           Email + Google sign-in
      register/                        Registration with validation
      home/                            Tab shell (Home / Profile / Settings)
      profile/                         User info, theme toggle, logout
      settings/                        General + Components demo tabs
    dialogs/
      error/                           ErrorDialog
      info_alert/                      InfoAlertDialog (info + success modes)
    bottom_sheets/
      notice/                          NoticeSheet
```

---

## Dependencies

| Category | Package | Purpose |
|---|---|---|
| Architecture | stacked, stacked_services | MVVM, DI, navigation, dialogs, sheets, snackbars |
| Firebase | firebase_core, firebase_auth, cloud_firestore | Auth + database |
| Auth | google_sign_in | Google OAuth |
| Storage | shared_preferences | Local key-value persistence |
| Networking | http, dio | REST API + file uploads |
| UI Theme | flutter_neumorphic_plus | Neumorphic design system |
| Icons | hugeicons | Extended icon set |
| Images | flutter_svg, cached_network_image | SVG + cached network images |
| Time | timeago | Relative time formatting |
| Notifications | flutter_local_notifications | Local push notifications |
| Files | file_picker, mime, path | File selection + type detection |
| Permissions | permission_handler | Platform permission requests |
| Cloud Storage | cloudinary | Media upload to Cloudinary |
| Models | equatable | Value equality for models |
| Dev | build_runner, stacked_generator, mockito | Code generation + testing |

---

This File Share is provided as-is for use in your projects. Customize freely.
