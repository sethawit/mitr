import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../l10n/l10n.dart';
import '../../data/sources/api_data_source.dart';
import '../config/app_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => statusCode == null
      ? 'ApiException: $message'
      : 'ApiException($statusCode): $message';
}

/// Thin JSON REST client for the Mitr API.
///
/// Centralizes base URL, timeout, auth header and error conversion so
/// repositories only deal with decoded JSON.
class ApiClient implements ApiDataSource {
  ApiClient(
    this.config, {
    http.Client? httpClient,
    this.token,
    this.languageCode = 'th',
    this.subjectId,
    this.reauthToken,
  }) : _http = httpClient ?? http.Client();

  /// Sent as `X-Reauth` after the password was entered again.
  final String? reauthToken;

  /// Whose records requests act on, when not the caller's own (`?for=`).
  final String? subjectId;

  /// The same client acting on the caller's own records, whatever the
  /// Family view has selected.
  @override
  ApiClient get own => subjectId == null
      ? this
      : ApiClient(
          config,
          httpClient: _http,
          token: token,
          languageCode: languageCode,
          reauthToken: reauthToken,
        );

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
    'X-Reauth': ?reauthToken,
  };

  Map<String, String> get _headers => {
    ..._auth,
    'Content-Type': 'application/json',
  };

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = config.apiBaseUrl.endsWith('/')
        ? config.apiBaseUrl.substring(0, config.apiBaseUrl.length - 1)
        : config.apiBaseUrl;
    final q = {...?query, 'for': ?subjectId};
    return Uri.parse(
      '$base$path',
    ).replace(queryParameters: q.isEmpty ? null : q);
  }

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send(() => _http.get(_uri(path, query), headers: _headers));

  @override
  Future<dynamic> post(String path, [Object? body]) => _send(
    () => _http.post(
      _uri(path),
      headers: _headers,
      body: jsonEncode(body ?? const {}),
    ),
  );

  @override
  Future<dynamic> patch(String path, [Object? body]) => _send(
    () => _http.patch(
      _uri(path),
      headers: _headers,
      body: jsonEncode(body ?? const {}),
    ),
  );

  @override
  Future<dynamic> put(String path, [Object? body]) => _send(
    () => _http.put(
      _uri(path),
      headers: _headers,
      body: jsonEncode(body ?? const {}),
    ),
  );

  /// Raw bytes (a document download).
  @override
  Future<List<int>> getBytes(String path) async {
    final http.Response response;
    try {
      response = await _http
          .get(_uri(path), headers: _auth)
          .timeout(config.timeout);
    } on TimeoutException {
      throw ApiException(l10nFor(languageCode).apiTimeout);
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.bodyBytes;
    }
    throw ApiException(
      'HTTP ${response.statusCode}',
      statusCode: response.statusCode,
    );
  }

  /// DELETE with a JSON body (deleting an account needs the password).
  @override
  Future<dynamic> deleteWith(String path, Object body) => _send(
    () => _http.delete(_uri(path), headers: _headers, body: jsonEncode(body)),
  );

  @override
  Future<dynamic> delete(String path) =>
      _send(() => _http.delete(_uri(path), headers: _headers));

  /// `multipart/form-data` with one `file` field and plain [fields].
  @override
  Future<dynamic> upload(
    String path,
    String filename,
    List<int> bytes, {
    Map<String, String> fields = const {},
  }) => _send(() async {
    final request = http.MultipartRequest('POST', _uri(path))
      ..headers.addAll(_auth)
      ..fields.addAll(fields)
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
