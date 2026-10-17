import 'json.dart';
import 'people.dart';

/// Guided prompts for the "What matters to me" conversation (text only).
class WishPrompt {
  const WishPrompt(this.key, this.question, this.hint);
  final String key;
  final String question;
  final String hint;

  static const all = [
    WishPrompt(
      'matters_most',
      'อะไรสำคัญที่สุดสำหรับคุณ? วันที่ดีของคุณเป็นอย่างไร?',
      'เช่น ได้อยู่บ้านกับหลาน ได้กินข้าวกับครอบครัว',
    ),
    WishPrompt(
      'comfort_beliefs',
      'ความสบาย ความสัมพันธ์ ความเชื่อ หรือสิ่งที่ให้ความสำคัญมีอะไรบ้าง?',
      'เช่น อยากให้พระมาเยี่ยม อยากฟังเพลงที่ชอบ ไม่อยากเจ็บปวด',
    ),
    WishPrompt(
      'who_to_involve',
      'อยากให้ทีมรักษาและครอบครัวติดต่อหรือปรึกษาใคร?',
      'เช่น ลูกชาย (คุณวิทยา) เป็นผู้ตัดสินใจแทนเมื่อฉันพูดไม่ได้',
    ),
    WishPrompt(
      'questions_for_doctor',
      'มีคำถามหรือความกังวลที่อยากคุยกับแพทย์ไหม?',
      'เช่น การรักษาต่อไปจะเป็นอย่างไร ถ้าไม่รักษาต่อจะเกิดอะไรขึ้น',
    ),
    WishPrompt(
      'if_cannot_communicate',
      'ถ้าวันหนึ่งคุณสื่อสารไม่ได้ อยากให้บันทึกความประสงค์อะไรไว้?',
      'เช่น ไม่ต้องการใส่ท่อช่วยหายใจ อยากเสียชีวิตอย่างสงบที่บ้าน',
    ),
  ];
}

class Wish {
  const Wish({
    required this.id,
    required this.patientId,
    required this.rawAnswers,
    required this.summary,
    required this.summarySource,
    required this.version,
    required this.status,
    required this.updatedAt,
    this.confirmedAt,
  });

  final String id;
  final String patientId;

  /// Original typed answers keyed by [WishPrompt.key]. Never overwritten by
  /// the summary.
  final Map<String, String> rawAnswers;
  final String summary;

  /// `template` (local, not AI) or `ai` (returned by FastAPI).
  final String summarySource;
  final int version;

  /// `draft` or `confirmed`.
  final String status;
  final DateTime? confirmedAt;
  final DateTime updatedAt;

  bool get isConfirmed => status == 'confirmed';

  factory Wish.fromJson(Map<String, dynamic> j) => Wish(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    rawAnswers: stringMap(j['rawAnswers']),
    summary: j['summary'] as String? ?? '',
    summarySource: j['summarySource'] as String? ?? 'template',
    version: j['version'] as int? ?? 1,
    status: j['status'] as String? ?? 'draft',
    confirmedAt: parseDate(j['confirmedAt']),
    updatedAt: parseDate(j['updatedAt']) ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'rawAnswers': rawAnswers,
    'summary': summary,
    'summarySource': summarySource,
    'version': version,
    'status': status,
    'confirmedAt': dateToJson(confirmedAt),
    'updatedAt': dateToJson(updatedAt),
  };
}

class SummaryResult {
  const SummaryResult(this.text, this.source);
  final String text;
  final String source;
}

enum LivingWillStatus {
  notStarted('not_started', 'ยังไม่เริ่ม'),
  draft('draft', 'ร่างความประสงค์ไว้แล้ว'),
  readyToDiscuss('ready_to_discuss', 'พร้อมปรึกษาแพทย์/ครอบครัว'),
  formalDocumentRecorded(
    'formal_document_recorded',
    'บันทึกข้อมูลเอกสารทางการแล้ว',
  );

  const LivingWillStatus(this.code, this.labelTh);
  final String code;
  final String labelTh;

  static LivingWillStatus fromCode(String? c) =>
      values.firstWhere((v) => v.code == c, orElse: () => notStarted);
}

class DocumentRef {
  const DocumentRef({
    required this.title,
    required this.documentType,
    this.date,
    this.reference,
  });

  final String title;
  final String documentType;
  final DateTime? date;
  final String? reference;

  factory DocumentRef.fromJson(Map<String, dynamic> j) => DocumentRef(
    title: j['title'] as String? ?? '',
    documentType: j['documentType'] as String? ?? '',
    date: parseDate(j['date']),
    reference: j['reference'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'documentType': documentType,
    'date': dateToJson(date),
    'reference': reference,
  };
}

class LivingWill {
  const LivingWill({
    required this.patientId,
    required this.status,
    required this.updatedAt,
    this.documentRef,
  });

  final String patientId;
  final LivingWillStatus status;
  final DocumentRef? documentRef;
  final DateTime updatedAt;

  factory LivingWill.fromJson(Map<String, dynamic> j) => LivingWill(
    patientId: j['patientId'] as String,
    status: LivingWillStatus.fromCode(j['status'] as String?),
    documentRef: j['documentRef'] == null
        ? null
        : DocumentRef.fromJson(j['documentRef'] as Map<String, dynamic>),
    updatedAt: parseDate(j['updatedAt']) ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'patientId': patientId,
    'status': status.code,
    'documentRef': documentRef?.toJson(),
    'updatedAt': dateToJson(updatedAt),
  };
}

class FuneralPreference {
  const FuneralPreference({
    required this.patientId,
    this.ceremonyType,
    this.disposition,
    this.religion,
    this.venue,
    this.budgetRange,
    this.flowersMusic,
    this.notes,
    this.contactPerson,
    this.preferredOrganizerId,
    this.status = 'draft',
    this.updatedAt,
  });

