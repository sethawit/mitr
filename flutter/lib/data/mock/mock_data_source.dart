import 'dart:convert';

import '../../core/network/api_client.dart';
import '../sources/api_data_source.dart';
import 'mock_store.dart';

/// Answers the repositories from [MockStore] instead of the network, as the
/// signed-in demo person ([token] is `demo:<email>`).
class MockDataSource implements ApiDataSource {
  MockDataSource(
    this.store, {
    this.token,
    this.languageCode = 'th',
    this.subjectId,
    this.reauthToken,
  });

  final String? reauthToken;

  final MockStore store;
  final String? token;
  final String languageCode;
  final String? subjectId;

  String? get _who => token != null && token!.startsWith(MockStore.tokenPrefix)
      ? token!.substring(MockStore.tokenPrefix.length)
      : null;

  @override
  MockDataSource get own => subjectId == null
      ? this
      : MockDataSource(
          store,
          token: token,
          languageCode: languageCode,
          reauthToken: reauthToken,
        );

  Future<dynamic> _call(
    String method,
    String path, {
    Map<String, String> query = const {},
    Object? body,
  }) async {
    final (status, json) = store.handle(
      method,
      path,
      query: query,
      who: _who,
      lang: languageCode,
      subject: subjectId,
      stepUp: reauthToken != null,
      // What the server would have parsed from the request body.
      body: body == null ? null : jsonDecode(jsonEncode(body)),
    );
    // Through JSON, as over the network: plain JSON types, and a copy the
    // caller cannot change the store through.
    if (status >= 200 && status < 300) {
      return json == null ? null : jsonDecode(jsonEncode(json));
    }
    final detail = json is Map ? json['detail'] : null;
    throw ApiException('${detail ?? 'HTTP $status'}', statusCode: status);
  }

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _call('GET', path, query: query ?? const {});

  @override
  Future<dynamic> post(String path, [Object? body]) =>
      _call('POST', path, body: body ?? const {});

  @override
  Future<dynamic> patch(String path, [Object? body]) =>
      _call('PATCH', path, body: body ?? const {});

  @override
  Future<dynamic> put(String path, [Object? body]) =>
      _call('PUT', path, body: body ?? const {});

  @override
  Future<dynamic> delete(String path) => _call('DELETE', path);

  @override
  Future<dynamic> deleteWith(String path, Object body) =>
      _call('DELETE', path, body: body);

  @override
  Future<dynamic> upload(
    String path,
    String filename,
    List<int> bytes, {
    Map<String, String> fields = const {},
  }) => _call(
    'POST',
    path,
    body: {...fields, 'name': filename, 'sizeBytes': bytes.length},
  );

  /// Demo documents have no content of their own; a download gets a note.
  @override
  Future<List<int>> getBytes(String path) async =>
      utf8.encode('Mitr demo document. Real files are kept by the Mitr API.');
}
