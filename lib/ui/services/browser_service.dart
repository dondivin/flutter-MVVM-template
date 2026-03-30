import 'dart:typed_data';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/model/browser_tab_model.dart';
import 'package:fileshare/ui/services/logger_service.dart';

class BrowserService with ListenableServiceMixin {
  static const String homePageUrl = 'about:home';

  final List<BrowserTab> _tabs = [];
  List<BrowserTab> get tabs => List.unmodifiable(_tabs);

  int _activeTabIndex = -1;
  int get activeTabIndex => _activeTabIndex;

  BrowserTab? get activeTab =>
      _activeTabIndex >= 0 && _activeTabIndex < _tabs.length
          ? _tabs[_activeTabIndex]
          : null;

  final List<HistoryEntry> _history = [];
  List<HistoryEntry> get history => List.unmodifiable(_history);

  final List<Bookmark> _bookmarks = [];
  List<Bookmark> get bookmarks => List.unmodifiable(_bookmarks);

  bool _isDesktopMode = false;
  bool get isDesktopMode => _isDesktopMode;

  bool _isJavaScriptEnabled = true;
  bool get isJavaScriptEnabled => _isJavaScriptEnabled;

  final CookieManager _cookieManager = CookieManager.instance();
  CookieManager get cookieManager => _cookieManager;

  // ── Tab Management ──

  String addTab({String? url}) {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final isHome = url == null;
    final tab = BrowserTab(
      id: id,
      url: isHome ? homePageUrl : url,
      title: isHome ? 'Home' : 'New Tab',
    );
    _tabs.add(tab);
    _activeTabIndex = _tabs.length - 1;
    notifyListeners();
    return id;
  }

  void closeTab(int index) {
    if (index < 0 || index >= _tabs.length) return;
    _tabs.removeAt(index);
    if (_tabs.isEmpty) {
      _activeTabIndex = -1;
    } else if (_activeTabIndex >= _tabs.length) {
      _activeTabIndex = _tabs.length - 1;
    }
    notifyListeners();
  }

  Future<void> switchTab(int index) async {
    if (index < 0 || index >= _tabs.length) return;
    if (activeTab != null) {
      await captureTabScreenshot(activeTab!.id);
    }
    _activeTabIndex = index;
    notifyListeners();
  }

  void updateTab(String tabId, BrowserTab Function(BrowserTab) updater) {
    final index = _tabs.indexWhere((t) => t.id == tabId);
    if (index == -1) return;
    _tabs[index] = updater(_tabs[index]);
    notifyListeners();
  }

  // ── Screenshots ──

  Future<void> captureTabScreenshot(String tabId) async {
    final index = _tabs.indexWhere((t) => t.id == tabId);
    if (index == -1) return;
    final controller = _tabs[index].controller;
    if (controller == null) return;

    try {
      final Uint8List? bytes = await controller.takeScreenshot(
        screenshotConfiguration: ScreenshotConfiguration(
          compressFormat: CompressFormat.JPEG,
          quality: 40,
        ),
      );
      if (bytes != null && bytes.isNotEmpty) {
        _tabs[index] = _tabs[index].copyWith(screenshot: bytes);
        notifyListeners();
      }
    } catch (_) {}
  }

  // ── Navigation ──

  Future<void> goBack() async {
    final controller = activeTab?.controller;
    if (controller != null && (activeTab?.canGoBack ?? false)) {
      await controller.goBack();
    }
  }

  Future<void> goForward() async {
    final controller = activeTab?.controller;
    if (controller != null && (activeTab?.canGoForward ?? false)) {
      await controller.goForward();
    }
  }

  Future<void> reload() async {
    await activeTab?.controller?.reload();
  }

  Future<void> stopLoading() async {
    await activeTab?.controller?.stopLoading();
  }

  Future<void> loadUrl(String url) async {
    if (activeTab == null) return;
    String sanitized = url.trim();
    if (!sanitized.startsWith('http://') && !sanitized.startsWith('https://')) {
      if (sanitized.contains('.') && !sanitized.contains(' ')) {
        sanitized = 'https://$sanitized';
      } else {
        sanitized =
            'https://www.google.com/search?q=${Uri.encodeComponent(sanitized)}';
      }
    }
    await activeTab!.controller
        ?.loadUrl(urlRequest: URLRequest(url: WebUri(sanitized)));
  }

  // ── History ──

  void addHistoryEntry(String url, String title) {
    if (url == homePageUrl || url == 'about:blank') return;
    _history.insert(
      0,
      HistoryEntry(url: url, title: title, visitedAt: DateTime.now()),
    );
    if (_history.length > 500) _history.removeLast();
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }

  // ── Bookmarks ──

  void addBookmark(String url, String title) {
    if (_bookmarks.any((b) => b.url == url)) return;
    _bookmarks.add(Bookmark(url: url, title: title, createdAt: DateTime.now()));
    notifyListeners();
  }

  void removeBookmark(String url) {
    _bookmarks.removeWhere((b) => b.url == url);
    notifyListeners();
  }

  bool isBookmarked(String url) => _bookmarks.any((b) => b.url == url);

  // ── Home Page Data ──

  Map<String, dynamic> getHomePageData() {
    return {
      'bookmarks': _bookmarks
          .map((b) => {
                'url': b.url,
                'title': b.title,
              })
          .toList(),
      'history': _history
          .take(10)
          .map((h) => {
                'url': h.url,
                'title': h.title,
                'visitedAt': h.visitedAt.millisecondsSinceEpoch,
              })
          .toList(),
    };
  }

  // ── Cookies ──

  Future<List<Cookie>> getCookies(String url) async {
    try {
      return await _cookieManager.getCookies(url: WebUri(url));
    } catch (e) {
      LoggerService.error('Failed to get cookies', error: e);
      return [];
    }
  }

  Future<void> deleteCookie(String url, String name) async {
    await _cookieManager.deleteCookie(url: WebUri(url), name: name);
  }

  Future<void> deleteAllCookies() async {
    await _cookieManager.deleteAllCookies();
    notifyListeners();
  }

  // ── Settings ──

  void toggleDesktopMode() {
    _isDesktopMode = !_isDesktopMode;
    notifyListeners();
  }

  void toggleJavaScript() {
    _isJavaScriptEnabled = !_isJavaScriptEnabled;
    notifyListeners();
  }

  // ── Find on Page ──

  // ignore: deprecated_member_use
  Future<void> findOnPage(String query) async {
    if (query.isEmpty) {
      // ignore: deprecated_member_use
      await activeTab?.controller?.clearMatches();
    } else {
      // ignore: deprecated_member_use
      await activeTab?.controller?.findAllAsync(find: query);
    }
  }

  Future<void> findNext() async {
    // ignore: deprecated_member_use
    await activeTab?.controller?.findNext(forward: true);
  }

  Future<void> findPrevious() async {
    // ignore: deprecated_member_use
    await activeTab?.controller?.findNext(forward: false);
  }

  Future<void> closeFindOnPage() async {
    // ignore: deprecated_member_use
    await activeTab?.controller?.clearMatches();
  }
}
