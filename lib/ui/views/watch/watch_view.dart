import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/components/neumorphic_tab_bar.dart';
import 'package:template_project/ui/views/watch/watch_viewmodel.dart';
import 'package:template_project/ui/views/watch/football/football_view.dart';
import 'package:template_project/ui/views/watch/movies/movies_view.dart';
import 'package:template_project/ui/views/watch/tv/tv_view.dart';

class WatchView extends StackedView<WatchViewModel> {
  const WatchView({super.key});

  @override
  Widget builder(BuildContext context, WatchViewModel viewModel, Widget? child) {
    final neuTheme = NeumorphicTheme.currentTheme(context);

    return Scaffold(
      backgroundColor: neuTheme.baseColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
          child: NeumorphicTabBarView(
            tabs: const ['TV', 'Football', 'Movies & Series'],
            views: const [
              TvView(),
              FootballView(),
              MoviesView(),
            ],
            onTabChanged: viewModel.setCurrentTab,
          ),
        ),
      ),
    );
  }

  @override
  WatchViewModel viewModelBuilder(BuildContext context) => WatchViewModel();
}
