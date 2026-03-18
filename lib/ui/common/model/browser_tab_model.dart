import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class BrowserTab extends Equatable {
  final String id;
  final String url;
  final String title;
  final String? favicon;
  final bool isLoading;
  final int progress;
  final bool canGoBack;
  final bool canGoForward;
  final InAppWebViewController? controller;
  final Uint8List? screenshot;

  const BrowserTab({
    required this.id,
    this.url = 'about:blank',
    this.title = 'New Tab',
    this.favicon,
    this.isLoading = false,
    this.progress = 0,
    this.canGoBack = false,
    this.canGoForward = false,
    this.controller,
    this.screenshot,
  });

  BrowserTab copyWith({
    String? url,
    String? title,
    String? favicon,
    bool? isLoading,
    int? progress,
    bool? canGoBack,
    bool? canGoForward,
    InAppWebViewController? controller,
    Uint8List? screenshot,
  }) {
    return BrowserTab(
      id: id,
      url: url ?? this.url,
      title: title ?? this.title,
      favicon: favicon ?? this.favicon,
      isLoading: isLoading ?? this.isLoading,
      progress: progress ?? this.progress,
      canGoBack: canGoBack ?? this.canGoBack,
      canGoForward: canGoForward ?? this.canGoForward,
      controller: controller ?? this.controller,
      screenshot: screenshot ?? this.screenshot,
    );
  }

  // Keep screenshot OUT of props — Equatable would do a deep byte comparison
  @override
  List<Object?> get props => [id, url, title, isLoading, progress];
}

class HistoryEntry extends Equatable {
  final String url;
  final String title;
  final DateTime visitedAt;

  const HistoryEntry({
    required this.url,
    required this.title,
    required this.visitedAt,
  });

  @override
  List<Object?> get props => [url, title, visitedAt];
}

class Bookmark extends Equatable {
  final String url;
  final String title;
  final DateTime createdAt;

  const Bookmark({
    required this.url,
    required this.title,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [url, title];
}
