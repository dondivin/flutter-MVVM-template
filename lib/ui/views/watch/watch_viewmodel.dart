import 'package:template_project/ui/common/base_viewmodel.dart';

class WatchViewModel extends AppBaseViewModel {
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  void setCurrentTab(int index) {
    _currentTabIndex = index;
    rebuildUi();
  }
}
