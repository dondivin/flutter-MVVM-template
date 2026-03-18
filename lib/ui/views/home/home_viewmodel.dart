import 'package:stacked/stacked.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/app/app.router.dart';
import 'package:template_project/ui/common/base_viewmodel.dart';
import 'package:template_project/ui/common/model/user_model.dart';
import 'package:template_project/ui/services/connectivity_service.dart';
import 'package:template_project/ui/services/environment_service.dart';
import 'package:template_project/ui/services/session_service.dart';
import 'package:template_project/ui/services/user_service.dart';

class HomeViewModel extends AppBaseViewModel {
  final _userService = locator<UserService>();
  final _sessionService = locator<SessionService>();

  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  bool _isLoadingData = true;
  bool get isLoadingData => _isLoadingData;

  final List<String> _tags = ['Flutter', 'Stacked', 'Neumorphic', 'Firebase', 'Template'];
  List<String> get tags => _tags;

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

  Future<void> initialise() async {
    _isLoadingData = true;
    rebuildUi();

    await Future.delayed(const Duration(milliseconds: 1200));

    _isLoadingData = false;
    rebuildUi();
  }

  void removeTag(String tag) {
    _tags.remove(tag);
    rebuildUi();
  }

  void openBrowser({String? url}) {
    navigationService.navigateToBrowserView(initialUrl: url);
  }
}
