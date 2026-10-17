import 'json.dart';
import 'people.dart';

enum SymptomType {
  fever('fever', 'ไข้ / หนาวสั่น'),
  pain('pain', 'ปวด'),
  nausea('nausea', 'คลื่นไส้ / อาเจียน'),
  fatigue('fatigue', 'อ่อนเพลีย'),
  diarrhea('diarrhea', 'ท้องเสีย'),
  dyspnea('shortness_of_breath', 'หายใจลำบาก / หอบเหนื่อย'),
  other('other', 'อื่น ๆ (เล่าเพิ่มเติม)');

  const SymptomType(this.code, this.labelTh);
  final String code;
  final String labelTh;

  static SymptomType fromCode(String? c) =>
      values.firstWhere((v) => v.code == c, orElse: () => other);
}

const severityLabels = {
  'mild': 'เล็กน้อย',
  'moderate': 'ปานกลาง',
  'severe': 'รุนแรง',
};

const trendLabels = {'better': 'ดีขึ้น', 'same': 'เท่าเดิม', 'worse': 'แย่ลง'};

/// `patient_self_report`, `caregiver_observed`, `caregiver_relayed`.
const reporterSourceLabels = {
  'patient_self_report': 'ผู้ป่วยรายงานเอง',
  'caregiver_observed': 'ผู้ดูแลสังเกตเห็น',
  'caregiver_relayed': 'ผู้ดูแลรายงานแทนผู้ป่วย',
};

class SymptomReport {
  const SymptomReport({
    required this.id,
    required this.patientId,
    required this.reporterId,
    required this.reporterName,
    required this.reporterRole,
    required this.reporterSource,
    required this.symptom,
    required this.freeText,
    required this.submittedAt,
    this.onsetAt,
    this.occurredAt,
    this.severity,
    this.frequency,
    this.trend,
    this.temperatureC,
    this.dailyImpact,
    this.actionsTaken,
    this.outcome,
    this.needHelp = false,
    this.status = 'submitted',
  });

  final String id;
  final String patientId;
  final String reporterId;
  final String reporterName;
  final UserRole reporterRole;
  final String reporterSource;
  final SymptomType symptom;

  /// Original text exactly as submitted.
  final String freeText;
  final DateTime? onsetAt;
  final DateTime? occurredAt;
  final DateTime submittedAt;
  final String? severity;
  final String? frequency;
  final String? trend;
  final double? temperatureC;
  final String? dailyImpact;
  final String? actionsTaken;
  final String? outcome;
  final bool needHelp;

  /// `submitted` or `reviewed_by_clinician`. Never an ADR confirmation.
  final String status;

  DateTime get when => occurredAt ?? onsetAt ?? submittedAt;

  factory SymptomReport.fromJson(Map<String, dynamic> j) => SymptomReport(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    reporterId: j['reporterId'] as String,
    reporterName: j['reporterName'] as String? ?? j['reporterId'] as String,
    reporterRole: UserRole.fromName(j['reporterRole'] as String? ?? 'patient'),
    reporterSource: j['reporterSource'] as String? ?? 'patient_self_report',
    symptom: SymptomType.fromCode(j['symptom'] as String?),
    freeText: j['freeText'] as String? ?? '',
    onsetAt: parseDate(j['onsetAt']),
    occurredAt: parseDate(j['occurredAt']),
    submittedAt: parseDate(j['submittedAt']) ?? DateTime.now(),
    severity: j['severity'] as String?,
    frequency: j['frequency'] as String?,
    trend: j['trend'] as String?,
    temperatureC: parseDouble(j['temperatureC']),
    dailyImpact: j['dailyImpact'] as String?,
    actionsTaken: j['actionsTaken'] as String?,
    outcome: j['outcome'] as String?,
    needHelp: j['needHelp'] as bool? ?? false,
    status: j['status'] as String? ?? 'submitted',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'reporterId': reporterId,
    'reporterName': reporterName,
    'reporterRole': reporterRole.name,
    'reporterSource': reporterSource,
    'symptom': symptom.code,
    'freeText': freeText,
    'onsetAt': dateToJson(onsetAt),
    'occurredAt': dateToJson(occurredAt),
    'submittedAt': dateToJson(submittedAt),
    'severity': severity,
    'frequency': frequency,
    'trend': trend,
    'temperatureC': temperatureC,
    'dailyImpact': dailyImpact,
    'actionsTaken': actionsTaken,
    'outcome': outcome,
    'needHelp': needHelp,
    'status': status,
  };
}

