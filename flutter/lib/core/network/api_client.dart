import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../l10n/l10n.dart';
import '../config/app_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnreachable => statusCode == null;

  @override
  String toString() => statusCode == null
      ? 'ApiException: $message'
      : 'ApiException($statusCode): $message';
}

/// Thin JSON REST client for the teammate's FastAPI service.
///
/// Centralizes base URL, timeout, auth header and error conversion so
/// repositories only deal with decoded JSON.
class ApiClient {
  ApiClient(
    this.config, {
    http.Client? httpClient,
    this.demoUserId,
    this.languageCode = 'th',
  }) : _http = httpClient ?? http.Client();

  final AppConfig config;
  final http.Client _http;

  /// Sent as `X-Demo-User` for backend debugging only. The backend must NOT
  /// treat it as an authorization decision.
  final String? demoUserId;

  /// Sent as `Accept-Language` so FastAPI can localize labels/templates.
  final String languageCode;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Accept-Language': languageCode,
    if (config.devAuthToken != null)
      'Authorization': 'Bearer ${config.devAuthToken}',
    'X-Demo-User': ?demoUserId,
  };

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = config.apiBaseUrl.endsWith('/')
        ? config.apiBaseUrl.substring(0, config.apiBaseUrl.length - 1)
        : config.apiBaseUrl;
    return Uri.parse('$base$path').replace(queryParameters: query);
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send(() => _http.get(_uri(path, query), headers: _headers));

  Future<dynamic> post(String path, [Object? body]) => _send(
    () => _http.post(
      _uri(path),
      headers: _headers,
      body: jsonEncode(body ?? const {}),
    ),
  );

  Future<dynamic> patch(String path, [Object? body]) => _send(
    () => _http.patch(
      _uri(path),
      headers: _headers,
      body: jsonEncode(body ?? const {}),
    ),
  );

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(config.timeout);
    } on TimeoutException {
      throw ApiException(l10nFor(languageCode).apiTimeout);
    } catch (e) {
      throw ApiException(l10nFor(languageCode).apiUnreachable('$e'));
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    }
    String message = 'HTTP ${response.statusCode}';
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map && decoded['detail'] != null) {
        message = decoded['detail'].toString();
      }
    } catch (_) {}
    throw ApiException(message, statusCode: response.statusCode);
  }
}
