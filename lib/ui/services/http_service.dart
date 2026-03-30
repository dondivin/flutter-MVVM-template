import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/services/connectivity_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';

class HttpService {
  static const Duration defaultTimeout = Duration(seconds: 30);

  final http.Client _client;
  final Duration timeout;

  HttpService({this.timeout = defaultTimeout}) : _client = http.Client();

  Future<http.Response> get(
    Uri url, {
    Map<String, String>? headers,
    Duration? requestTimeout,
  }) async {
    return _execute('GET', () => _client.get(url, headers: headers),
        url: url, requestTimeout: requestTimeout);
  }

  Future<http.Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Duration? requestTimeout,
  }) async {
    return _execute('POST', () => _client.post(url, headers: headers, body: body),
        url: url, requestTimeout: requestTimeout);
  }

  Future<http.Response> put(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Duration? requestTimeout,
  }) async {
    return _execute('PUT', () => _client.put(url, headers: headers, body: body),
        url: url, requestTimeout: requestTimeout);
  }

  Future<http.Response> delete(
    Uri url, {
    Map<String, String>? headers,
    Duration? requestTimeout,
  }) async {
    return _execute('DELETE', () => _client.delete(url, headers: headers),
        url: url, requestTimeout: requestTimeout);
  }

  Future<Map<String, dynamic>> getJson(
    Uri url, {
    Map<String, String>? headers,
  }) async {
    final response = await get(url, headers: {
      'Content-Type': 'application/json',
      ...?headers,
    });
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> postJson(
    Uri url, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final response = await post(
      url,
      headers: {'Content-Type': 'application/json', ...?headers},
      body: body != null ? jsonEncode(body) : null,
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<http.Response> _execute(
    String method,
    Future<http.Response> Function() request, {
    required Uri url,
    Duration? requestTimeout,
  }) async {
    final effectiveTimeout = requestTimeout ?? timeout;
    try {
      return await request().timeout(effectiveTimeout);
    } on SocketException {
      LoggerService.warning('HTTP $method network error: $url', tag: 'HTTP');
      _reportOffline();
      rethrow;
    } on TimeoutException {
      LoggerService.warning('HTTP $method timeout: $url', tag: 'HTTP');
      _reportOffline();
      rethrow;
    } catch (e) {
      LoggerService.error('HTTP $method error: $url', tag: 'HTTP', error: e);
      rethrow;
    }
  }

  void _reportOffline() {
    try {
      final connectivity = locator<ConnectivityService>();
      connectivity.checkConnectivity();
    } catch (_) {}
  }

  void dispose() {
    _client.close();
  }
}