class SymptomSubmitResult {
  const SymptomSubmitResult(this.report, this.alert);
  final SymptomReport report;
  final Alert? alert;
}

const checkInLabels = {
  'comfortable': 'สบายดี',
  'some_symptoms': 'มีอาการบ้าง',
  'need_help': 'ต้องการความช่วยเหลือ',
};

class CheckIn {
  const CheckIn({
    required this.id,
    required this.patientId,
    required this.status,
    required this.reportedBy,
    required this.reporterRole,
    required this.recordedAt,
    this.note,
  });

  final String id;
  final String patientId;
  final String status;
  final String reportedBy;
  final UserRole reporterRole;
  final String? note;
  final DateTime recordedAt;

  factory CheckIn.fromJson(Map<String, dynamic> j) => CheckIn(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    status: j['status'] as String,
    reportedBy: j['reportedBy'] as String,
    reporterRole: UserRole.fromName(j['reporterRole'] as String? ?? 'patient'),
    note: j['note'] as String?,
    recordedAt: parseDate(j['recordedAt']) ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'status': status,
    'reportedBy': reportedBy,
    'reporterRole': reporterRole.name,
    'note': note,
    'recordedAt': dateToJson(recordedAt),
  };
}

const treatmentTypeLabels = {
  'chemotherapy': 'เคมีบำบัด',
  'radiotherapy': 'รังสีรักษา',
  'targeted': 'ยามุ่งเป้า',
  'supportive_med': 'ยาประคับประคอง',
  'lab': 'ผลแล็บ',
  'adr': 'อาการไม่พึงประสงค์จากยา',
  'delay': 'เลื่อน/พักการรักษา',
  'dose_change': 'ปรับขนาดยา (ประวัติ)',
  'visit': 'มาโรงพยาบาล',
  'symptom': 'อาการที่รายงาน',
};

const sourceLabels = {
  'mock_fhir': 'Mock FHIR',
  'patient_reported': 'Patient reported',
  'caregiver_reported': 'Caregiver reported',
  'clinician_confirmed': 'Clinician confirmed',
};

class TreatmentEvent {
  const TreatmentEvent({
    required this.id,
    required this.patientId,
    required this.type,
    required this.title,
    required this.status,
    required this.source,
    this.cycle,
    this.plannedAt,
    this.administeredAt,
    this.dose,
    this.details,
  });

  final String id;
  final String patientId;
  final String type;
  final String title;
  final int? cycle;
  final DateTime? plannedAt;
  final DateTime? administeredAt;

  /// `planned`, `administered`, `delayed`, `held`, `completed`, `noted`.
  final String status;
  final String source;
  final String? dose;
  final String? details;

  DateTime get when => administeredAt ?? plannedAt ?? DateTime.now();

  factory TreatmentEvent.fromJson(Map<String, dynamic> j) => TreatmentEvent(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    type: j['type'] as String,
    title: j['title'] as String,
    cycle: j['cycle'] as int?,
    plannedAt: parseDate(j['plannedAt']),
    administeredAt: parseDate(j['administeredAt']),
    status: j['status'] as String? ?? 'noted',
    source: j['source'] as String? ?? 'mock_fhir',
    dose: j['dose'] as String?,
    details: j['details'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'type': type,
    'title': title,
    'cycle': cycle,
    'plannedAt': dateToJson(plannedAt),
    'administeredAt': dateToJson(administeredAt),
    'status': status,
    'source': source,
    'dose': dose,
    'details': details,
  };
}

class LabResult {
  const LabResult({
    required this.id,
    required this.patientId,
    required this.name,
    required this.value,
    required this.unit,
    required this.measuredAt,
    this.referenceRange,
    this.flag,
  });

