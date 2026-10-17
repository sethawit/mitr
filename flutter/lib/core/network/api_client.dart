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
    this.token,
    this.languageCode = 'th',
  }) : _http = httpClient ?? http.Client();

  final AppConfig config;
  final http.Client _http;

  /// Bearer token from sign-in; [AppConfig.devAuthToken] when signed out.
  final String? token;

  /// Sent as `Accept-Language` so FastAPI can localize labels/templates.
  final String languageCode;

  Map<String, String> get _auth => {
    'Accept': 'application/json',
    'Accept-Language': languageCode,
    if ((token ?? config.devAuthToken) case final t?)
      'Authorization': 'Bearer $t',
  };

  Map<String, String> get _headers => {
    ..._auth,
    'Content-Type': 'application/json',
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

  Future<dynamic> put(String path, [Object? body]) => _send(
    () => _http.put(
      _uri(path),
      headers: _headers,
      body: jsonEncode(body ?? const {}),
    ),
  );

  Future<dynamic> delete(String path) =>
      _send(() => _http.delete(_uri(path), headers: _headers));

  /// `multipart/form-data` with one `file` field.
  Future<dynamic> upload(String path, String filename, List<int> bytes) =>
      _send(() async {
        final request = http.MultipartRequest('POST', _uri(path))
          ..headers.addAll(_auth)
          ..files.add(
            http.MultipartFile.fromBytes('file', bytes, filename: filename),
          );
        return http.Response.fromStream(await _http.send(request));
      });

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
