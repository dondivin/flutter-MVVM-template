import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:fileshare/app/app.bottomsheets.dart';
import 'package:fileshare/app/app.dialogs.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/app/app.router.dart';
import 'package:fileshare/firebase_options.dart';
import 'package:fileshare/ui/common/components/loading_overlay.dart';
import 'package:fileshare/ui/common/repo/user_repo.dart';
import 'package:fileshare/ui/services/connectivity_service.dart';
import 'package:fileshare/ui/services/environment_service.dart';
import 'package:fileshare/ui/services/error_service.dart';
import 'package:fileshare/ui/services/file_scanner_service.dart';
import 'package:fileshare/ui/services/firestore_service.dart';
import 'package:fileshare/ui/services/loading_service.dart';
import 'package:fileshare/ui/services/local_db_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';
import 'package:fileshare/ui/services/notification_service.dart';
import 'package:fileshare/ui/services/permission_service.dart';
import 'package:fileshare/ui/services/shared_preferences_service.dart';
import 'package:fileshare/ui/services/theme_service.dart';
import 'package:fileshare/ui/services/user_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  EnvironmentService.initialize(Environment.dev);
  ErrorService.initialize();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    LoggerService.info('Firebase initialized', tag: 'Main');
  } catch (e) {
    LoggerService.warning(
      'Firebase init failed — run `flutterfire configure` to fix. Error: $e',
      tag: 'Main',
    );
  }

  await setupLocator();

  // Services that need constructor injection (Stacked codegen only supports no-arg constructors)
  locator.registerLazySingleton(
      () => UserRepository(locator<FirestoreService>()));
  locator.registerLazySingleton(() => UserService(
        locator<UserRepository>(),
        locator<SharedPreferencesService>(),
      ));
  locator.registerLazySingleton(
      () => FileScannerService(locator<PermissionService>()));

  final sharedPrefs = locator<SharedPreferencesService>();
  await sharedPrefs.init();

  final themeService = locator<ThemeService>();
  themeService.initialize();

  await locator<UserService>().initialize();

  // Initialize local database (Hive)
  try {
    await locator<LocalDbService>().initialize();
  } catch (e) {
    LoggerService.warning('Local DB init failed: $e', tag: 'Main');
  }

  try {
    final notificationService = locator<NotificationService>();
    await notificationService.init();
  } catch (e) {
    LoggerService.warning('Notification init failed: $e', tag: 'Main');
  }

  final connectivityService = locator<ConnectivityService>();
  await connectivityService.initialize();

  setupDialogUi();
  setupBottomSheetUi();
  _setupSnackbarUi();

  runApp(const MainApp());
}

void _setupSnackbarUi() {
  final service = locator<SnackbarService>();

  service.registerCustomSnackbarConfig(
    variant: 'success',
    config: SnackbarConfig(
      backgroundColor: Colors.green.shade600,
      textColor: Colors.white,
      borderRadius: 16,
      dismissDirection: DismissDirection.horizontal,
      isDismissible: true,
      margin: const EdgeInsets.all(16),
    ),
  );

  service.registerCustomSnackbarConfig(
    variant: 'error',
    config: SnackbarConfig(
      backgroundColor: Colors.red.shade700,
      textColor: Colors.white,
      borderRadius: 16,
      margin: const EdgeInsets.all(16),
    ),
  );

  service.registerCustomSnackbarConfig(
    variant: 'warning',
    config: SnackbarConfig(
      backgroundColor: Colors.orange.shade700,
      textColor: Colors.white,
      borderRadius: 16,
      margin: const EdgeInsets.all(16),
    ),
  );

  service.registerCustomSnackbarConfig(
    variant: 'info',
    config: SnackbarConfig(
      backgroundColor: Colors.blue.shade700,
      textColor: Colors.white,
      borderRadius: 16,
      margin: const EdgeInsets.all(16),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  static const _primary = Color.fromRGBO(0, 71, 153, 1);

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ThemeService>.reactive(
      disposeViewModel: false,
      viewModelBuilder: () => locator<ThemeService>(),
      builder: (context, themeService, _) {
        return NeumorphicTheme(
          themeMode: themeService.themeMode,
          theme: NeumorphicThemeData(
            baseColor: const Color(0xFFEEEEEE),
            accentColor: _primary,
            depth: 4,
            intensity: 0.65,
          ),
          darkTheme: NeumorphicThemeData(
            baseColor: const Color(0xFF2D2D2D),
            accentColor: _primary,
            depth: 4,
            intensity: 0.5,
          ),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            navigatorKey: StackedService.navigatorKey,
            theme: _buildLightTheme(),
            darkTheme: _buildDarkTheme(),
            themeMode: themeService.themeMode,
            initialRoute: Routes.startupView,
            onGenerateRoute: StackedRouter().onGenerateRoute,
            navigatorObservers: [StackedService.routeObserver],
            builder: (context, child) {
              return Stack(
                children: [
                  child!,
                  const _GlobalConnectivityBanner(),
                  const _GlobalLoadingOverlay(),
                ],
              );
            },
          ),
        );
      },
    );
  }

  static ThemeData _buildLightTheme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: _primary,
      onPrimary: Colors.white,
      primaryContainer: Colors.white,
      onPrimaryContainer: Color(0xFFBBDEFB),
      secondary: Colors.black,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFB2DFDB),
      onSecondaryContainer: Colors.black,
      surface: Color(0xFFFFFFFF),
      onSurface: Colors.black,
      surfaceVariant: Color(0xFFEEEEEE),
      onSurfaceVariant: Colors.black,
      error: Color(0xFFB00020),
      onError: Colors.white,
      outline: Color(0xFFBDBDBD),
      shadow: Color(0xFF000000),
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      textTheme: Typography.blackCupertino,
    );
  }

  static ThemeData _buildDarkTheme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _primary,
      onPrimary: Colors.black,
      primaryContainer: Color(0xFF1565C0),
      onPrimaryContainer: Colors.white,
      secondary: Colors.white,
      onSecondary: Colors.black,
      secondaryContainer: Color(0xFF80DEEA),
      onSecondaryContainer: Colors.black,
      surface: Color(0xFF1E1E1E),
      onSurface: Colors.white,
      surfaceVariant: Color(0xFF37474F),
      onSurfaceVariant: Colors.white,
      error: Color(0xFFCF6679),
      onError: Colors.black,
      outline: Color(0xFF4A4A4A),
      shadow: Color(0xFF000000),
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      textTheme: Typography.whiteCupertino,
    );
  }
}

class _GlobalConnectivityBanner extends StatefulWidget {
  const _GlobalConnectivityBanner();

  @override
  State<_GlobalConnectivityBanner> createState() =>
      _GlobalConnectivityBannerState();
}

class _GlobalConnectivityBannerState extends State<_GlobalConnectivityBanner> {
  final _connectivity = locator<ConnectivityService>();

  @override
  void initState() {
    super.initState();
    _connectivity.addListener(_rebuild);
  }

  @override
  void dispose() {
    _connectivity.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _connectivity.isOnline
          ? const SizedBox.shrink()
          : SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade700,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.wifi_off_rounded,
                          color: Colors.white, size: 18),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'No internet connection',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _GlobalLoadingOverlay extends StatelessWidget {
  const _GlobalLoadingOverlay();

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<LoadingService>.reactive(
      disposeViewModel: false,
      viewModelBuilder: () => locator<LoadingService>(),
      builder: (context, loadingService, _) {
        if (!loadingService.isLoading) return const SizedBox.shrink();
        return const PulseOverlay();
      },
    );
  }
}
