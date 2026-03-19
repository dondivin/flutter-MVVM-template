import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/utils/snackbar_helper.dart';
import 'package:template_project/ui/services/connectivity_service.dart';
import 'package:template_project/ui/services/error_service.dart';
import 'package:template_project/ui/services/logger_service.dart';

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

  /// Check connectivity before running an operation.
  /// Shows the offline banner if no connection; otherwise delegates to [runSafe].
  Future<T?> runOnline<T>(
    Future<T> Function() operation, {
    String? errorMessage,
    bool showError = true,
  }) async {
    if (!isOnline) {
      connectivityService.forceOfflineNotify();
      return null;
    }
    return runSafe(operation, errorMessage: errorMessage, showError: showError);
  }
}
