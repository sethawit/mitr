/// Where the repositories get their JSON: the Mitr API over HTTP
/// (`ApiClient`), or the recorded demo data (`MockDataSource`) until a
/// production API is deployed. Both answer the same paths with the same
/// shapes and throw `ApiException` the same way.
abstract interface class ApiDataSource {
  /// The same source acting on the caller's own records, whatever the
  /// Family view has selected.
  ApiDataSource get own;

  Future<dynamic> get(String path, {Map<String, String>? query});
  Future<dynamic> post(String path, [Object? body]);
  Future<dynamic> patch(String path, [Object? body]);
  Future<dynamic> put(String path, [Object? body]);
  Future<dynamic> delete(String path);

  /// DELETE with a JSON body (deleting an account needs the password).
  Future<dynamic> deleteWith(String path, Object body);

  /// `multipart/form-data` with one `file` field and plain [fields].
  Future<dynamic> upload(
    String path,
    String filename,
    List<int> bytes, {
    Map<String, String> fields = const {},
  });

  /// Raw bytes (a document download).
  Future<List<int>> getBytes(String path);
}
