import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/utils/snackbar_helper.dart';
import 'package:fileshare/ui/services/connectivity_service.dart';
import 'package:fileshare/ui/services/error_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';

abstract class AppBaseViewModel extends ReactiveViewModel {
  final navigationService = locator<NavigationService>();
  final dialogService = locator<DialogService>();
  final bottomSheetService = locator<BottomSheetService>();
  final snackbarService = locator<SnackbarService>();
  final connectivityService = locator<ConnectivityService>();

  bool get isOnline => connectivityService.isOnline;

  @override
  List<ListenableServiceMixin> get listenableServices => [connectivityService];

  /// Run an async operation with loading state and error handling
  Future<T?> runSafe<T>(
    Future<T> Function() operation, {
    String? errorMessage,
    bool showError = true,
  }) async {
    try {
      setBusy(true);
      final result = await operation();
      return result;
    } catch (e) {
      final message = errorMessage ?? ErrorService.getUserFriendlyMessage(e);
      LoggerService.error(message, error: e);
      if (showError) {
        SnackbarHelper.error(message);
      }
      return null;
    } finally {
      setBusy(false);
    }
  }

  /// Check connectivity before running an operation
  Future<T?> runOnline<T>(
    Future<T> Function() operation, {
    String offlineMessage = 'No internet connection',
  }) async {
    if (!isOnline) {
      SnackbarHelper.warning(offlineMessage);
      return null;
    }
    return runSafe(operation);
  }
}
