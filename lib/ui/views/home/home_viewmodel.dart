import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/app/app.router.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/user_model.dart';
import 'package:fileshare/ui/services/environment_service.dart';
import 'package:fileshare/ui/services/session_service.dart';
import 'package:fileshare/ui/services/user_service.dart';

class HomeViewModel extends AppBaseViewModel {
  final _userService = locator<UserService>();
  final _sessionService = locator<SessionService>();

  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  AppUser? get currentUser => _userService.currentUser;
  String get userName => currentUser?.name ?? 'User';
  String get userGreeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  bool get isSessionActive => _sessionService.isActive;
  String get envLabel =>
      EnvironmentService.isDev ? 'DEV' : (EnvironmentService.isStaging ? 'STG' : '');

  @override
  List<ListenableServiceMixin> get listenableServices => [
        ...super.listenableServices,
        _sessionService,
      ];

  void setCurrentTab(int index) {
    _currentTabIndex = index;
    rebuildUi();
  }

  Future<void> initialise() async {}

  void openBrowser({String? url}) {
    navigationService.navigateToBrowserView(initialUrl: url);
  }
}
