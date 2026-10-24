import 'care.dart';
import 'json.dart';
import 'therapy.dart';

/// The four things a patient picks for their funeral.
enum VendorKind {
  temple,
  coffin,
  flower,
  food;

  static VendorKind fromName(String? n) =>
      values.firstWhere((v) => v.name == n, orElse: () => temple);
}

/// A place the patient can pick so shops are sorted nearest first.
class ServiceArea {
  const ServiceArea({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
  });

  final String id;
  final String name;
  final double lat;
  final double lng;

  factory ServiceArea.fromJson(Map<String, dynamic> j) => ServiceArea(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'lat': lat,
    'lng': lng,
  };
}

class Vendor {
  const Vendor({
    required this.id,
    required this.kind,
    required this.name,
    required this.area,
    required this.price,
    required this.lat,
    required this.lng,
    this.detail,
    this.phone,
    this.distanceKm,
    this.tags = const {},
  });

  /// Shops further than this from the chosen area may be swapped for a
  /// nearby partner at a similar price.
  static const nearKm = 15.0;

  final String id;
  final VendorKind kind;
  final String name;
  final String area;

  /// Baht, package price.
  final double price;
  final double lat;
  final double lng;
  final String? detail;
  final String? phone;

  /// From the chosen area; set by the repository.
  final double? distanceKm;

  /// What preferences it fits: `buddhist`, `christian`, `muslim`, `thai`,
  /// `halal`, `vegetarian`, `white`, `colourful`, `simple`, `carved`,
  /// `budget`, `premium`.
  final Set<String> tags;

  bool get isNear => (distanceKm ?? 0) <= nearKm;

  factory Vendor.fromJson(Map<String, dynamic> j) => Vendor(
    id: j['id'] as String,
    kind: VendorKind.fromName(j['kind'] as String?),
    name: j['name'] as String? ?? '',
    area: j['area'] as String? ?? '',
    price: (j['price'] as num?)?.toDouble() ?? 0,
    lat: (j['lat'] as num?)?.toDouble() ?? 0,
    lng: (j['lng'] as num?)?.toDouble() ?? 0,
    detail: j['detail'] as String?,
    phone: j['phone'] as String?,
    distanceKm: parseDouble(j['distanceKm']),
    tags: stringList(j['tags']).toSet(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'name': name,
    'area': area,
    'price': price,
    'lat': lat,
    'lng': lng,
    'detail': detail,
    'phone': phone,
    'distanceKm': distanceKm,
    'tags': tags.toList(),
  };
}

/// How the patient wants the funeral to feel and what it may cost.
class FuneralPreferences {
  const FuneralPreferences({
    this.religion = 'buddhist',
    this.theme = 'traditional',
    this.song,
    this.food = 'thai',
    this.flowers = 'white',
    this.coffin = 'simple',
    this.hospitalId,
    this.budget = 'standard',
  });

  /// `buddhist`, `christian`, `muslim`, `other`, `none`.
  final String religion;

  /// `traditional`, `simple`, `celebration`.
  final String theme;

  /// A song or music to play, in the patient's words.
  final String? song;

  /// `thai`, `halal`, `vegetarian`.
  final String food;

  /// `white`, `colourful`.
  final String flowers;

  /// `simple`, `carved`.
  final String coffin;

  /// Where the body is collected from.
  final String? hospitalId;

  /// `low`, `standard`, `premium`.
  final String budget;

  factory FuneralPreferences.fromJson(Map<String, dynamic> j) =>
      FuneralPreferences(
        religion: j['religion'] as String? ?? 'buddhist',
        theme: j['theme'] as String? ?? 'traditional',
        song: j['song'] as String?,
        food: j['food'] as String? ?? 'thai',
        flowers: j['flowers'] as String? ?? 'white',
        coffin: j['coffin'] as String? ?? 'simple',
        hospitalId: j['hospitalId'] as String?,
        budget: j['budget'] as String? ?? 'standard',
      );

