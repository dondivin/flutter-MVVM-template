import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class LoadingService extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _message;
  String? get message => _message;

  void show([String? message]) {
    _isLoading = true;
    _message = message;
    _safeNotify();
  }

  void hide() {
    _isLoading = false;
    _message = null;
    _safeNotify();
  }

  void _safeNotify() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }
}
