DateTime? parseDate(dynamic v) =>
    v == null ? null : DateTime.parse(v as String).toLocal();

String? dateToJson(DateTime? d) => d?.toUtc().toIso8601String();

List<String> stringList(dynamic v) =>
    v == null ? <String>[] : (v as List).map((e) => e.toString()).toList();

Map<String, String> stringMap(dynamic v) => v == null
    ? <String, String>{}
    : (v as Map).map((k, val) => MapEntry(k.toString(), val?.toString() ?? ''));

double? parseDouble(dynamic v) => v == null ? null : (v as num).toDouble();
