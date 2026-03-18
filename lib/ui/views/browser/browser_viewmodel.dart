import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/base_viewmodel.dart';
import 'package:template_project/ui/common/model/browser_tab_model.dart';
import 'package:template_project/ui/services/browser_service.dart';

class BrowserViewModel extends AppBaseViewModel {
  final _browserService = locator<BrowserService>();

  List<BrowserTab> get tabs => _browserService.tabs;
  int get activeTabIndex => _browserService.activeTabIndex;
  BrowserTab? get activeTab => _browserService.activeTab;

  List<HistoryEntry> get history => _browserService.history;
  List<Bookmark> get bookmarks => _browserService.bookmarks;

  bool get isDesktopMode => _browserService.isDesktopMode;
  bool get isJavaScriptEnabled => _browserService.isJavaScriptEnabled;

  bool _showTabDrawer = false;
  bool get showTabDrawer => _showTabDrawer;

  bool _showFindBar = false;
  bool get showFindBar => _showFindBar;

  String _findQuery = '';
  String get findQuery => _findQuery;

  final Map<String, String> _failedUrls = {};
  final Set<String> _errorLoadingTabs = {};
  bool isErrorLoading(String tabId) => _errorLoadingTabs.contains(tabId);

  @override
  List<ListenableServiceMixin> get listenableServices => [
        ...super.listenableServices,
        _browserService,
      ];

  void initialise({String? initialUrl}) {
    if (tabs.isEmpty) {
      if (initialUrl != null) {
        _browserService.addTab(url: initialUrl);
      } else {
        _browserService.addTab();
      }
    }
  }

  // ── Tab Actions ──

  void addTab({String? url}) {
    _browserService.addTab(url: url);
    _showTabDrawer = false;
    rebuildUi();
  }

  void closeTab(int index) {
    _browserService.closeTab(index);
    if (tabs.isEmpty) addTab();
  }

  void switchTab(int index) {
    _browserService.switchTab(index);
    _showTabDrawer = false;
    rebuildUi();
  }

  Future<void> toggleTabDrawer() async {
    if (!_showTabDrawer && activeTab != null) {
      await _browserService.captureTabScreenshot(activeTab!.id);
    }
    _showTabDrawer = !_showTabDrawer;
    rebuildUi();
  }

  // ── WebView Callbacks ──

  void onWebViewCreated(InAppWebViewController controller, String tabId) {
    _browserService.updateTab(
        tabId, (tab) => tab.copyWith(controller: controller));

    controller.addJavaScriptHandler(
      handlerName: 'getHomeData',
      callback: (args) => _browserService.getHomePageData(),
    );
    controller.addJavaScriptHandler(
      handlerName: 'onSearch',
      callback: (args) {
        if (args.isNotEmpty) loadUrl(args[0].toString());
      },
    );
    controller.addJavaScriptHandler(
      handlerName: 'onNavigate',
      callback: (args) {
        if (args.isNotEmpty) loadUrl(args[0].toString());
      },
    );
    controller.addJavaScriptHandler(
      handlerName: 'onRetry',
      callback: (args) {
        final url = _failedUrls.remove(tabId);
        if (url != null) {
          controller.loadUrl(urlRequest: URLRequest(url: WebUri(url)));
        }
      },
    );

    final tab = _browserService.tabs.firstWhere(
      (t) => t.id == tabId,
      orElse: () => const BrowserTab(id: ''),
    );
    if (tab.url == BrowserService.homePageUrl) {
      _loadHomePage(controller);
    }
  }

  Future<void> _loadHomePage(InAppWebViewController controller) async {
    final html = await rootBundle.loadString('assets/browser/home.html');
    await controller.loadData(
      data: html,
      baseUrl: WebUri(BrowserService.homePageUrl),
      historyUrl: WebUri(BrowserService.homePageUrl),
    );
  }

  void onLoadStart(String tabId, WebUri? url) {
    _browserService.updateTab(
      tabId,
      (tab) => tab.copyWith(
        url: url?.toString() ?? tab.url,
        isLoading: true,
      ),
    );
  }

  Future<void> onLoadStop(String tabId, WebUri? url) async {
    _errorLoadingTabs.remove(tabId);

    final tab = _browserService.tabs.firstWhere(
      (t) => t.id == tabId,
      orElse: () => const BrowserTab(id: ''),
    );
    if (tab.id.isEmpty) return;

    final controller = tab.controller;
    final canGoBack = await controller?.canGoBack() ?? false;
    final canGoForward = await controller?.canGoForward() ?? false;
    final title = await controller?.getTitle() ?? '';

    _browserService.updateTab(
      tabId,
      (t) => t.copyWith(
        url: url?.toString() ?? t.url,
        title: title.isNotEmpty ? title : t.title,
        isLoading: false,
        progress: 100,
        canGoBack: canGoBack,
        canGoForward: canGoForward,
      ),
    );

    if (url != null && title.isNotEmpty) {
      _browserService.addHistoryEntry(url.toString(), title);
    }

    await _browserService.captureTabScreenshot(tabId);
  }

