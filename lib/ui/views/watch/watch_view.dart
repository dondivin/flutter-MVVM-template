import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/common/components/neumorphic_tab_bar.dart';
import 'package:fileshare/ui/views/watch/watch_viewmodel.dart';
import 'package:fileshare/ui/views/watch/football/football_view.dart';
import 'package:fileshare/ui/views/watch/movies/movies_view.dart';
import 'package:fileshare/ui/views/watch/tv/tv_view.dart';

class WatchView extends StackedView<WatchViewModel> {
  const WatchView({super.key});

  @override
  Widget builder(BuildContext context, WatchViewModel viewModel, Widget? child) {
    return Scaffold(
      backgroundColor: adaptiveBackground(context),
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