  final String id;
  final String patientId;
  final String name;
  final double value;
  final String unit;
  final DateTime measuredAt;
  final String? referenceRange;

  /// `low`, `high`, or null.
  final String? flag;

  factory LabResult.fromJson(Map<String, dynamic> j) => LabResult(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    name: j['name'] as String,
    value: (j['value'] as num).toDouble(),
    unit: j['unit'] as String? ?? '',
    measuredAt: parseDate(j['measuredAt']) ?? DateTime.now(),
    referenceRange: j['referenceRange'] as String?,
    flag: j['flag'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'name': name,
    'value': value,
    'unit': unit,
    'measuredAt': dateToJson(measuredAt),
    'referenceRange': referenceRange,
    'flag': flag,
  };
}

const alertStatusLabels = {
  'new': 'ใหม่',
  'acknowledged': 'รับทราบแล้ว',
  'reviewed': 'ทบทวนแล้ว',
  'closed': 'ปิดแล้ว',
};

class Alert {
  const Alert({
    required this.id,
    required this.patientId,
    required this.ruleId,
    required this.severity,
    required this.status,
    required this.message,
    required this.createdAt,
    this.ownerId,
    this.sourceReportId,
    this.followUpNote,
    this.updatedAt,
  });

  final String id;
  final String patientId;
  final String ruleId;

  /// `emergency`, `high`, `medium`.
  final String severity;
  final String status;
  final String message;
  final String? ownerId;
  final String? sourceReportId;
  final String? followUpNote;
  final DateTime createdAt;
  final DateTime? updatedAt;

  bool get isOpen => status != 'closed';

