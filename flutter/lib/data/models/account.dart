import 'json.dart';

/// Who is using the app. A patient owns a plan; a family member joins a
/// patient's plan with an invitation code and sees only what they need.
enum AccountRole {
  patient,
  family;

  static AccountRole fromName(String? n) =>
      values.firstWhere((v) => v.name == n, orElse: () => patient);
}

class Account {
  const Account({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.patientId,
    this.patientName,
    String? personId,
    this.caringFor = const [],
    this.emailVerified = true,
    this.consentNeeded = false,
  }) : personId = personId ?? patientId;

  final String id;
  final String email;
  final String name;
  final AccountRole role;

  /// The plan owner: the patient's own id, or the patient a family member
  /// joined.
  final String patientId;

  /// Shown to family members ("You are helping ...").
  final String? patientName;

  /// The person this account is; their own records hang off it.
  final String personId;

  /// People whose family circle this account belongs to.
  final List<CaredFor> caringFor;
  final bool emailVerified;

  /// Terms or privacy not (or no longer) agreed: ask before going on.
  final bool consentNeeded;

  bool get isPatient => role == AccountRole.patient;

  factory Account.fromJson(Map<String, dynamic> j) => Account(
    id: j['id'] as String,
    email: j['email'] as String,
    name: j['name'] as String? ?? '',
    role: AccountRole.fromName(j['role'] as String?),
    patientId: j['patientId'] as String,
    patientName: j['patientName'] as String?,
    personId: j['personId'] as String?,
    caringFor: [
      for (final c in (j['caringFor'] as List? ?? const []))
        CaredFor.fromJson(c as Map<String, dynamic>),
    ],
    emailVerified: j['emailVerified'] as bool? ?? true,
    consentNeeded: j['consentNeeded'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'role': role.name,
    'patientId': patientId,
    'patientName': patientName,
    'personId': personId,
    'caringFor': [for (final c in caringFor) c.toJson()],
    'emailVerified': emailVerified,
    'consentNeeded': consentNeeded,
  };
}

/// Someone who added this account to their family circle.
class CaredFor {
  const CaredFor({required this.personId, required this.name});

  final String personId;
  final String name;

  /// The name to put in a sentence: the first word, e.g. "คุณมะลิ".
  String get shortName => name.split(' ').first;

  factory CaredFor.fromJson(Map<String, dynamic> j) => CaredFor(
    personId: j['personId'] as String,
    name: j['name'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {'personId': personId, 'name': name};
}

/// Signed-in account plus the bearer token FastAPI issued for it.
class AuthSession {
  const AuthSession({required this.account, required this.token});

  final Account account;
  final String token;

  factory AuthSession.fromJson(Map<String, dynamic> j) => AuthSession(
    account: Account.fromJson(j['account'] as Map<String, dynamic>),
    token: j['token'] as String,
  );

  Map<String, dynamic> toJson() => {
    'account': account.toJson(),
    'token': token,
  };
}

class SignUpRequest {
  const SignUpRequest({
    required this.email,
    required this.password,
    required this.name,
    this.consents = const ['terms', 'privacy'],
    this.inviteCode,
    this.orgCode,
    this.planAnswers = const [],
  });

  final String email;
  final String password;
  final String name;

  /// `terms` and `privacy` are required; `marketing` and `partner_sharing`
  /// are optional.
  final List<String> consents;

  /// Set when a family member joins a patient's plan.
  final String? inviteCode;

  /// An insurer's, hospital's or employer's code, when they offer Mitr.
  final String? orgCode;

  /// The onboarding answers, so the plan seen before sign-up is kept.
  final List<Map<String, dynamic>> planAnswers;

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'name': name,
    'consents': consents,
    'inviteCode': ?inviteCode,
    'orgCode': ?orgCode,
    'answers': planAnswers,
  };
}

/// A family member the patient invited. `pending` until they sign up with
/// [code].
class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.patientId,
    required this.name,
    required this.relation,
    required this.code,
    required this.joined,
    required this.createdAt,
    this.role = 'member',
    this.permissions = const {},
    this.sharesWithMe = const {},
    this.personId,
    this.codeExpiresAt,
  });

  final String id;
  final String patientId;
  final String name;
  final String relation;

  /// Empty for family members; only the patient sees invitation codes.
  final String code;

  /// When [code] stops working; null once they joined.
  final DateTime? codeExpiresAt;
  final bool joined;
  final DateTime createdAt;

  /// `coordinator` (leads the family's work, sees everything) or `member`.
  final String role;

  /// What a member may see: see `shareCategories`.
  final Set<String> permissions;

  /// Set once they joined; only the circle's owner sees it.
  final String? personId;

  /// What this member shares back with me (only in my own circle).
  final Set<String> sharesWithMe;

  bool get isCoordinator => role == 'coordinator';

  factory FamilyMember.fromJson(Map<String, dynamic> j) => FamilyMember(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    name: j['name'] as String? ?? '',
    relation: j['relation'] as String? ?? '',
    code: j['code'] as String,
    joined: j['joined'] as bool? ?? false,
    createdAt: parseDate(j['createdAt']) ?? DateTime.now(),
    role: j['role'] as String? ?? 'member',
    permissions: stringList(j['permissions']).toSet(),
    sharesWithMe: stringList(j['sharesWithMe']).toSet(),
    personId: j['personId'] as String?,
    codeExpiresAt: parseDate(j['codeExpiresAt']),
  );
}

/// What an invitation code resolves to, shown before a family member signs
/// up.
class InviteInfo {
  const InviteInfo({
    required this.code,
    required this.patientName,
    required this.relation,
  });

  final String code;
  final String patientName;
  final String relation;

  factory InviteInfo.fromJson(Map<String, dynamic> j) => InviteInfo(
    code: j['code'] as String,
    patientName: j['patientName'] as String? ?? '',
    relation: j['relation'] as String? ?? '',
  );
}

/// One thing a person agreed to (or did not).
class Consent {
  const Consent({
    required this.kind,
    required this.required,
    required this.granted,
    this.grantedAt,
  });

  /// `terms`, `privacy`, `marketing`, `partner_sharing`.
  final String kind;
  final bool required;
  final bool granted;
  final DateTime? grantedAt;

  factory Consent.fromJson(Map<String, dynamic> j) => Consent(
    kind: j['kind'] as String,
    required: j['required'] as bool? ?? false,
    granted: j['granted'] as bool? ?? false,
    grantedAt: parseDate(j['grantedAt']),
  );
}
