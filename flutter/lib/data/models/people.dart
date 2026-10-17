import 'json.dart';

enum UserRole {
  patient('ผู้ป่วย', 'Patient'),
  caregiver('ผู้ดูแล', 'Caregiver'),
  clinician('พยาบาล/แพทย์', 'Clinician'),
  organizer('ผู้จัดงานศพ', 'Funeral organizer'),
  admin('ผู้ดูแลระบบสาธิต', 'Demo admin');

  const UserRole(this.labelTh, this.labelEn);
  final String labelTh;
  final String labelEn;

  static UserRole fromName(String name) =>
      values.firstWhere((r) => r.name == name, orElse: () => UserRole.patient);
}

/// Categories a patient can grant or revoke independently.
enum ShareScope {
  careWishes(
    'care_wishes',
    'ความประสงค์การดูแล (What matters to me / Living Will)',
  ),
  funeralWishes('funeral_wishes', 'ความประสงค์งานศพ'),
  treatment('treatment', 'ข้อมูลการรักษา'),
  symptoms('symptoms', 'อาการและการเช็กอิน'),
  documents('documents', 'เอกสารทั่วไป'),
  insurance('insurance', 'ประกัน'),
  lastWill('last_will', 'พินัยกรรม / มรดก');

  const ShareScope(this.code, this.labelTh);
  final String code;
  final String labelTh;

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
    this.demoHn,
    this.age,
    this.diagnosis,
    this.stage,
    this.treatmentType,
    this.regimen,
    this.nextVisitAt,
    this.deathVerifiedAt,
    this.afterDeathNomineeId,
  });

  final String id;
  final String displayName;
  final String? demoHn;
  final int? age;
  final String? diagnosis;
  final String? stage;
  final String? treatmentType;
  final String? regimen;
  final DateTime? nextVisitAt;

  /// SIMULATED only — set by the demo admin.
  final DateTime? deathVerifiedAt;
  final String? afterDeathNomineeId;

  bool get onChemotherapy => treatmentType == 'chemotherapy';

  PatientSummary copyWith({
    DateTime? deathVerifiedAt,
    bool clearDeath = false,
  }) => PatientSummary(
    id: id,
    displayName: displayName,
    demoHn: demoHn,
    age: age,
    diagnosis: diagnosis,
    stage: stage,
    treatmentType: treatmentType,
    regimen: regimen,
    nextVisitAt: nextVisitAt,
    deathVerifiedAt: clearDeath
        ? null
        : (deathVerifiedAt ?? this.deathVerifiedAt),
    afterDeathNomineeId: afterDeathNomineeId,
  );

  factory PatientSummary.fromJson(Map<String, dynamic> j) => PatientSummary(
    id: j['id'] as String,
    displayName: j['displayName'] as String,
    demoHn: j['demoHn'] as String?,
    age: j['age'] as int?,
    diagnosis: j['diagnosis'] as String?,
    stage: j['stage'] as String?,
    treatmentType: j['treatmentType'] as String?,
    regimen: j['regimen'] as String?,
    nextVisitAt: parseDate(j['nextVisitAt']),
    deathVerifiedAt: parseDate(j['deathVerifiedAt']),
    afterDeathNomineeId: j['afterDeathNomineeId'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'displayName': displayName,
    'demoHn': demoHn,
    'age': age,
    'diagnosis': diagnosis,
    'stage': stage,
    'treatmentType': treatmentType,
    'regimen': regimen,
    'nextVisitAt': dateToJson(nextVisitAt),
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
    this.isCareTeam = false,
  });

  final String contactId;
  final String contactName;
  final String relation;
  final String? phone;
  final bool hasAppAccount;
  final bool isCareTeam;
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
    isCareTeam: isCareTeam,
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
    isCareTeam: j['isCareTeam'] as bool? ?? false,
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
    'isCareTeam': isCareTeam,
    'scopes': scopes.map((s) => s.code).toList(),
    'status': status,
    'updatedAt': dateToJson(updatedAt),
  };
}
