import 'json.dart';

enum UserRole {
  patient,
  caregiver,
  organizer,
  admin;

  static UserRole fromName(String name) =>
      values.firstWhere((r) => r.name == name, orElse: () => UserRole.patient);
}

/// Categories a patient can grant or revoke independently.
enum ShareScope {
  careWishes('care_wishes'),
  funeralWishes('funeral_wishes'),
  documents('documents'),
  insurance('insurance'),
  lastWill('last_will');

  const ShareScope(this.code);
  final String code;

  static ShareScope? fromCode(String code) {
    for (final s in values) {
      if (s.code == code) return s;
    }
    return null;
  }
}

class DemoUser {
  const DemoUser({
    required this.id,
    required this.name,
    required this.role,
    this.patientId,
    this.contactId,
    this.subtitle,
  });

  final String id;
  final String name;
  final UserRole role;

  /// Patient this persona is linked to (patient self, caregiver's patient).
  final String? patientId;

  /// Key used in a patient's access grants (caregiver id or `care-team`).
  final String? contactId;
  final String? subtitle;

  factory DemoUser.fromJson(Map<String, dynamic> j) => DemoUser(
    id: j['id'] as String,
    name: j['name'] as String,
    role: UserRole.fromName(j['role'] as String),
    patientId: j['patientId'] as String?,
    contactId: j['contactId'] as String?,
    subtitle: j['subtitle'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role.name,
    'patientId': patientId,
    'contactId': contactId,
    'subtitle': subtitle,
  };
}

class PatientSummary {
  const PatientSummary({
    required this.id,
    required this.displayName,
    this.age,
    this.deathVerifiedAt,
    this.afterDeathNomineeId,
  });

  final String id;
  final String displayName;
  final int? age;

  /// SIMULATED only — set by the demo admin.
  final DateTime? deathVerifiedAt;
  final String? afterDeathNomineeId;

  PatientSummary copyWith({
    DateTime? deathVerifiedAt,
    bool clearDeath = false,
  }) => PatientSummary(
    id: id,
    displayName: displayName,
    age: age,
    deathVerifiedAt: clearDeath
        ? null
        : (deathVerifiedAt ?? this.deathVerifiedAt),
    afterDeathNomineeId: afterDeathNomineeId,
  );

  factory PatientSummary.fromJson(Map<String, dynamic> j) => PatientSummary(
    id: j['id'] as String,
    displayName: j['displayName'] as String,
    age: j['age'] as int?,
    deathVerifiedAt: parseDate(j['deathVerifiedAt']),
    afterDeathNomineeId: j['afterDeathNomineeId'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'displayName': displayName,
    'age': age,
    'deathVerifiedAt': dateToJson(deathVerifiedAt),
    'afterDeathNomineeId': afterDeathNomineeId,
  };
}

/// A trusted contact plus what the patient has chosen to share with them.
class AccessGrant {
  const AccessGrant({
    required this.contactId,
    required this.contactName,
    required this.relation,
    required this.scopes,
    required this.status,
    required this.updatedAt,
    this.phone,
    this.hasAppAccount = false,
  });

  final String contactId;
  final String contactName;
  final String relation;
  final String? phone;
  final bool hasAppAccount;
  final Set<ShareScope> scopes;

  /// `not_shared`, `shared`, `revoked`.
  final String status;
  final DateTime updatedAt;

  bool allows(ShareScope s) => scopes.contains(s);

  AccessGrant copyWith({
    Set<ShareScope>? scopes,
    String? status,
    DateTime? updatedAt,
  }) => AccessGrant(
    contactId: contactId,
    contactName: contactName,
    relation: relation,
    phone: phone,
    hasAppAccount: hasAppAccount,
    scopes: scopes ?? this.scopes,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory AccessGrant.fromJson(Map<String, dynamic> j) => AccessGrant(
    contactId: j['contactId'] as String,
    contactName: j['contactName'] as String? ?? j['contactId'] as String,
    relation: j['relation'] as String? ?? '',
    phone: j['phone'] as String?,
    hasAppAccount: j['hasAppAccount'] as bool? ?? false,
    scopes: stringList(
      j['scopes'],
    ).map(ShareScope.fromCode).whereType<ShareScope>().toSet(),
    status: j['status'] as String? ?? 'not_shared',
    updatedAt: parseDate(j['updatedAt']) ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'contactId': contactId,
    'contactName': contactName,
    'relation': relation,
    'phone': phone,
    'hasAppAccount': hasAppAccount,
    'scopes': scopes.map((s) => s.code).toList(),
    'status': status,
    'updatedAt': dateToJson(updatedAt),
  };
}
