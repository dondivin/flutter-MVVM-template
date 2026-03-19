import 'package:flutter/material.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/base_viewmodel.dart';
import 'package:template_project/ui/common/model/tv_channel_model.dart';
import 'package:template_project/ui/services/tv_channels_service.dart';
import 'package:template_project/ui/views/watch/player/player_view.dart';

class TvViewModel extends AppBaseViewModel {
  final _tvService = locator<TvChannelsService>();

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String? _selectedCategory;
  String? get selectedCategory => _selectedCategory;

  List<TvChannelModel> _channels = [];
  List<TvChannelModel> get channels => _channels;

  List<String> _categories = [];
  List<String> get categories => _categories;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> initialise() async {
    _categories = _tvService.getCategories();
    await loadChannels();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    rebuildUi();
  }

  void setCategory(String? value) {
    _selectedCategory = value;
    rebuildUi();
  }

  Future<void> loadChannels() async {
    _isLoading = true;
    rebuildUi();
    try {
      _channels = await _tvService.getChannels(
        searchQuery: _searchQuery.trim().isEmpty ? null : _searchQuery,
        category: _selectedCategory,
      );
    } catch (_) {
      // Channels are local data, should never fail
    }
    _isLoading = false;
    rebuildUi();
  }

  void onSearchSubmitted() => loadChannels();

  void openChannel(BuildContext context, TvChannelModel channel) {
    if (channel.streamUrl.isEmpty) return;
    PlayerView.open(
      context,
      url: channel.streamUrl,
      title: channel.name,
      isLive: true,
    );
  }
}