  void onProgressChanged(String tabId, int progress) {
    _browserService.updateTab(
      tabId,
      (tab) => tab.copyWith(progress: progress),
    );
  }

  Future<void> onUpdateVisitedHistory(String tabId, WebUri? url) async {
    final tab = _browserService.tabs.firstWhere(
      (t) => t.id == tabId,
      orElse: () => const BrowserTab(id: ''),
    );
    if (tab.id.isEmpty) return;

    final controller = tab.controller;
    final canGoBack = await controller?.canGoBack() ?? false;
    final canGoForward = await controller?.canGoForward() ?? false;

    _browserService.updateTab(
      tabId,
      (t) => t.copyWith(
        url: url?.toString() ?? t.url,
        canGoBack: canGoBack,
        canGoForward: canGoForward,
      ),
    );
  }

  // ── Error Handling ──

  Future<void> _loadErrorPage(
    InAppWebViewController controller,
    String icon,
    String title,
    String description,
  ) async {
    var html = await rootBundle.loadString('assets/browser/error.html');
    html = html
        .replaceAll('{{ERROR_ICON}}', icon)
        .replaceAll('{{ERROR_TITLE}}', title)
        .replaceAll('{{ERROR_DESC}}', description);
    await controller.loadData(
      data: html,
      baseUrl: WebUri('about:error'),
      historyUrl: WebUri('about:error'),
    );
  }

  static const _internalSchemes = ['about:home', 'about:error', 'about:blank'];

  bool _isInternalUrl(String? url) {
    if (url == null) return false;
    return _internalSchemes.any((s) => url.startsWith(s));
  }

  Future<void> onReceivedError(
    String tabId,
    WebResourceRequest request,
    WebResourceError error,
  ) async {
    if (request.isForMainFrame == false) return;
    final failedUrl = request.url?.toString();
    if (_isInternalUrl(failedUrl)) return;
    if (failedUrl != null) _failedUrls[tabId] = failedUrl;

    _errorLoadingTabs.add(tabId);
    rebuildUi();

    final mapped = _mapWebResourceError(error.type);
    final tab = _browserService.tabs.firstWhere(
      (t) => t.id == tabId,
      orElse: () => const BrowserTab(id: ''),
    );
    final ctrl = tab.controller;
    if (ctrl != null) {
      await _loadErrorPage(ctrl, mapped.icon, mapped.title, mapped.desc);
      _browserService.updateTab(tabId, (t) => t.copyWith(isLoading: false));
    }
  }

  Future<void> onReceivedHttpError(
    String tabId,
    WebResourceRequest request,
    WebResourceResponse response,
  ) async {
    if (request.isForMainFrame == false) return;
    final failedUrl = request.url?.toString();
    if (_isInternalUrl(failedUrl)) return;
    final statusCode = response.statusCode ?? 0;
    if (statusCode < 400) return;

    if (failedUrl != null) _failedUrls[tabId] = failedUrl;

    _errorLoadingTabs.add(tabId);
    rebuildUi();

    final mapped = _mapHttpError(statusCode);
    final tab = _browserService.tabs.firstWhere(
      (t) => t.id == tabId,
      orElse: () => const BrowserTab(id: ''),
    );
    final ctrl = tab.controller;
    if (ctrl != null) {
      await _loadErrorPage(ctrl, mapped.icon, mapped.title, mapped.desc);
      _browserService.updateTab(tabId, (t) => t.copyWith(isLoading: false));
    }
  }

  ({String icon, String title, String desc}) _mapWebResourceError(
      WebResourceErrorType? type) {
    if (type == WebResourceErrorType.HOST_LOOKUP) {
      return (
        icon: '📡',
        title: 'No Internet Connection',
        desc: 'Check your network connection and try again.',
      );
    } else if (type == WebResourceErrorType.TIMEOUT) {
      return (
        icon: '⏳',
        title: 'Connection Timed Out',
        desc: 'The server took too long to respond.',
      );
    } else if (type == WebResourceErrorType.CANNOT_CONNECT_TO_HOST) {
      return (
        icon: '🔌',
        title: 'Connection Failed',
        desc: 'Unable to connect to the server.',
      );
    } else if (type == WebResourceErrorType.SECURE_CONNECTION_FAILED ||
        type == WebResourceErrorType.SERVER_CERTIFICATE_UNTRUSTED) {
      return (
        icon: '🔒',
        title: 'Connection Not Secure',
        desc: 'This site has a security issue.',
      );
    } else if (type == WebResourceErrorType.CANCELLED) {
      return (
        icon: '🚫',
        title: 'Request Cancelled',
        desc: 'The page load was cancelled.',
      );
    }
    return (
      icon: '⚠️',
      title: 'Something Went Wrong',
      desc: 'The page could not be loaded.',
    );
  }

