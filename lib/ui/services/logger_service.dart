import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

class LoggerService {
  static LogLevel _minLevel = kDebugMode ? LogLevel.debug : LogLevel.warning;

  static void setMinLevel(LogLevel level) => _minLevel = level;

  static void debug(String message, {String? tag}) =>
      _log(LogLevel.debug, message, tag: tag);

  static void info(String message, {String? tag}) =>
      _log(LogLevel.info, message, tag: tag);

  static void warning(String message, {String? tag}) =>
      _log(LogLevel.warning, message, tag: tag);

  static void error(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message, tag: tag);
    if (error != null) {
      _log(LogLevel.error, 'Error: $error', tag: tag);
    }
    if (stackTrace != null && kDebugMode) {
      _log(LogLevel.error, 'StackTrace: $stackTrace', tag: tag);
    }
  }

  static void _log(LogLevel level, String message, {String? tag}) {
    if (level.index < _minLevel.index) return;

    final prefix = '[${level.name.toUpperCase()}]';
    final tagStr = tag != null ? '[$tag]' : '';
    final logMessage = '$prefix$tagStr $message';

    if (kDebugMode) {
      dev.log(logMessage, name: tag ?? 'App');
    }
  }
}