  Alert copyWith({
    String? status,
    String? ownerId,
    String? followUpNote,
    DateTime? updatedAt,
  }) => Alert(
    id: id,
    patientId: patientId,
    ruleId: ruleId,
    severity: severity,
    status: status ?? this.status,
    message: message,
    ownerId: ownerId ?? this.ownerId,
    sourceReportId: sourceReportId,
    followUpNote: followUpNote ?? this.followUpNote,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory Alert.fromJson(Map<String, dynamic> j) => Alert(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    ruleId: j['ruleId'] as String,
    severity: j['severity'] as String? ?? 'medium',
    status: j['status'] as String? ?? 'new',
    message: j['message'] as String? ?? '',
    ownerId: j['ownerId'] as String?,
    sourceReportId: j['sourceReportId'] as String?,
    followUpNote: j['followUpNote'] as String?,
    createdAt: parseDate(j['createdAt']) ?? DateTime.now(),
    updatedAt: parseDate(j['updatedAt']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'ruleId': ruleId,
    'severity': severity,
    'status': status,
    'message': message,
    'ownerId': ownerId,
    'sourceReportId': sourceReportId,
    'followUpNote': followUpNote,
    'createdAt': dateToJson(createdAt),
    'updatedAt': dateToJson(updatedAt),
  };
}

class NursingNote {
  const NursingNote({
    required this.id,
    required this.patientId,
    required this.authorId,
    required this.subjective,
    required this.status,
    required this.sourceIds,
    required this.updatedAt,
    this.objective = '',
    this.assessment = '',
    this.plan = '',
    this.signedAt,
    this.addenda = const [],
  });

  final String id;
  final String patientId;
  final String authorId;
  final String subjective;
  final String objective;
  final String assessment;
  final String plan;

  /// `draft` or `signed_demo`.
  final String status;
  final List<String> sourceIds;
  final DateTime? signedAt;
  final List<String> addenda;
  final DateTime updatedAt;

  bool get isSigned => status == 'signed_demo';

  NursingNote copyWith({
    String? subjective,
    String? objective,
    String? assessment,
    String? plan,
    String? status,
    DateTime? signedAt,
    List<String>? addenda,
    DateTime? updatedAt,
  }) => NursingNote(
    id: id,
    patientId: patientId,
    authorId: authorId,
    subjective: subjective ?? this.subjective,
    objective: objective ?? this.objective,
    assessment: assessment ?? this.assessment,
    plan: plan ?? this.plan,
    status: status ?? this.status,
    sourceIds: sourceIds,
    signedAt: signedAt ?? this.signedAt,
    addenda: addenda ?? this.addenda,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory NursingNote.fromJson(Map<String, dynamic> j) => NursingNote(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    authorId: j['authorId'] as String,
    subjective: j['subjective'] as String? ?? '',
    objective: j['objective'] as String? ?? '',
    assessment: j['assessment'] as String? ?? '',
    plan: j['plan'] as String? ?? '',
    status: j['status'] as String? ?? 'draft',
    sourceIds: stringList(j['sourceIds']),
    signedAt: parseDate(j['signedAt']),
    addenda: stringList(j['addenda']),
    updatedAt: parseDate(j['updatedAt']) ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'authorId': authorId,
    'subjective': subjective,
    'objective': objective,
    'assessment': assessment,
    'plan': plan,
    'status': status,
    'sourceIds': sourceIds,
    'signedAt': dateToJson(signedAt),
    'addenda': addenda,
    'updatedAt': dateToJson(updatedAt),
  };
}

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

const funeralRequestStatusLabels = {
  'requested': 'ส่งคำขอแล้ว',
  'quoted': 'ได้รับใบเสนอราคา',
  'interested': 'ครอบครัวสนใจ',
  'declined': 'ปฏิเสธ',
};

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

class VisitSummary {
  const VisitSummary({
    required this.patientId,
    required this.days,
    required this.text,
    required this.source,
    required this.sourceIds,
    required this.missing,
    required this.generatedAt,
  });

  final String patientId;
  final int days;
  final String text;

  /// `template` (local draft) or `ai` (FastAPI).
  final String source;
  final List<String> sourceIds;
  final List<String> missing;
  final DateTime generatedAt;

  factory VisitSummary.fromJson(Map<String, dynamic> j) => VisitSummary(
    patientId: j['patientId'] as String,
    days: j['days'] as int? ?? 90,
    text: j['text'] as String? ?? '',
    source: j['source'] as String? ?? 'ai',
    sourceIds: stringList(j['sourceIds']),
    missing: stringList(j['missing']),
    generatedAt: parseDate(j['generatedAt']) ?? DateTime.now(),
  );
}

class RosterItem {
  const RosterItem({
    required this.patient,
    required this.openAlerts,
    required this.symptomReports7d,
    this.lastCheckInAt,
    this.lastCheckInStatus,
    this.lastTreatment,
    this.lastTreatmentAt,
  });

  final PatientSummary patient;
  final int openAlerts;
  final int symptomReports7d;
  final DateTime? lastCheckInAt;
  final String? lastCheckInStatus;
  final String? lastTreatment;
  final DateTime? lastTreatmentAt;

  factory RosterItem.fromJson(Map<String, dynamic> j) => RosterItem(
    patient: PatientSummary.fromJson(j['patient'] as Map<String, dynamic>),
    openAlerts: j['openAlerts'] as int? ?? 0,
    symptomReports7d: j['symptomReports7d'] as int? ?? 0,
    lastCheckInAt: parseDate(j['lastCheckInAt']),
    lastCheckInStatus: j['lastCheckInStatus'] as String?,
    lastTreatment: j['lastTreatment'] as String?,
    lastTreatmentAt: parseDate(j['lastTreatmentAt']),
  );
}