  ({String icon, String title, String desc}) _mapHttpError(int statusCode) {
    if (statusCode == 400) {
      return (
        icon: '⚠️',
        title: 'Bad Request',
        desc: 'The request could not be understood.',
      );
    } else if (statusCode == 401) {
      return (
        icon: '🔑',
        title: 'Authentication Required',
        desc: 'You need to sign in to access this page.',
      );
    } else if (statusCode == 403) {
      return (
        icon: '🚷',
        title: 'Access Denied',
        desc: "You don't have permission to view this page.",
      );
    } else if (statusCode == 404) {
      return (
        icon: '🔍',
        title: 'Page Not Found',
        desc: "The page you're looking for doesn't exist.",
      );
    } else if (statusCode == 408) {
      return (
        icon: '⏳',
        title: 'Request Timeout',
        desc: 'The server took too long to respond.',
      );
    } else if (statusCode == 429) {
      return (
        icon: '🚦',
        title: 'Too Many Requests',
        desc: 'Please wait a moment and try again.',
      );
    } else if (statusCode >= 500) {
      return (
        icon: '🖥️',
        title: 'Server Error',
        desc: 'The server encountered a problem.',
      );
    }
    return (
      icon: '⚠️',
      title: 'Something Went Wrong',
      desc: 'An unexpected error occurred.',
    );
  }

  // ── Navigation ──

  Future<void> goBack() => _browserService.goBack();
  Future<void> goForward() => _browserService.goForward();
  Future<void> reload() => _browserService.reload();
  Future<void> stopLoading() => _browserService.stopLoading();
  Future<void> loadUrl(String url) => _browserService.loadUrl(url);

  Future<void> goHome() async {
    final controller = activeTab?.controller;
    if (controller == null) return;
    await _loadHomePage(controller);
    _browserService.updateTab(
      activeTab!.id,
      (tab) => tab.copyWith(
          url: BrowserService.homePageUrl, title: 'Home'),
    );
  }

  // ── Bookmarks ──

  void toggleBookmark() {
    final tab = activeTab;
    if (tab == null) return;
    if (_browserService.isBookmarked(tab.url)) {
      _browserService.removeBookmark(tab.url);
    } else {
      _browserService.addBookmark(tab.url, tab.title);
    }
  }

  bool get isCurrentPageBookmarked =>
      activeTab != null && _browserService.isBookmarked(activeTab!.url);

  // ── Cookies ──

  Future<List<Cookie>> getCookiesForCurrentPage() async {
    if (activeTab == null) return [];
    return _browserService.getCookies(activeTab!.url);
  }

  Future<void> deleteCookie(String name) async {
    if (activeTab == null) return;
    await _browserService.deleteCookie(activeTab!.url, name);
  }

  Future<void> deleteAllCookies() => _browserService.deleteAllCookies();

  // ── Settings ──

  void toggleDesktopMode() => _browserService.toggleDesktopMode();
  void toggleJavaScript() => _browserService.toggleJavaScript();

  // ── Find on Page ──

  void toggleFindBar() {
    _showFindBar = !_showFindBar;
    if (!_showFindBar) {
      _findQuery = '';
      _browserService.closeFindOnPage();
    }
    rebuildUi();
  }

  void updateFindQuery(String query) {
    _findQuery = query;
    _browserService.findOnPage(query);
  }

  void findNext() => _browserService.findNext();
  void findPrevious() => _browserService.findPrevious();

  // ── History ──

  void clearHistory() => _browserService.clearHistory();

  // ── Clear All Data ──

  void clearBrowsingData() {
    _browserService.clearHistory();
    _browserService.deleteAllCookies();
  }

  InAppWebViewSettings get webViewSettings => InAppWebViewSettings(
        javaScriptEnabled: isJavaScriptEnabled,
        preferredContentMode: isDesktopMode
            ? UserPreferredContentMode.DESKTOP
            : UserPreferredContentMode.MOBILE,
        allowsInlineMediaPlayback: true,
        mediaPlaybackRequiresUserGesture: false,
        mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
        useOnDownloadStart: true,
        useShouldOverrideUrlLoading: true,
        supportMultipleWindows: true,
        allowsBackForwardNavigationGestures: true,
      );
}
