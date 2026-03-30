import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/app/app.router.dart';
import 'package:fileshare/ui/services/app_settings_service.dart';
import 'package:fileshare/ui/services/connectivity_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';
import 'package:fileshare/ui/services/share_intent_service.dart';

class StartupViewModel extends BaseViewModel {
  final _navigationService = locator<NavigationService>();
  final _connectivityService = locator<ConnectivityService>();
  final _appSettingsService = locator<AppSettingsService>();
  final _shareIntentService = locator<ShareIntentService>();

  Future<void> runStartupLogic() async {
    LoggerService.info('Starting app initialization...', tag: 'Startup');

    try {
      final isOnline = await _connectivityService.checkConnectivity();
      LoggerService.info('Online: $isOnline', tag: 'Startup');

      if (isOnline) {
        try {
          await _appSettingsService.loadSettings();
        } catch (e) {
          LoggerService.warning('Could not load app settings: $e', tag: 'Startup');
        }
      }

      try {
        await _shareIntentService.init();
      } catch (e) {
        LoggerService.warning('Share intent init failed: $e', tag: 'Startup');
      }

      await _navigationService.replaceWithHomeView();

      if (_shareIntentService.hasPendingFiles) {
        LoggerService.info('Shared files detected', tag: 'Startup');
      }
    } catch (e) {
      LoggerService.error('Startup error', tag: 'Startup', error: e);
      await _navigationService.replaceWithHomeView();
    }
  }
}
