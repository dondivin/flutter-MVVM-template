import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/components/tween_animation_wrapper.dart';
import 'package:template_project/ui/common/model/browser_tab_model.dart';
import 'package:template_project/ui/services/browser_service.dart';
import 'package:template_project/ui/views/browser/browser_viewmodel.dart';

class BrowserView extends StackedView<BrowserViewModel> {
  final String? initialUrl;

  const BrowserView({super.key, this.initialUrl});

  @override
  Widget builder(
      BuildContext context, BrowserViewModel viewModel, Widget? child) {
    final neuTheme = NeumorphicTheme.currentTheme(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: neuTheme.baseColor,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(viewModel: viewModel, theme: theme),

            // Animated progress bar
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: viewModel.activeTab?.isLoading == true
                  ? LinearProgressIndicator(
                      key: const ValueKey('progress-active'),
                      value: (viewModel.activeTab!.progress / 100)
                          .clamp(0.0, 1.0),
                      minHeight: 2,
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation(
                          theme.colorScheme.primary),
                    )
                  : const SizedBox(
                      key: ValueKey('progress-idle'), height: 0),
            ),

            // Animated find bar
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: viewModel.showFindBar
                  ? _FindBar(viewModel: viewModel, theme: theme)
                  : const SizedBox.shrink(),
            ),

            // WebView stays mounted; home/error/tab-drawer overlay it
            Expanded(
              child: Stack(
                children: [
                  Visibility(
                    visible: !viewModel.showTabDrawer,
                    maintainState: true,
                    maintainAnimation: true,
                    maintainSize: true,
                    child: _WebViewStack(viewModel: viewModel),
                  ),
                  if (!viewModel.showTabDrawer &&
                      viewModel.isActiveTabHome)
                    Positioned.fill(
                      child: _HomePageWidget(
                        viewModel: viewModel,
                        theme: theme,
                        neuTheme: neuTheme,
                      ),
                    ),
                  if (!viewModel.showTabDrawer &&
                      !viewModel.isActiveTabHome &&
                      viewModel.activeTab != null &&
                      viewModel.isErrorLoading(viewModel.activeTab!.id))
                    Positioned.fill(
                      child: _ErrorPageWidget(
                        errorInfo: viewModel
                            .getErrorInfo(viewModel.activeTab!.id)!,
                        onRetry: viewModel.retryFailedUrl,
                        neuTheme: neuTheme,
                        theme: theme,
                      ),
                    ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.95, end: 1.0)
                              .animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: viewModel.showTabDrawer
                        ? Container(
                            key: const ValueKey('tab-drawer'),
                            color: neuTheme.baseColor,
                            child: _TabDrawer(
                              viewModel: viewModel,
                              theme: theme,
                              neuTheme: neuTheme,
                            ),
                          )
                        : const SizedBox.shrink(
                            key: ValueKey('no-drawer')),
                  ),
                ],
              ),
            ),

            _BottomBar(
              viewModel: viewModel,
              theme: theme,
              neuTheme: neuTheme,
            ),
          ],
        ),
      ),
    );
  }

  @override
  BrowserViewModel viewModelBuilder(BuildContext context) =>
      BrowserViewModel();

  @override
  void onViewModelReady(BrowserViewModel viewModel) {
    viewModel.initialise(initialUrl: initialUrl);
  }
}

// ─────────────────────────────────────────────
//  Top Bar: SSL icon + Address bar + Tab count
// ─────────────────────────────────────────────

class _TopBar extends StatefulWidget {
  final BrowserViewModel viewModel;
  final ThemeData theme;

