import 'json.dart';

/// Where the patient is treated; distances are measured from here.
class Hospital {
  const Hospital({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
  });

  final String id;
  final String name;
  final double lat;
  final double lng;

  factory Hospital.fromJson(Map<String, dynamic> j) => Hospital(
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

/// Age groups and focus areas a therapist works with.
enum TherapySpecialty {
  child,
  teen,
  adult,
  elderly,
  grief,
  family;

  static TherapySpecialty? fromName(String? n) {
    for (final v in values) {
      if (v.name == n) return v;
    }
    return null;
  }
}

/// What a family said after their sessions.
class TherapistReview {
  const TherapistReview({
    required this.author,
    required this.rating,
    required this.text,
  });

  final String author;

  /// 1–5.
  final int rating;
  final String text;

  factory TherapistReview.fromJson(Map<String, dynamic> j) => TherapistReview(
    author: j['author'] as String? ?? '',
    rating: j['rating'] as int? ?? 5,
    text: j['text'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'author': author,
    'rating': rating,
    'text': text,
  };
}

class Therapist {
  const Therapist({
    required this.id,
    required this.name,
    required this.title,
    required this.licenseNo,
    required this.specialties,
    required this.languages,
    required this.clinic,
    required this.phone,
    required this.pricePerSession,
    required this.lat,
    required this.lng,
    this.distanceKm,
    this.photoUrl,
    this.yearsExperience = 0,
    this.currentWork = '',
    this.bio = '',
    this.education = const [],
    this.approaches = const [],
    this.availability = '',
    this.rating = 0,
    this.reviewCount = 0,
    this.sessionsDone = 0,
    this.reviews = const [],
  });

  final String id;
  final String name;

  /// A portrait from the backend; the app shows initials without one.
  final String? photoUrl;
  final int yearsExperience;

  /// Role and place they work now.
  final String currentWork;
  final String bio;
  final List<String> education;

  /// e.g. play therapy, CBT, grief counselling.
  final List<String> approaches;

  /// When they see clients, in words ("Mon, Wed, Sat 10:00–18:00").
  final String availability;

  /// 0–5, average of [reviewCount] reviews.
  final double rating;
  final int reviewCount;
  final int sessionsDone;
  final List<TherapistReview> reviews;

  /// e.g. clinical psychologist, child counsellor.
  final String title;
  final String licenseNo;
  final Set<TherapySpecialty> specialties;

  /// `th`, `en`.
  final Set<String> languages;
  final String clinic;
  final String phone;

  /// Baht.
  final double pricePerSession;
  final double lat;
  final double lng;

  /// From the chosen hospital; set by the repository.
  final double? distanceKm;

  /// Up to two initials, without the Thai honorific "คุณ".
  String get initials => name
      .replaceAll('คุณ', '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => String.fromCharCode(w.runes.first))
      .join();

  factory Therapist.fromJson(Map<String, dynamic> j) => Therapist(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    title: j['title'] as String? ?? '',
    licenseNo: j['licenseNo'] as String? ?? '',
    specialties: stringList(
      j['specialties'],
    ).map(TherapySpecialty.fromName).whereType<TherapySpecialty>().toSet(),
    languages: stringList(j['languages']).toSet(),
    clinic: j['clinic'] as String? ?? '',
    phone: j['phone'] as String? ?? '',
    pricePerSession: (j['pricePerSession'] as num?)?.toDouble() ?? 0,
    lat: (j['lat'] as num?)?.toDouble() ?? 0,
    lng: (j['lng'] as num?)?.toDouble() ?? 0,
    distanceKm: parseDouble(j['distanceKm']),
    photoUrl: j['photoUrl'] as String?,
    yearsExperience: j['yearsExperience'] as int? ?? 0,
    currentWork: j['currentWork'] as String? ?? '',
    bio: j['bio'] as String? ?? '',
    education: stringList(j['education']),
    approaches: stringList(j['approaches']),
    availability: j['availability'] as String? ?? '',
    rating: (j['rating'] as num?)?.toDouble() ?? 0,
    reviewCount: j['reviewCount'] as int? ?? 0,
    sessionsDone: j['sessionsDone'] as int? ?? 0,
    reviews: [
      for (final r in (j['reviews'] as List? ?? const []))
        TherapistReview.fromJson(r as Map<String, dynamic>),
    ],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'title': title,
    'photoUrl': photoUrl,
    'yearsExperience': yearsExperience,
    'currentWork': currentWork,
    'bio': bio,
    'education': education,
    'approaches': approaches,
    'availability': availability,
    'rating': rating,
    'reviewCount': reviewCount,
    'sessionsDone': sessionsDone,
    'reviews': reviews.map((r) => r.toJson()).toList(),
    'licenseNo': licenseNo,
    'specialties': specialties.map((s) => s.name).toList(),
    'languages': languages.toList(),
    'clinic': clinic,
    'phone': phone,
    'pricePerSession': pricePerSession,
    'lat': lat,
    'lng': lng,
    'distanceKm': distanceKm,
  };
}

/// Who the sessions are for and what the patient is looking for.
class TherapyNeed {
  const TherapyNeed({
    required this.recipientName,
    required this.relation,
    required this.recipientAge,
    required this.hospitalId,
    this.grief = true,
    this.maxKm = 5,
    this.language = 'th',
  });

  final String recipientName;

  /// `child`, `parent`, `spouse`, `sibling`, `other`.
  final String relation;
  final int recipientAge;
  final String hospitalId;

  /// Prefer therapists who work with grief.
  final bool grief;
  final double maxKm;
  final String language;

  factory TherapyNeed.fromJson(Map<String, dynamic> j) => TherapyNeed(
    recipientName: j['recipientName'] as String? ?? '',
    relation: j['relation'] as String? ?? 'other',
    recipientAge: j['recipientAge'] as int? ?? 0,
    hospitalId: j['hospitalId'] as String? ?? '',
    grief: j['grief'] as bool? ?? true,
    maxKm: (j['maxKm'] as num?)?.toDouble() ?? 5,
    language: j['language'] as String? ?? 'th',
  );

  Map<String, dynamic> toJson() => {
    'recipientName': recipientName,
    'relation': relation,
    'recipientAge': recipientAge,
    'hospitalId': hospitalId,
    'grief': grief,
    'maxKm': maxKm,
    'language': language,
  };
}

/// Book dates now, or keep the sessions until the family reports the
/// passing.
enum TherapyMode {
  now('now'),
  afterPassing('after_passing');

  const TherapyMode(this.code);
  final String code;

  static TherapyMode fromCode(String? c) =>
      values.firstWhere((v) => v.code == c, orElse: () => now);
}

enum TherapyStatus {
  /// Not paid yet.
  draft('draft'),

  /// Paid; dates booked.
  scheduled('scheduled'),

  /// Paid; starts when the family tells the team.
  waitingActivation('waiting_activation'),

  /// Started after the passing.
  active('active');

  const TherapyStatus(this.code);
  final String code;

  static TherapyStatus fromCode(String? c) =>
      values.firstWhere((v) => v.code == c, orElse: () => draft);
}

class TherapyPlan {
  const TherapyPlan({
    required this.id,
    required this.patientId,
    required this.therapistId,
    required this.need,
    required this.sessions,
    required this.mode,
    required this.status,
    required this.createdAt,
    this.dates = const [],
    this.therapist,
    this.paymentRef,
    this.partnerStatus = 'pending',
    this.partnerNote,
    this.confirmedAt,
  });

  final String id;
  final String patientId;
  final String therapistId;

  /// The therapist's answer: `pending`, `accepted` or `declined`.
  final String partnerStatus;
  final String? partnerNote;

  /// The first appointment, once the therapist or the Mitr team confirms it.
  final DateTime? confirmedAt;
  final TherapyNeed need;
  final int sessions;
  final TherapyMode mode;
  final TherapyStatus status;
  final DateTime createdAt;

  /// Session dates, for [TherapyMode.now].
  final List<DateTime> dates;

  /// Joined in by the repository for display.
  final Therapist? therapist;
  final String? paymentRef;

  /// Booked (confirmed or paid), not a draft any more.
  bool get isConfirmed => status != TherapyStatus.draft;
  double get total => (therapist?.pricePerSession ?? 0) * sessions;

  TherapyPlan copyWith({
    TherapyStatus? status,
    Therapist? therapist,
    String? paymentRef,
  }) => TherapyPlan(
    id: id,
    patientId: patientId,
    therapistId: therapistId,
    need: need,
    sessions: sessions,
    mode: mode,
    status: status ?? this.status,
    createdAt: createdAt,
    dates: dates,
    therapist: therapist ?? this.therapist,
    paymentRef: paymentRef ?? this.paymentRef,
    partnerStatus: partnerStatus,
    partnerNote: partnerNote,
    confirmedAt: confirmedAt,
  );

  factory TherapyPlan.fromJson(Map<String, dynamic> j) => TherapyPlan(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    therapistId: j['therapistId'] as String,
    need: TherapyNeed.fromJson(j['need'] as Map<String, dynamic>),
    sessions: j['sessions'] as int? ?? 1,
    mode: TherapyMode.fromCode(j['mode'] as String?),
    status: TherapyStatus.fromCode(j['status'] as String?),
    createdAt: parseDate(j['createdAt']) ?? DateTime.now(),
    dates: [for (final d in (j['dates'] as List? ?? const [])) ?parseDate(d)],
    therapist: j['therapist'] is Map<String, dynamic>
        ? Therapist.fromJson(j['therapist'] as Map<String, dynamic>)
        : null,
    paymentRef: j['paymentRef'] as String?,
    partnerStatus: j['partnerStatus'] as String? ?? 'pending',
    partnerNote: j['partnerNote'] as String?,
    confirmedAt: parseDate(j['confirmedAt']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'therapistId': therapistId,
    'need': need.toJson(),
    'sessions': sessions,
    'mode': mode.code,
    'status': status.code,
    'createdAt': dateToJson(createdAt),
    'dates': dates.map(dateToJson).toList(),
    'therapist': therapist?.toJson(),
    'paymentRef': paymentRef,
  };
}
