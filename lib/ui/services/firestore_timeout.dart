import 'dart:async';
import 'package:template_project/ui/services/logger_service.dart';

const Duration firestoreReadTimeout = Duration(seconds: 15);
const Duration firestoreWriteTimeout = Duration(seconds: 20);

Future<T> firestoreRead<T>(Future<T> operation, {String? label}) async {
  try {
    return await operation.timeout(firestoreReadTimeout);
  } on TimeoutException {
    LoggerService.warning(
      'Firestore read timeout${label != null ? ' ($label)' : ''}',
      tag: 'Firestore',
    );
    rethrow;
  }
}

Future<T> firestoreWrite<T>(Future<T> operation, {String? label}) async {
  try {
    return await operation.timeout(firestoreWriteTimeout);
  } on TimeoutException {
    LoggerService.warning(
      'Firestore write timeout${label != null ? ' ($label)' : ''}',
      tag: 'Firestore',
    );
    rethrow;
  }
}
