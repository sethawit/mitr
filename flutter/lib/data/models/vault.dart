import 'json.dart';

/// A file the patient keeps for their family (ID card copy, deeds, policy).
class VaultFile {
  const VaultFile({
    required this.id,
    required this.name,
    required this.sizeBytes,
    required this.uploadedAt,
    this.note,
    this.category = 'other',
    this.release = 'after_passing',
    this.audience,
    this.sharedWith = const [],
  });

  final String id;
  final String name;
  final int sizeBytes;
  final DateTime uploadedAt;
  final String? note;

  /// `identity`, `insurance`, `property`, `bank`, `medical`, `other`.
  final String category;

  /// `now` or `after_passing`: when family with access may open it.
  final String release;

  /// Who besides the owner may open it: `private`, `selected` (the members
  /// in [sharedWith]) or `circle` (everyone given document access). Only the
  /// owner is told; null for everyone else.
  final String? audience;
  final List<String> sharedWith;

  factory VaultFile.fromJson(Map<String, dynamic> j) => VaultFile(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    sizeBytes: j['sizeBytes'] as int? ?? 0,
    uploadedAt: parseDate(j['uploadedAt']) ?? DateTime.now(),
    note: j['note'] as String?,
    category: j['category'] as String? ?? 'other',
    release: j['release'] as String? ?? 'after_passing',
    audience: j['audience'] as String?,
    sharedWith: stringList(j['sharedWith']),
  );
}

/// A message the patient leaves for one or more people.
class LastMessage {
  const LastMessage({
    required this.id,
    required this.recipients,
    required this.body,
    required this.updatedAt,
    this.recipientMemberIds = const [],
    this.deliver = 'after_passing',
    this.deliverOn,
    this.releasedAt,
  });

  final String id;
  final String recipients;
  final String body;
  final DateTime updatedAt;

  /// Family members who receive it once the passing is verified.
  final List<String> recipientMemberIds;

  /// `after_passing` or `date` ([deliverOn], never before the passing).
  final String deliver;
  final DateTime? deliverOn;
  final DateTime? releasedAt;

  factory LastMessage.fromJson(Map<String, dynamic> j) => LastMessage(
    id: j['id'] as String,
    recipients: j['recipients'] as String? ?? '',
    body: j['body'] as String? ?? '',
    updatedAt: parseDate(j['updatedAt']) ?? DateTime.now(),
    recipientMemberIds: stringList(j['recipientMemberIds']),
    deliver: j['deliver'] as String? ?? 'after_passing',
    deliverOn: parseDate(j['deliverOn']),
    releasedAt: parseDate(j['releasedAt']),
  );
}

/// Help the team arranges by phone: a lawyer for the will, house cleaning,
/// moving or donating belongings, or organizing everything after a passing.
enum ServiceKind {
  lawyer,
  cleaning,
  organize,
  passing,
  grief,
  concierge,
  insurance;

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
