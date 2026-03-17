import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/model/user_model.dart';
import 'package:template_project/ui/common/repo/user_repo.dart';
import 'package:template_project/ui/services/logger_service.dart';
import 'package:template_project/ui/services/shared_preferences_service.dart';

class UserService with ListenableServiceMixin {
  final UserRepository _userRepo;
  final SharedPreferencesService _sharedPrefs;

  final ReactiveValue<AppUser?> _currentUser = ReactiveValue<AppUser?>(null);

  UserService(this._userRepo, this._sharedPrefs) {
    listenToReactiveValues([_currentUser]);
  }

  AppUser? get currentUser => _currentUser.value;
  bool get hasUser => _currentUser.value != null;
  String? get userId => _sharedPrefs.userId;

  Future<void> initialize() async {
    if (userId != null && !hasUser) {
      await loadUser();
    }
  }

  Future<void> loadUser() async {
    if (userId == null) return;
    try {
      final user = await _userRepo.getUser(userId!);
      _currentUser.value = user;
      LoggerService.info('User loaded: ${user?.email}', tag: 'UserService');
    } catch (e) {
      LoggerService.error('Error loading user', tag: 'UserService', error: e);
      _currentUser.value = null;
    }
  }

  void updateUser(AppUser updatedUser) {
    _currentUser.value = updatedUser;
  }

  void clearUser() {
    _currentUser.value = null;
  }
}
