import 'json.dart';

class FamilyTask {
  const FamilyTask({
    required this.id,
    required this.patientId,
    required this.title,
    required this.category,
    required this.isComplete,
    this.description,
    this.note,
  });

  final String id;
  final String patientId;
  final String title;
  final String? description;

  /// `daily_care` or `after_death`.
  final String category;
  final bool isComplete;
  final String? note;

  FamilyTask copyWith({bool? isComplete, String? note}) => FamilyTask(
    id: id,
    patientId: patientId,
    title: title,
    description: description,
    category: category,
    isComplete: isComplete ?? this.isComplete,
    note: note ?? this.note,
  );

  factory FamilyTask.fromJson(Map<String, dynamic> j) => FamilyTask(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    title: j['title'] as String,
    description: j['description'] as String?,
    category: j['category'] as String? ?? 'daily_care',
    isComplete: j['isComplete'] as bool? ?? false,
    note: j['note'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'title': title,
    'description': description,
    'category': category,
    'isComplete': isComplete,
    'note': note,
  };
}

class FuneralOrganizer {
  const FuneralOrganizer({
    required this.id,
    required this.name,
    required this.area,
    required this.services,
  });

  final String id;
  final String name;
  final String area;
  final String services;

  factory FuneralOrganizer.fromJson(Map<String, dynamic> j) => FuneralOrganizer(
    id: j['id'] as String,
    name: j['name'] as String,
    area: j['area'] as String? ?? '',
    services: j['services'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'area': area,
    'services': services,
  };
}

class FuneralQuote {
  const FuneralQuote({
    required this.amountThb,
    required this.items,
    required this.submittedAt,
    this.note,
  });

  final double amountThb;
  final String items;
  final String? note;
  final DateTime submittedAt;

  factory FuneralQuote.fromJson(Map<String, dynamic> j) => FuneralQuote(
    amountThb: (j['amountThb'] as num).toDouble(),
    items: j['items'] as String? ?? '',
    note: j['note'] as String?,
    submittedAt: parseDate(j['submittedAt']) ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'amountThb': amountThb,
    'items': items,
    'note': note,
    'submittedAt': dateToJson(submittedAt),
  };
}

/// Minimal inquiry shared with an organizer. Never contains diagnosis,
/// symptoms, medication, insurance or private documents.
class FuneralRequest {
  const FuneralRequest({
    required this.id,
    required this.patientId,
    required this.organizerId,
    required this.organizerName,
    required this.requestedBy,
    required this.minimalDetails,
    required this.status,
    required this.createdAt,
    this.quote,
    this.statusBy,
    this.detailsWithheld = false,
  });

  final String id;
  final String patientId;
  final String organizerId;
  final String organizerName;
  final String requestedBy;
  final Map<String, String> minimalDetails;
  final String status;
  final String? statusBy;
  final FuneralQuote? quote;
  final DateTime createdAt;

  /// True when the patient has since revoked funeral sharing.
  final bool detailsWithheld;

  FuneralRequest copyWith({
    String? status,
    String? statusBy,
    FuneralQuote? quote,
    Map<String, String>? minimalDetails,
    bool? detailsWithheld,
  }) => FuneralRequest(
    id: id,
    patientId: patientId,
    organizerId: organizerId,
    organizerName: organizerName,
    requestedBy: requestedBy,
    minimalDetails: minimalDetails ?? this.minimalDetails,
    status: status ?? this.status,
    statusBy: statusBy ?? this.statusBy,
    quote: quote ?? this.quote,
    createdAt: createdAt,
    detailsWithheld: detailsWithheld ?? this.detailsWithheld,
  );

  factory FuneralRequest.fromJson(Map<String, dynamic> j) => FuneralRequest(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    organizerId: j['organizerId'] as String,
    organizerName: j['organizerName'] as String? ?? '',
    requestedBy: j['requestedBy'] as String? ?? '',
    minimalDetails: stringMap(j['minimalDetails']),
    status: j['status'] as String? ?? 'requested',
    statusBy: j['statusBy'] as String?,
    quote: j['quote'] == null
        ? null
        : FuneralQuote.fromJson(j['quote'] as Map<String, dynamic>),
    createdAt: parseDate(j['createdAt']) ?? DateTime.now(),
    detailsWithheld: j['detailsWithheld'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'organizerId': organizerId,
    'organizerName': organizerName,
    'requestedBy': requestedBy,
    'minimalDetails': minimalDetails,
    'status': status,
    'statusBy': statusBy,
    'quote': quote?.toJson(),
    'createdAt': dateToJson(createdAt),
    'detailsWithheld': detailsWithheld,
  };
}

class CareGuideArticle {
  const CareGuideArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.body,
    required this.source,
    this.keywords = const [],
    this.audience = 'all',
    this.link,
  });

  final String id;
  final String title;
  final String category;
  final String body;
  final String source;
  final List<String> keywords;

  /// `all`, `patient`, `caregiver`.
  final String audience;
  final String? link;

  factory CareGuideArticle.fromJson(Map<String, dynamic> j) => CareGuideArticle(
    id: j['id'] as String,
    title: j['title'] as String,
    category: j['category'] as String? ?? '',
    body: j['body'] as String? ?? '',
    source: j['source'] as String? ?? '',
    keywords: stringList(j['keywords']),
    audience: j['audience'] as String? ?? 'all',
    link: j['link'] as String?,
  );
}

class GuideAnswer {
  const GuideAnswer({
    required this.text,
    this.sourceArticleId,
    this.sourceTitle,
  });
  final String text;
  final String? sourceArticleId;
  final String? sourceTitle;

  bool get isFallback => sourceArticleId == null;

  factory GuideAnswer.fromJson(Map<String, dynamic> j) => GuideAnswer(
    text: j['text'] as String? ?? j['answer'] as String? ?? '',
    sourceArticleId: j['sourceArticleId'] as String?,
    sourceTitle: j['sourceTitle'] as String?,
  );
}
