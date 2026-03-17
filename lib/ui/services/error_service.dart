import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:template_project/ui/services/logger_service.dart';

class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'AppException($code): $message';
}

class NetworkException extends AppException {
  const NetworkException([String message = 'Network error occurred'])
      : super(message, code: 'NETWORK_ERROR');
}

class AuthException extends AppException {
  const AuthException(String message) : super(message, code: 'AUTH_ERROR');
}

class AppTimeoutException extends AppException {
  const AppTimeoutException([String message = 'Operation timed out'])
      : super(message, code: 'TIMEOUT');
}

class ErrorService {
  static void initialize() {
    FlutterError.onError = (details) {
      LoggerService.error(
        'Flutter error: ${details.exceptionAsString()}',
        tag: 'FlutterError',
        error: details.exception,
        stackTrace: details.stack,
      );
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      LoggerService.error(
        'Uncaught platform error',
        tag: 'PlatformError',
        error: error,
        stackTrace: stack,
      );
      return true;
    };
  }

  static String getUserFriendlyMessage(dynamic error) {
    if (error is AppException) return error.message;
    if (error is FormatException) return 'Invalid data format.';
    if (error is AsyncError) return 'An async operation failed.';
    return 'Something went wrong. Please try again.';
  }
}
