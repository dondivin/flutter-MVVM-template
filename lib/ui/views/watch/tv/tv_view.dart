import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/theme/adaptive_helpers.dart';
import 'package:template_project/ui/common/components/neumorphic_select.dart';
import 'package:template_project/ui/common/components/skeleton_loader.dart';
import 'package:template_project/ui/common/model/tv_channel_model.dart';
import 'package:template_project/ui/views/watch/tv/tv_viewmodel.dart';

class TvView extends StackedView<TvViewModel> {
  const TvView({super.key});

  @override
  Widget builder(BuildContext context, TvViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdaptiveNeu(
                style: NeumorphicStyle(
                  depth: -2,
                  intensity: 0.7,
                  boxShape:
                      NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                ),
                child: TextField(
                  onChanged: viewModel.setSearchQuery,
                  onSubmitted: (_) => viewModel.onSearchSubmitted(),
                  decoration: InputDecoration(
                    hintText: 'Search channels...',
                    hintStyle: TextStyle(color: theme.hintColor),
                    prefixIcon: Icon(Icons.search_rounded,
                        color: theme.colorScheme.primary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              NeumorphicSelect(
                items: ['All', ...viewModel.categories],
                selectedValue: viewModel.selectedCategory ?? 'All',
                hint: 'Category',
                onChanged: (v) {
                  viewModel.setCategory(v == 'All' ? null : v);
                  viewModel.loadChannels();
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: viewModel.isLoading
              ? _buildSkeleton()
              : viewModel.channels.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.live_tv_outlined,
                              size: 64, color: theme.hintColor),
                          const SizedBox(height: 12),
                          Text('No channels found',
                              style: TextStyle(
                                  color: theme.hintColor, fontSize: 16)),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: viewModel.loadChannels,
                      child: GridView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.9,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: viewModel.channels.length,
                        itemBuilder: (context, index) {
                          final channel = viewModel.channels[index];
                          return _ChannelCard(
                            channel: channel,
                            theme: theme,
                            onTap: () =>
                                viewModel.openChannel(context, channel),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildSkeleton() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.9,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => const SkeletonCard(height: 120),
      ),
    );
  }

  @override
  TvViewModel viewModelBuilder(BuildContext context) => TvViewModel();

  @override
  void onViewModelReady(TvViewModel viewModel) => viewModel.initialise();
}

class _ChannelCard extends StatelessWidget {
  final TvChannelModel channel;
  final ThemeData theme;
  final VoidCallback onTap;

  const _ChannelCard({
    required this.channel,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AdaptiveNeuButton(
      onPressed: onTap,
      style: NeumorphicStyle(
        depth: 4,
        intensity: 0.6,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AdaptiveNeu(
            style: const NeumorphicStyle(
              depth: 2,
              boxShape: NeumorphicBoxShape.circle(),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: channel.logoUrl != null && channel.logoUrl!.isNotEmpty
                  ? ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: channel.logoUrl!,
                        width: 40,
                        height: 40,
                        fit: BoxFit.contain,
                        errorWidget: (_, __, ___) =>
                            const Icon(Icons.live_tv_rounded, size: 32),
                      ),
                    )
                  : const Icon(Icons.live_tv_rounded, size: 32),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            channel.name,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (channel.category != null) ...[
            const SizedBox(height: 4),
            Text(
              channel.category!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.hintColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'LIVE',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.green,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
