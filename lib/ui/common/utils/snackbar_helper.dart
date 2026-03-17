import 'package:stacked_services/stacked_services.dart';
import 'package:template_project/app/app.locator.dart';

class SnackbarHelper {
  static final _service = locator<SnackbarService>();

  static void success(String message, {Duration? duration}) {
    _service.showCustomSnackBar(
      variant: 'success',
      message: message,
      duration: duration ?? const Duration(seconds: 2),
    );
  }

  static void error(String message, {Duration? duration}) {
    _service.showCustomSnackBar(
      variant: 'error',
      message: message,
      duration: duration ?? const Duration(seconds: 3),
    );
  }

  static void warning(String message, {Duration? duration}) {
    _service.showCustomSnackBar(
      variant: 'warning',
      message: message,
      duration: duration ?? const Duration(seconds: 2),
    );
  }

  static void info(String message, {Duration? duration}) {
    _service.showCustomSnackBar(
      variant: 'info',
      message: message,
      duration: duration ?? const Duration(seconds: 2),
    );
  }
}