  Map<String, dynamic> toJson() => {
    'religion': religion,
    'theme': theme,
    'song': song,
    'food': food,
    'flowers': flowers,
    'coffin': coffin,
    'hospitalId': hospitalId,
    'budget': budget,
  };
}

/// Whether [v] has what the patient asked for its kind.
bool matchesPreference(Vendor v, FuneralPreferences p) => switch (v.kind) {
  VendorKind.temple => v.tags.contains(p.religion),
  VendorKind.coffin => v.tags.contains(p.coffin),
  VendorKind.flower => v.tags.contains(p.flowers),
  VendorKind.food => v.tags.contains(p.food),
};

enum PaymentMethod {
  card('card'),
  promptPay('promptpay');

  const PaymentMethod(this.code);
  final String code;

  static PaymentMethod? fromCode(String? c) {
    for (final m in values) {
      if (m.code == c) return m;
    }
    return null;
  }
}

/// The patient's funeral choices: one vendor per [VendorKind].
class FuneralOrder {
  const FuneralOrder({
    required this.patientId,
    this.areaId,
    this.picks = const {},
    this.vendors = const {},
    this.confirmedAt,
    this.paidAt,
    this.paymentMethod,
    this.paymentRef,
    this.preferences,
  });

  final String patientId;
  final String? areaId;
  final FuneralPreferences? preferences;

  /// Vendor id per kind.
  final Map<VendorKind, String> picks;

  /// The picked vendors, filled in by the repository for display.
  final Map<VendorKind, Vendor> vendors;

  /// Set when the patient confirmed (or paid); locked from then.
  final DateTime? confirmedAt;
  final DateTime? paidAt;
  final PaymentMethod? paymentMethod;
  final String? paymentRef;

  bool get isPaid => paidAt != null;
  bool get isConfirmed => confirmedAt != null || isPaid;
  bool get isComplete => VendorKind.values.every(picks.containsKey);
  double get total => vendors.values.fold(0, (s, v) => s + v.price);

  FuneralOrder copyWith({
    String? areaId,
    Map<VendorKind, String>? picks,
    Map<VendorKind, Vendor>? vendors,
    DateTime? confirmedAt,
    DateTime? paidAt,
    PaymentMethod? paymentMethod,
    String? paymentRef,
    FuneralPreferences? preferences,
  }) => FuneralOrder(
    patientId: patientId,
    preferences: preferences ?? this.preferences,
    areaId: areaId ?? this.areaId,
    picks: picks ?? this.picks,
    vendors: vendors ?? this.vendors,
    confirmedAt: confirmedAt ?? this.confirmedAt,
    paidAt: paidAt ?? this.paidAt,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    paymentRef: paymentRef ?? this.paymentRef,
  );

  factory FuneralOrder.fromJson(Map<String, dynamic> j) => FuneralOrder(
    patientId: j['patientId'] as String,
    areaId: j['areaId'] as String?,
    picks: {
      for (final e in stringMap(j['picks']).entries)
        VendorKind.fromName(e.key): e.value,
    },
    vendors: {
      for (final e in ((j['vendors'] as Map?) ?? const {}).entries)
        VendorKind.fromName(e.key as String): Vendor.fromJson(
          e.value as Map<String, dynamic>,
        ),
    },
    confirmedAt: parseDate(j['confirmedAt']),
    paidAt: parseDate(j['paidAt']),
    paymentMethod: PaymentMethod.fromCode(j['paymentMethod'] as String?),
    paymentRef: j['paymentRef'] as String?,
    preferences: j['preferences'] is Map<String, dynamic>
        ? FuneralPreferences.fromJson(j['preferences'] as Map<String, dynamic>)
        : null,
  );

  Map<String, dynamic> toJson() => {
    'patientId': patientId,
    'preferences': preferences?.toJson(),
    'areaId': areaId,
    'picks': picks.map((k, v) => MapEntry(k.name, v)),
    'vendors': vendors.map((k, v) => MapEntry(k.name, v.toJson())),
    'confirmedAt': dateToJson(confirmedAt),
    'paidAt': dateToJson(paidAt),
    'paymentMethod': paymentMethod?.code,
    'paymentRef': paymentRef,
  };
}

/// A payment the backend opened with 2C2P. Card payments continue on
/// [webPaymentUrl] (2C2P's hosted page, so the app never sees card numbers);
/// PromptPay shows [qrImageUrl].
class PaymentSession {
  const PaymentSession({
    required this.ref,
    required this.method,
    required this.amount,
    this.webPaymentUrl,
    this.qrImageUrl,
  });

