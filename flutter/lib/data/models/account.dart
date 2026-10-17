import 'json.dart';

/// Who is using the app. A patient owns a plan; a family member joins a
/// patient's plan with an invitation code and sees only what they need.
enum AccountRole {
  patient,
  family;

  static AccountRole fromName(String? n) =>
      values.firstWhere((v) => v.name == n, orElse: () => patient);
}

/// Question asked when the password is forgotten.
enum SecurityQuestion {
  careMost('care_most'),
  birthPlace('birth_place'),
  firstSchool('first_school');

  const SecurityQuestion(this.code);
  final String code;

  static SecurityQuestion fromCode(String? c) =>
      values.firstWhere((v) => v.code == c, orElse: () => careMost);
}

class Account {
  const Account({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.patientId,
    this.patientName,
  });

  final String id;
  final String email;
  final String name;
  final AccountRole role;

  /// The plan owner: the patient's own id, or the patient a family member
  /// joined.
  final String patientId;

  /// Shown to family members ("You are helping ...").
  final String? patientName;

  bool get isPatient => role == AccountRole.patient;

  factory Account.fromJson(Map<String, dynamic> j) => Account(
    id: j['id'] as String,
    email: j['email'] as String,
    name: j['name'] as String? ?? '',
    role: AccountRole.fromName(j['role'] as String?),
    patientId: j['patientId'] as String,
    patientName: j['patientName'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'role': role.name,
    'patientId': patientId,
    'patientName': patientName,
  };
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
    required this.question,
    required this.answer,
    this.inviteCode,
    this.planAnswers = const [],
  });

  final String email;
  final String password;
  final String name;
  final SecurityQuestion question;
  final String answer;

  /// Set when a family member joins a patient's plan.
  final String? inviteCode;

  /// The onboarding answers, so the plan seen before sign-up is kept.
  final List<Map<String, dynamic>> planAnswers;

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'name': name,
    'securityQuestion': question.code,
    'securityAnswer': answer,
    'inviteCode': ?inviteCode,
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
  });

  final String id;
  final String patientId;
  final String name;
  final String relation;
  final String code;
  final bool joined;
  final DateTime createdAt;

  FamilyMember copyWith({bool? joined}) => FamilyMember(
    id: id,
    patientId: patientId,
    name: name,
    relation: relation,
    code: code,
    joined: joined ?? this.joined,
    createdAt: createdAt,
  );

  factory FamilyMember.fromJson(Map<String, dynamic> j) => FamilyMember(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    name: j['name'] as String? ?? '',
    relation: j['relation'] as String? ?? '',
    code: j['code'] as String,
    joined: j['joined'] as bool? ?? false,
    createdAt: parseDate(j['createdAt']) ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'name': name,
    'relation': relation,
    'code': code,
    'joined': joined,
    'createdAt': dateToJson(createdAt),
  };
}

/// What an invitation code resolves to, shown before a family member signs
/// up.
class InviteInfo {
  const InviteInfo({
    required this.code,
    required this.patientName,
    required this.name,
    required this.relation,
  });

  final String code;
  final String patientName;
  final String name;
  final String relation;

  factory InviteInfo.fromJson(Map<String, dynamic> j) => InviteInfo(
    code: j['code'] as String,
    patientName: j['patientName'] as String? ?? '',
    name: j['name'] as String? ?? '',
    relation: j['relation'] as String? ?? '',
  );
}
