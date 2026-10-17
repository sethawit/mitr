import 'json.dart';

/// A file the patient keeps for their family (ID card copy, deeds, policy).
class VaultFile {
  const VaultFile({
    required this.id,
    required this.name,
    required this.sizeBytes,
    required this.uploadedAt,
    this.note,
  });

  final String id;
  final String name;
  final int sizeBytes;
  final DateTime uploadedAt;
  final String? note;

  factory VaultFile.fromJson(Map<String, dynamic> j) => VaultFile(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    sizeBytes: j['sizeBytes'] as int? ?? 0,
    uploadedAt: parseDate(j['uploadedAt']) ?? DateTime.now(),
    note: j['note'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sizeBytes': sizeBytes,
    'uploadedAt': dateToJson(uploadedAt),
    'note': note,
  };
}

/// A message the patient leaves for one or more people.
class LastMessage {
  const LastMessage({
    required this.id,
    required this.recipients,
    required this.body,
    required this.updatedAt,
  });

  final String id;
  final String recipients;
  final String body;
  final DateTime updatedAt;

  factory LastMessage.fromJson(Map<String, dynamic> j) => LastMessage(
    id: j['id'] as String,
    recipients: j['recipients'] as String? ?? '',
    body: j['body'] as String? ?? '',
    updatedAt: parseDate(j['updatedAt']) ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'recipients': recipients,
    'body': body,
    'updatedAt': dateToJson(updatedAt),
  };
}

/// Help the team arranges by phone: a lawyer for the will, house cleaning,
/// moving or donating belongings, or organizing everything after a passing.
enum ServiceKind {
  lawyer,
  cleaning,
  organize,
  passing;

  static ServiceKind fromName(String? n) =>
      values.firstWhere((v) => v.name == n, orElse: () => organize);
}

class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.patientId,
    required this.kind,
    required this.createdAt,
    this.note,
  });

  final String id;
  final String patientId;
  final ServiceKind kind;
  final DateTime createdAt;
  final String? note;

  factory ServiceRequest.fromJson(Map<String, dynamic> j) => ServiceRequest(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    kind: ServiceKind.fromName(j['kind'] as String?),
    createdAt: parseDate(j['createdAt']) ?? DateTime.now(),
    note: j['note'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'kind': kind.name,
    'createdAt': dateToJson(createdAt),
    'note': note,
  };
}