  final String patientId;
  final String? ceremonyType;

  /// `burial`, `cremation`, `other`.
  final String? disposition;
  final String? religion;
  final String? venue;
  final String? budgetRange;
  final String? flowersMusic;
  final String? notes;
  final String? contactPerson;
  final String? preferredOrganizerId;

  /// `draft` or `confirmed`.
  final String status;
  final DateTime? updatedAt;

  bool get isEmpty => [
    ceremonyType,
    disposition,
    religion,
    venue,
    budgetRange,
    flowersMusic,
    notes,
    contactPerson,
  ].every((v) => v == null || v.isEmpty);

  factory FuneralPreference.fromJson(Map<String, dynamic> j) =>
      FuneralPreference(
        patientId: j['patientId'] as String,
        ceremonyType: j['ceremonyType'] as String?,
        disposition: j['disposition'] as String?,
        religion: j['religion'] as String?,
        venue: j['venue'] as String?,
        budgetRange: j['budgetRange'] as String?,
        flowersMusic: j['flowersMusic'] as String?,
        notes: j['notes'] as String?,
        contactPerson: j['contactPerson'] as String?,
        preferredOrganizerId: j['preferredOrganizerId'] as String?,
        status: j['status'] as String? ?? 'draft',
        updatedAt: parseDate(j['updatedAt']),
      );

  Map<String, dynamic> toJson() => {
    'patientId': patientId,
    'ceremonyType': ceremonyType,
    'disposition': disposition,
    'religion': religion,
    'venue': venue,
    'budgetRange': budgetRange,
    'flowersMusic': flowersMusic,
    'notes': notes,
    'contactPerson': contactPerson,
    'preferredOrganizerId': preferredOrganizerId,
    'status': status,
    'updatedAt': dateToJson(updatedAt),
  };
}

enum DocumentType {
  livingWill(
    'living_will',
    'Living Will / หนังสือแสดงเจตนา',
    ShareScope.careWishes,
  ),
  lastWill('last_will', 'พินัยกรรม (Last Will)', ShareScope.lastWill),
  insurance('insurance', 'เอกสารประกัน', ShareScope.insurance),
  identityChecklist(
    'identity_checklist',
    'รายการเอกสารประจำตัว',
    ShareScope.documents,
  ),
  other('other', 'อื่น ๆ', ShareScope.documents);

  const DocumentType(this.code, this.labelTh, this.scope);
  final String code;
  final String labelTh;

  /// Sharing category that governs who may see this document.
  final ShareScope scope;

  static DocumentType fromCode(String? c) =>
      values.firstWhere((v) => v.code == c, orElse: () => other);
}

class DocumentRecord {
  const DocumentRecord({
    required this.id,
    required this.patientId,
    required this.type,
    required this.title,
    required this.updatedAt,
    this.reference,
    this.fileStatus = 'reference_only',
    this.note,
    this.contact,
  });

  final String id;
  final String patientId;
  final DocumentType type;
  final String title;
  final String? reference;

  /// `reference_only` or `mock_attachment`. Real upload depends on FastAPI.
  final String fileStatus;
  final String? note;
  final String? contact;
  final DateTime updatedAt;

  List<String> get accessScopes => [type.scope.code];

  factory DocumentRecord.fromJson(Map<String, dynamic> j) => DocumentRecord(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    type: DocumentType.fromCode(j['type'] as String?),
    title: j['title'] as String? ?? '',
    reference: j['reference'] as String?,
    fileStatus: j['fileStatus'] as String? ?? 'reference_only',
    note: j['note'] as String?,
    contact: j['contact'] as String?,
    updatedAt: parseDate(j['updatedAt']) ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'type': type.code,
    'title': title,
    'reference': reference,
    'fileStatus': fileStatus,
    'note': note,
    'contact': contact,
    'accessScopes': accessScopes,
    'updatedAt': dateToJson(updatedAt),
  };
}

class InsuranceRecord {
  const InsuranceRecord({
    required this.id,
    required this.patientId,
    required this.provider,
    this.policyNickname,
    this.policyNumber,
    this.beneficiary,
    this.contact,
    this.claimStatus = 'not_started',
  });

  final String id;
  final String patientId;
  final String provider;
  final String? policyNickname;
  final String? policyNumber;
  final String? beneficiary;
  final String? contact;

  /// `not_started`, `gathering_documents`, `ready_to_contact_insurer`.
  final String claimStatus;

  static const claimStatusLabels = {
    'not_started': 'ยังไม่เริ่ม',
    'gathering_documents': 'กำลังรวบรวมเอกสาร',
    'ready_to_contact_insurer': 'พร้อมติดต่อบริษัทประกัน (นอกแอป)',
  };

  InsuranceRecord copyWith({String? claimStatus}) => InsuranceRecord(
    id: id,
    patientId: patientId,
    provider: provider,
    policyNickname: policyNickname,
    policyNumber: policyNumber,
    beneficiary: beneficiary,
    contact: contact,
    claimStatus: claimStatus ?? this.claimStatus,
  );

  factory InsuranceRecord.fromJson(Map<String, dynamic> j) => InsuranceRecord(
    id: j['id'] as String,
    patientId: j['patientId'] as String,
    provider: j['provider'] as String? ?? '',
    policyNickname: j['policyNickname'] as String?,
    policyNumber: j['policyNumber'] as String?,
    beneficiary: j['beneficiary'] as String?,
    contact: j['contact'] as String?,
    claimStatus: j['claimStatus'] as String? ?? 'not_started',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'provider': provider,
    'policyNickname': policyNickname,
    'policyNumber': policyNumber,
    'beneficiary': beneficiary,
    'contact': contact,
    'claimStatus': claimStatus,
  };
}