  final String ref;
  final PaymentMethod method;
  final double amount;
  final String? webPaymentUrl;
  final String? qrImageUrl;

  factory PaymentSession.fromJson(Map<String, dynamic> j) => PaymentSession(
    ref: j['ref'] as String,
    method:
        PaymentMethod.fromCode(j['method'] as String?) ?? PaymentMethod.card,
    amount: (j['amount'] as num).toDouble(),
    webPaymentUrl: j['webPaymentUrl'] as String?,
    qrImageUrl: j['qrImageUrl'] as String?,
  );
}

/// The little a family member sees: where the funeral is and which company
/// takes care of the body.
/// Whether someone reported the signed-in person's passing.
class PassingReport {
  const PassingReport({this.status = 'none', this.reportedAt});

  final String status;
  final DateTime? reportedAt;

  factory PassingReport.fromJson(Map<String, dynamic> j) => PassingReport(
    status: j['status'] as String? ?? 'none',
    reportedAt: parseDate(j['reportedAt']),
  );
}

/// A reported passing: the Mitr team is checking it, has confirmed it, or
/// someone has said the confirmation is wrong.
enum PassingStage { checking, verified, disputed }

class FamilyView {
  const FamilyView({
    required this.patientName,
    this.temple,
    this.bodyCare,
    this.paid = false,
    this.confirmed = false,
    this.passingReportedAt,
    this.therapy = const [],
    this.passingStatus = 'none',
    this.caseSteps = const [],
    this.role = 'member',
    this.permissions = const {},
    this.myOpenTasks = 0,
    this.openFiles = 0,
    this.memberId,
  });

  final String patientName;

  /// Sessions the patient arranged for the people they love.
  final List<TherapyPlan> therapy;
  final Vendor? temple;
  final Vendor? bodyCare;
  final bool paid;

  /// Arranged with the team (paid or to be paid by arrangement).
  final bool confirmed;
  final DateTime? passingReportedAt;

  /// `none`, `reported` (staff are checking) or `verified`.
  final String passingStatus;
  final List<CaseStep> caseSteps;

  /// This family member's own role and what they may see.
  final String role;
  final Set<String> permissions;
  final int myOpenTasks;

  /// Documents this member may open now, whether or not they were given
  /// access to every document.
  final int openFiles;

  /// This family member's own id, for "my tasks".
  final String? memberId;

  bool can(String category) => permissions.contains(category);
  bool get isCoordinator => role == 'coordinator';

  /// Where a reported passing stands; null while none has been reported.
  PassingStage? get passing => switch (passingStatus) {
    'reported' || 'under_review' => PassingStage.checking,
    'verified' => PassingStage.verified,
    'disputed' => PassingStage.disputed,
    _ => null,
  };

  factory FamilyView.fromJson(Map<String, dynamic> j) => FamilyView(
    patientName: j['patientName'] as String? ?? '',
    temple: j['temple'] == null
        ? null
        : Vendor.fromJson(j['temple'] as Map<String, dynamic>),
    bodyCare: j['bodyCare'] == null
        ? null
        : Vendor.fromJson(j['bodyCare'] as Map<String, dynamic>),
    paid: j['paid'] as bool? ?? false,
    confirmed: j['confirmed'] as bool? ?? false,
    passingReportedAt: parseDate(j['passingReportedAt']),
    therapy: [
      for (final t in (j['therapy'] as List? ?? const []))
        TherapyPlan.fromJson(t as Map<String, dynamic>),
    ],
    passingStatus: j['passingStatus'] as String? ?? 'none',
    caseSteps: [
      for (final s in (j['caseSteps'] as List? ?? const []))
        CaseStep.fromJson(s as Map<String, dynamic>),
    ],
    role: j['role'] as String? ?? 'member',
    permissions: stringList(j['permissions']).toSet(),
    myOpenTasks: j['myOpenTasks'] as int? ?? 0,
    openFiles: j['openFiles'] as int? ?? 0,
    memberId: j['memberId'] as String?,
  );
}