  const _TopBar({required this.viewModel, required this.theme});

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  late TextEditingController _urlController;
  late FocusNode _focusNode;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final url = widget.viewModel.activeTab?.url ?? '';
    _urlController = TextEditingController(
      text: (url == BrowserService.homePageUrl || url == 'about:error')
          ? ''
          : url,
    );
    _focusNode = FocusNode()
      ..addListener(() {
        if (!_focusNode.hasFocus && _isEditing) {
          setState(() => _isEditing = false);
        }
      });
  }

  @override
  void didUpdateWidget(covariant _TopBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEditing) {
      final raw = widget.viewModel.activeTab?.url ?? '';
      final displayUrl =
          (raw == BrowserService.homePageUrl || raw == 'about:error')
              ? ''
              : raw;
      if (_urlController.text != displayUrl) {
        _urlController.text = displayUrl;
      }
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSecure =
        widget.viewModel.activeTab?.url.startsWith('https') == true;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          // Home button
          GestureDetector(
            onTap: widget.viewModel.goHome,
            child: Icon(
              Icons.home_rounded,
              size: 22,
              color: widget.theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 6),
          // Animated SSL lock icon
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: Icon(
              isSecure ? Icons.lock_rounded : Icons.lock_open_rounded,
              key: ValueKey(isSecure),
              size: 16,
              color: isSecure ? Colors.green : widget.theme.hintColor,
            ),
          ),
          const SizedBox(width: 4),
          // Address bar
          Expanded(
            child: Neumorphic(
              style: NeumorphicStyle(
                depth: -3,
                intensity: 0.7,
                boxShape: NeumorphicBoxShape.roundRect(
                    BorderRadius.circular(12)),
              ),
              child: TextField(
                controller: _urlController,
                focusNode: _focusNode,
                onTap: () {
                  setState(() => _isEditing = true);
                },
                onSubmitted: (value) {
                  setState(() => _isEditing = false);
                  widget.viewModel.loadUrl(value);
                },
                style: TextStyle(
                  fontSize: 14,
                  color: widget.theme.textTheme.bodyMedium?.color,
                ),
                decoration: InputDecoration(
                  hintText: 'Search or enter URL',
                  hintStyle: TextStyle(
                      color: widget.theme.hintColor, fontSize: 14),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  border: InputBorder.none,
                  isDense: true,
                  suffixIcon: _isEditing
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _urlController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.go,
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Refresh / Stop button
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                RotationTransition(
              turns: Tween(begin: 0.75, end: 1.0)
                  .animate(animation),
              child:
                  FadeTransition(opacity: animation, child: child),
            ),
            child: widget.viewModel.activeTab?.isLoading == true
                ? GestureDetector(
                    key: const ValueKey('bar-stop'),
                    onTap: widget.viewModel.stopLoading,
                    child: Icon(Icons.close,
                        size: 20, color: widget.theme.hintColor),
                  )
                : GestureDetector(
                    key: const ValueKey('bar-refresh'),
                    onTap: widget.viewModel.reload,
                    child: Icon(Icons.refresh,
                        size: 20, color: widget.theme.hintColor),
                  ),
          ),
          const SizedBox(width: 6),
          // Tab count button
          GestureDetector(
            onTap: widget.viewModel.toggleTabDrawer,
            child: Neumorphic(
              style: NeumorphicStyle(
                depth: 3,
                intensity: 0.6,
                boxShape: NeumorphicBoxShape.roundRect(
                    BorderRadius.circular(8)),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                '${widget.viewModel.tabs.length}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: widget.theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  WebView Stack – StatefulWidget that persists
//  WebView instances across rebuilds
// ─────────────────────────────────────────────

class _WebViewStack extends StatefulWidget {
  final BrowserViewModel viewModel;
  const _WebViewStack({required this.viewModel});

  @override
  State<_WebViewStack> createState() => _WebViewStackState();
}

class _WebViewStackState extends State<_WebViewStack> {
  final Map<String, Widget> _webViews = {};

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    if (viewModel.tabs.isEmpty || viewModel.activeTab == null) {
      return const Center(child: Text('No tabs open'));
    }

    final currentIds = viewModel.tabs.map((t) => t.id).toSet();
    _webViews.removeWhere((id, _) => !currentIds.contains(id));

    for (final tab in viewModel.tabs) {
      if (!_webViews.containsKey(tab.id)) {
        final initialUrl = tab.url == BrowserService.homePageUrl
            ? 'about:blank'
            : tab.url;
        _webViews[tab.id] = InAppWebView(
          key: ValueKey(tab.id),
          initialUrlRequest: URLRequest(url: WebUri(initialUrl)),
          initialSettings: viewModel.webViewSettings,
          onWebViewCreated: (controller) =>
              viewModel.onWebViewCreated(controller, tab.id),
          onLoadStart: (controller, url) =>
              viewModel.onLoadStart(tab.id, url),
          onLoadStop: (controller, url) =>
              viewModel.onLoadStop(tab.id, url),
          onProgressChanged: (controller, progress) =>
              viewModel.onProgressChanged(tab.id, progress),
          onUpdateVisitedHistory: (controller, url, isReload) =>
              viewModel.onUpdateVisitedHistory(tab.id, url),
          shouldOverrideUrlLoading: (controller, action) async =>
              NavigationActionPolicy.ALLOW,
          onDownloadStartRequest: (controller, request) {},
          onCreateWindow: (controller, createWindowAction) async {
            final url =
                createWindowAction.request.url?.toString();
            if (url != null) viewModel.addTab(url: url);
            return false;
          },
          onReceivedError: (controller, request, error) =>
              viewModel.onReceivedError(tab.id, request, error),
          onReceivedHttpError:
              (controller, request, response) =>
                  viewModel.onReceivedHttpError(
                      tab.id, request, response),
          onReceivedServerTrustAuthRequest:
              (controller, challenge) async =>
                  ServerTrustAuthResponse(
                      action:
                          ServerTrustAuthResponseAction.PROCEED),
        );
      }
    }

    final children = viewModel.tabs.map((tab) {
      final webView = _webViews[tab.id]!;
      final showOverlay = viewModel.isErrorLoading(tab.id);
      return Stack(
        children: [
          webView,
          if (showOverlay)
            const Positioned.fill(
              child: ColoredBox(color: Color(0xFF1A1B1E)),
            ),
        ],
      );
    }).toList();

    return IndexedStack(
      index: viewModel.activeTabIndex,
      children: children,
    );
  }
}

// ─────────────────────────────────────────────
//  Bottom Navigation Bar
// ─────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  final BrowserViewModel viewModel;
  final ThemeData theme;
  final NeumorphicThemeData neuTheme;

  const _BottomBar({
    required this.viewModel,
    required this.theme,
    required this.neuTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Neumorphic(
      style: const NeumorphicStyle(
        depth: 4,
        intensity: 0.6,
        boxShape: NeumorphicBoxShape.rect(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _NavButton(
              icon: Icons.arrow_back_ios_rounded,
              onTap: viewModel.activeTab?.canGoBack == true
                  ? viewModel.goBack
                  : null,
              theme: theme,
            ),
            _NavButton(
              icon: Icons.arrow_forward_ios_rounded,
              onTap: viewModel.activeTab?.canGoForward == true
                  ? viewModel.goForward
                  : null,
              theme: theme,
            ),
            _NavButton(
              icon: viewModel.isCurrentPageBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              onTap: viewModel.toggleBookmark,
              theme: theme,
              isActive: viewModel.isCurrentPageBookmarked,
            ),
            _NavButton(
              icon: Icons.search_rounded,
              onTap: viewModel.toggleFindBar,
              theme: theme,
            ),
            _NavButton(
              icon: Icons.more_horiz_rounded,
              onTap: () => _showBrowserMenu(context),
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }

  void _showBrowserMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: neuTheme.baseColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          _BrowserMenuSheet(viewModel: viewModel, theme: theme),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final ThemeData theme;
  final bool isActive;

  const _NavButton({
    required this.icon,
    required this.onTap,
    required this.theme,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return IconButton(
      onPressed: onTap != null ? () => onTap!() : null,
      // Animated icon swap (bookmark filled/outline, etc.)
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          icon,
          key: ValueKey(icon),
          color: isActive
              ? theme.colorScheme.primary
              : enabled
                  ? theme.iconTheme.color
                  : theme.disabledColor,
          size: 22,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Tab Drawer – grid view of open tabs
// ─────────────────────────────────────────────

class _TabDrawer extends StatelessWidget {
  final BrowserViewModel viewModel;
  final ThemeData theme;
  final NeumorphicThemeData neuTheme;

  const _TabDrawer({
    super.key,
    required this.viewModel,
    required this.theme,
    required this.neuTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${viewModel.tabs.length} Tabs',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: viewModel.toggleTabDrawer,
                    child: const Text('Done'),
                  ),
                  IconButton(
                    icon: Icon(
                        Icons.add, color: theme.colorScheme.primary),
                    onPressed: viewModel.addTab,
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: viewModel.tabs.length,
            itemBuilder: (context, index) {
              final tab = viewModel.tabs[index];
              final isActive = index == viewModel.activeTabIndex;
              // Staggered entrance animation per card
              return TweenAnimatedWrapper(
                delay: Duration(milliseconds: 50 * index),
                duration: const Duration(milliseconds: 350),
                child: _TabCard(
                  tab: tab,
                  isActive: isActive,
                  onTap: () => viewModel.switchTab(index),
                  onClose: () => viewModel.closeTab(index),
                  theme: theme,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TabCard extends StatelessWidget {
  final BrowserTab tab;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onClose;
  final ThemeData theme;

  const _TabCard({
    required this.tab,
    required this.isActive,
    required this.onTap,
    required this.onClose,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      // Animated border for active state
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? theme.colorScheme.primary
                : Colors.grey.shade300,
            width: isActive ? 2.5 : 1,
          ),
          color: theme.cardColor,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: isActive
                    ? theme.colorScheme.primary.withOpacity(0.1)
                    : Colors.grey.shade100,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(11)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tab.title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isActive
                            ? theme.colorScheme.primary
                            : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: onClose,
                    child: Icon(Icons.close,
                        size: 16, color: theme.hintColor),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _TabPreview(
                screenshot: tab.screenshot,
                url: tab.url,
                theme: theme,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPreview extends StatelessWidget {
  final Uint8List? screenshot;
  final String url;
  final ThemeData theme;

  const _TabPreview({
    required this.screenshot,
    required this.url,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    if (screenshot != null && screenshot!.isNotEmpty) {
      return Image.memory(
        screenshot!,
        fit: BoxFit.cover,
        width: double.infinity,
        alignment: Alignment.topCenter,
        gaplessPlayback: true,
      );
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.language,
            size: 28,
            color: theme.hintColor.withOpacity(0.3),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              Uri.tryParse(url)?.host ?? url,
              style: TextStyle(fontSize: 11, color: theme.hintColor),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Find on Page Bar
// ─────────────────────────────────────────────

class _FindBar extends StatelessWidget {
  final BrowserViewModel viewModel;
  final ThemeData theme;

  const _FindBar({required this.viewModel, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: theme.cardColor,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              autofocus: true,
              onChanged: viewModel.updateFindQuery,
              decoration: InputDecoration(
                hintText: 'Find on page',
                hintStyle:
                    TextStyle(color: theme.hintColor, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
              ),
              style: const TextStyle(fontSize: 14),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_up, size: 20),
            onPressed: viewModel.findPrevious,
          ),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down, size: 20),
            onPressed: viewModel.findNext,
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: viewModel.toggleFindBar,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Browser Menu (bottom sheet)
// ─────────────────────────────────────────────

class _BrowserMenuSheet extends StatelessWidget {
  final BrowserViewModel viewModel;
  final ThemeData theme;

  const _BrowserMenuSheet(
      {required this.viewModel, required this.theme});

  @override
  Widget build(BuildContext context) {
    final actions = [
      _MenuAction(
        icon: Icons.add,
        label: 'New Tab',
        onTap: () {
          Navigator.pop(context);
          viewModel.addTab();
        },
      ),
      _MenuAction(
        icon: viewModel.isCurrentPageBookmarked
            ? Icons.bookmark
            : Icons.bookmark_border,
        label: 'Bookmark',
        onTap: () {
          viewModel.toggleBookmark();
          Navigator.pop(context);
        },
      ),
      _MenuAction(
        icon: Icons.share_rounded,
        label: 'Share',
        onTap: () => Navigator.pop(context),
      ),
      _MenuAction(
        icon: Icons.search,
        label: 'Find',
        onTap: () {
          Navigator.pop(context);
          viewModel.toggleFindBar();
        },
      ),
    ];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          // Staggered animated menu actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (int i = 0; i < actions.length; i++)
                TweenAnimatedWrapper(
                  delay: Duration(milliseconds: 80 * i),
                  duration: const Duration(milliseconds: 300),
                  child: actions[i],
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          _MenuTile(
            icon: Icons.history,
            label: 'History',
            onTap: () {
              Navigator.pop(context);
              _showHistory(context);
            },
          ),
          _MenuTile(
            icon: Icons.bookmark_rounded,
            label: 'Bookmarks',
            onTap: () {
              Navigator.pop(context);
              _showBookmarks(context);
            },
          ),
          _MenuTile(
            icon: Icons.cookie_rounded,
            label: 'Cookies',
            onTap: () {
              Navigator.pop(context);
              _showCookies(context);
            },
          ),
          _MenuTile(
            icon: Icons.desktop_mac_rounded,
            label: 'Desktop Mode',
            trailing: Switch(
              value: viewModel.isDesktopMode,
              onChanged: (_) => viewModel.toggleDesktopMode(),
            ),
            onTap: viewModel.toggleDesktopMode,
          ),
          _MenuTile(
            icon: Icons.javascript_rounded,
            label: 'JavaScript',
            trailing: Switch(
              value: viewModel.isJavaScriptEnabled,
              onChanged: (_) => viewModel.toggleJavaScript(),
            ),
            onTap: viewModel.toggleJavaScript,
          ),
          _MenuTile(
            icon: Icons.delete_sweep_rounded,
            label: 'Clear Browsing Data',
            isDestructive: true,
            onTap: () {
              viewModel.clearBrowsingData();
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _showHistory(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, scrollController) => _HistorySheet(
          viewModel: viewModel,
          scrollController: scrollController,
        ),
      ),
    );
  }

  void _showBookmarks(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, scrollController) => _BookmarksSheet(
          viewModel: viewModel,
          scrollController: scrollController,
        ),
      ),
    );
  }

  void _showCookies(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, scrollController) => _CookiesSheet(
          viewModel: viewModel,
          scrollController: scrollController,
        ),
      ),
    );
  }
}

class _MenuAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuAction(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool isDestructive;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.red : null;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: TextStyle(color: color)),
      trailing:
          trailing ?? const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }
}

// ─────────────────────────────────────────────
//  History Sheet
// ─────────────────────────────────────────────

class _HistorySheet extends StatelessWidget {
  final BrowserViewModel viewModel;
  final ScrollController scrollController;

  const _HistorySheet(
      {required this.viewModel, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('History',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {
                  viewModel.clearHistory();
                  Navigator.pop(context);
                },
                child: const Text('Clear All',
                    style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ),
        Expanded(
          child: viewModel.history.isEmpty
              ? Center(
                  child: Text('No history yet',
                      style: TextStyle(color: theme.hintColor)),
                )
              : ListView.builder(
                  controller: scrollController,
                  itemCount: viewModel.history.length,
                  itemBuilder: (_, index) {
                    final entry = viewModel.history[index];
                    return ListTile(
                      title: Text(entry.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        entry.url,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12, color: theme.hintColor),
                      ),
                      trailing: Text(
                        _formatTime(entry.visitedAt),
                        style: TextStyle(
                            fontSize: 11, color: theme.hintColor),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        viewModel.loadUrl(entry.url);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

// ─────────────────────────────────────────────
//  Bookmarks Sheet
// ─────────────────────────────────────────────

class _BookmarksSheet extends StatelessWidget {
  final BrowserViewModel viewModel;
  final ScrollController scrollController;

  const _BookmarksSheet(
      {required this.viewModel, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Bookmarks',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context)),
            ],
          ),
        ),
        Expanded(
          child: viewModel.bookmarks.isEmpty
              ? Center(
                  child: Text('No bookmarks yet',
                      style: TextStyle(color: theme.hintColor)),
                )
              : ListView.builder(
                  controller: scrollController,
                  itemCount: viewModel.bookmarks.length,
                  itemBuilder: (_, index) {
                    final bookmark = viewModel.bookmarks[index];
                    return ListTile(
                      leading: Icon(Icons.bookmark,
                          color: theme.colorScheme.primary),
                      title: Text(bookmark.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        bookmark.url,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12, color: theme.hintColor),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 20),
                        onPressed: () =>
                            viewModel.toggleBookmark(),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        viewModel.loadUrl(bookmark.url);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Cookies Sheet
// ─────────────────────────────────────────────

class _CookiesSheet extends StatefulWidget {
  final BrowserViewModel viewModel;
  final ScrollController scrollController;

  const _CookiesSheet(
      {required this.viewModel, required this.scrollController});

  @override
  State<_CookiesSheet> createState() => _CookiesSheetState();
}

class _CookiesSheetState extends State<_CookiesSheet> {
  List<Cookie> _cookies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCookies();
  }

  Future<void> _loadCookies() async {
    final cookies =
        await widget.viewModel.getCookiesForCurrentPage();
    if (!mounted) return;
    setState(() {
      _cookies = cookies;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Cookies',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () async {
                  await widget.viewModel.deleteAllCookies();
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Delete All',
                    style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ),
        if (_loading)
          const Expanded(
              child: Center(child: CircularProgressIndicator()))
        else
          Expanded(
            child: _cookies.isEmpty
                ? Center(
                    child: Text('No cookies for this page',
                        style:
                            TextStyle(color: theme.hintColor)),
                  )
                : ListView.builder(
                    controller: widget.scrollController,
                    itemCount: _cookies.length,
                    itemBuilder: (_, index) {
                      final cookie = _cookies[index];
                      return ListTile(
                        title: Text(cookie.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          cookie.value.toString(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12,
                              color: theme.hintColor),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                              Icons.delete_outline,
                              size: 20),
                          onPressed: () async {
                            await widget.viewModel
                                .deleteCookie(cookie.name);
                            _loadCookies();
                          },
                        ),
                      );
                    },
                  ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Native Home Page Widget
// ─────────────────────────────────────────────

class _HomePageWidget extends StatefulWidget {
  final BrowserViewModel viewModel;
  final ThemeData theme;
  final NeumorphicThemeData neuTheme;

  const _HomePageWidget({
    required this.viewModel,
    required this.theme,
    required this.neuTheme,
  });

  @override
  State<_HomePageWidget> createState() => _HomePageWidgetState();
}

class _HomePageWidgetState extends State<_HomePageWidget> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    _searchController.clear();
    widget.viewModel.loadUrl(q);
  }

  void _showAddShortcutDialog() {
    final nameCtrl = TextEditingController();
    final urlCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        final theme = widget.theme;
        return AlertDialog(
          backgroundColor: widget.neuTheme.baseColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Add Shortcut',
              style: TextStyle(
                  color: theme.textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.w700,
                  fontSize: 18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  hintText: 'Name',
                  hintStyle: TextStyle(color: theme.hintColor),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                ),
                style: TextStyle(color: theme.textTheme.bodyMedium?.color),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: urlCtrl,
                decoration: InputDecoration(
                  hintText: 'URL (e.g. google.com)',
                  hintStyle: TextStyle(color: theme.hintColor),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                ),
                style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                keyboardType: TextInputType.url,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel',
                  style: TextStyle(color: theme.hintColor)),
            ),
            TextButton(
              onPressed: () {
                var url = urlCtrl.text.trim();
                final name = nameCtrl.text.trim();
                if (url.isEmpty) return;
                if (!url.startsWith('http://') &&
                    !url.startsWith('https://')) {
                  url = 'https://$url';
                }
                widget.viewModel.addManualBookmark(
                    url, name.isEmpty ? url : name);
                Navigator.pop(ctx);
              },
              child: Text('Add',
                  style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );
  }

  String _faviconUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return '${uri.scheme}://${uri.host}/favicon.ico';
    } catch (_) {
      return '';
    }
  }

  String _hostInitial(String url) {
    try {
      final host = Uri.parse(url).host.replaceAll('www.', '');
      return host.isNotEmpty ? host[0].toUpperCase() : '?';
    } catch (_) {
      return '?';
    }
  }

  String _hostLabel(String url) {
    try {
      return Uri.parse(url).host.replaceAll('www.', '');
    } catch (_) {
      return url;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final bookmarks = widget.viewModel.bookmarks;
    final history = widget.viewModel.history;

    return ColoredBox(
      color: widget.neuTheme.baseColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            Center(
              child: Text(
                'Search the web',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Neumorphic(
              style: NeumorphicStyle(
                depth: -3,
                intensity: 0.7,
                boxShape: NeumorphicBoxShape.roundRect(
                    BorderRadius.circular(24)),
              ),
              child: TextField(
                controller: _searchController,
                onSubmitted: _onSearch,
                style: TextStyle(
                  fontSize: 15,
                  color: theme.textTheme.bodyMedium?.color,
                ),
                decoration: InputDecoration(
                  hintText: 'Search Google or enter URL',
                  hintStyle:
                      TextStyle(color: theme.hintColor, fontSize: 15),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 14),
                  border: InputBorder.none,
                  isDense: true,
                  suffixIcon: IconButton(
                    icon: Icon(Icons.search,
                        color: theme.colorScheme.primary),
                    onPressed: () =>
                        _onSearch(_searchController.text),
                  ),
                ),
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.go,
              ),
            ),

            const SizedBox(height: 28),

            // Shortcuts / Bookmarks
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SHORTCUTS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: theme.hintColor,
                  ),
                ),
                GestureDetector(
                  onTap: _showAddShortcutDialog,
                  child: Icon(Icons.add_circle_outline,
                      size: 20, color: theme.colorScheme.primary),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (bookmarks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.bookmark_border_rounded,
                          size: 36,
                          color: theme.hintColor.withOpacity(0.3)),
                      const SizedBox(height: 8),
                      Text(
                        'No shortcuts yet. Tap + to add one.',
                        style: TextStyle(
                            fontSize: 13, color: theme.hintColor),
                      ),
                    ],
                  ),
                ),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final bookmark in bookmarks)
                    _ShortcutTile(
                      url: bookmark.url,
                      label: bookmark.title.isNotEmpty
                          ? bookmark.title
                          : _hostLabel(bookmark.url),
                      faviconUrl: _faviconUrl(bookmark.url),
                      initial: _hostInitial(bookmark.url),
                      theme: theme,
                      neuTheme: widget.neuTheme,
                      onTap: () =>
                          widget.viewModel.loadUrl(bookmark.url),
                      onLongPress: () =>
                          widget.viewModel.removeBookmarkByUrl(
                              bookmark.url),
                    ),
                  _AddTile(
                    theme: theme,
                    neuTheme: widget.neuTheme,
                    onTap: _showAddShortcutDialog,
                  ),
                ],
              ),

            const SizedBox(height: 28),

            // Recent history
            if (history.isNotEmpty) ...[
              Text(
                'RECENTLY VISITED',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final entry in history.take(8))
                    _ShortcutTile(
                      url: entry.url,
                      label: entry.title.isNotEmpty
                          ? entry.title
                          : _hostLabel(entry.url),
                      faviconUrl: _faviconUrl(entry.url),
                      initial: _hostInitial(entry.url),
                      theme: theme,
                      neuTheme: widget.neuTheme,
                      onTap: () =>
                          widget.viewModel.loadUrl(entry.url),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  final String url;
  final String label;
  final String faviconUrl;
  final String initial;
  final ThemeData theme;
  final NeumorphicThemeData neuTheme;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _ShortcutTile({
    required this.url,
    required this.label,
    required this.faviconUrl,
    required this.initial,
    required this.theme,
    required this.neuTheme,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            Neumorphic(
              style: NeumorphicStyle(
                depth: 3,
                intensity: 0.6,
                boxShape: NeumorphicBoxShape.roundRect(
                    BorderRadius.circular(14)),
              ),
              padding: const EdgeInsets.all(14),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  faviconUrl,
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Text(
                    initial,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: theme.hintColor),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  final ThemeData theme;
  final NeumorphicThemeData neuTheme;
  final VoidCallback onTap;

  const _AddTile({
    required this.theme,
    required this.neuTheme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            Neumorphic(
              style: NeumorphicStyle(
                depth: 3,
                intensity: 0.6,
                boxShape: NeumorphicBoxShape.roundRect(
                    BorderRadius.circular(14)),
              ),
              padding: const EdgeInsets.all(14),
              child: Icon(
                Icons.add_rounded,
                size: 24,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Add',
              style: TextStyle(fontSize: 11, color: theme.hintColor),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Native Error Page Widget
// ─────────────────────────────────────────────

class _ErrorPageWidget extends StatelessWidget {
  final ({String icon, String title, String desc}) errorInfo;
  final VoidCallback onRetry;
  final NeumorphicThemeData neuTheme;
  final ThemeData theme;

  const _ErrorPageWidget({
    required this.errorInfo,
    required this.onRetry,
    required this.neuTheme,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: neuTheme.baseColor,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                errorInfo.icon,
                style: const TextStyle(fontSize: 56),
              ),
              const SizedBox(height: 20),
              Text(
                errorInfo.title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: theme.textTheme.bodyLarge?.color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                errorInfo.desc,
                style: TextStyle(
                  fontSize: 14,
                  color: theme.hintColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              NeumorphicButton(
                onPressed: onRetry,
                style: NeumorphicStyle(
                  depth: 4,
                  intensity: 0.6,
                  boxShape: NeumorphicBoxShape.roundRect(
                      BorderRadius.circular(14)),
                ),
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 14),
                child: Text(
                  'Try Again',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
