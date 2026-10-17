import '../data/models/care.dart';
import '../data/models/people.dart';
import '../data/models/wishes.dart';
import 'app_localizations.dart';

/// Display labels for model enums and status codes. Models stay
/// locale-free; screens and templates resolve labels here.

extension UserRoleLabel on UserRole {
  String label(AppLocalizations l) => switch (this) {
    UserRole.patient => l.rolePatient,
    UserRole.caregiver => l.roleCaregiver,
    UserRole.clinician => l.roleClinician,
    UserRole.organizer => l.roleOrganizer,
    UserRole.admin => l.roleAdmin,
  };
}

extension ShareScopeLabel on ShareScope {
  String label(AppLocalizations l) => switch (this) {
    ShareScope.careWishes => l.scopeCareWishes,
    ShareScope.funeralWishes => l.scopeFuneralWishes,
    ShareScope.treatment => l.scopeTreatment,
    ShareScope.symptoms => l.scopeSymptoms,
    ShareScope.documents => l.scopeDocuments,
    ShareScope.insurance => l.scopeInsurance,
    ShareScope.lastWill => l.scopeLastWill,
  };
}

extension LivingWillStatusLabel on LivingWillStatus {
  String label(AppLocalizations l) => switch (this) {
    LivingWillStatus.notStarted => l.lwNotStarted,
    LivingWillStatus.draft => l.lwDraft,
    LivingWillStatus.readyToDiscuss => l.lwReadyToDiscuss,
    LivingWillStatus.formalDocumentRecorded => l.lwFormalRecorded,
  };
}

extension DocumentTypeLabel on DocumentType {
  String label(AppLocalizations l) => switch (this) {
    DocumentType.livingWill => l.docTypeLivingWill,
    DocumentType.lastWill => l.docTypeLastWill,
    DocumentType.insurance => l.docTypeInsurance,
    DocumentType.identityChecklist => l.docTypeIdentity,
    DocumentType.other => l.docTypeOther,
  };
}

extension SymptomTypeLabel on SymptomType {
  String label(AppLocalizations l) => switch (this) {
    SymptomType.fever => l.symFever,
    SymptomType.pain => l.symPain,
    SymptomType.nausea => l.symNausea,
    SymptomType.fatigue => l.symFatigue,
    SymptomType.diarrhea => l.symDiarrhea,
    SymptomType.dyspnea => l.symDyspnea,
    SymptomType.other => l.symOther,
  };
}

extension WishPromptText on WishPrompt {
  String question(AppLocalizations l) => switch (key) {
    'matters_most' => l.promptMattersMostQ,
    'comfort_beliefs' => l.promptComfortQ,
    'who_to_involve' => l.promptWhoQ,
    'questions_for_doctor' => l.promptDoctorQ,
    _ => l.promptCannotCommunicateQ,
  };

  String hint(AppLocalizations l) => switch (key) {
    'matters_most' => l.promptMattersMostHint,
    'comfort_beliefs' => l.promptComfortHint,
    'who_to_involve' => l.promptWhoHint,
    'questions_for_doctor' => l.promptDoctorHint,
    _ => l.promptCannotCommunicateHint,
  };

  /// Short label used in summaries.
  String summaryLabel(AppLocalizations l) => switch (key) {
    'matters_most' => l.promptMattersMostLabel,
    'comfort_beliefs' => l.promptComfortLabel,
    'who_to_involve' => l.promptWhoLabel,
    'questions_for_doctor' => l.promptDoctorLabel,
    _ => l.promptCannotCommunicateLabel,
  };
}

String severityLabel(AppLocalizations l, String? code) => switch (code) {
  'mild' => l.sevMild,
  'moderate' => l.sevModerate,
  'severe' => l.sevSevere,
  _ => code ?? '—',
};

String trendLabel(AppLocalizations l, String? code) => switch (code) {
  'better' => l.trendBetter,
  'same' => l.trendSame,
  'worse' => l.trendWorse,
  _ => code ?? '—',
};

String reporterSourceLabel(AppLocalizations l, String? code) => switch (code) {
  'patient_self_report' => l.srcPatientSelf,
  'caregiver_observed' => l.srcCaregiverObserved,
  'caregiver_relayed' => l.srcCaregiverRelayed,
  _ => code ?? '—',
};

String checkInLabel(AppLocalizations l, String? code) => switch (code) {
  'comfortable' => l.checkInComfortable,
  'some_symptoms' => l.checkInSomeSymptoms,
  'need_help' => l.checkInNeedHelp,
  _ => code ?? '—',
};

String treatmentTypeLabel(AppLocalizations l, String? code) => switch (code) {
  'chemotherapy' => l.txChemotherapy,
  'radiotherapy' => l.txRadiotherapy,
  'targeted' => l.txTargeted,
  'supportive_med' => l.txSupportive,
  'lab' => l.txLab,
  'adr' => l.txAdr,
  'delay' => l.txDelay,
  'dose_change' => l.txDoseChange,
  'visit' => l.txVisit,
  'symptom' => l.txSymptom,
  _ => code ?? '—',
};

String treatmentStatusLabel(AppLocalizations l, String? code) => switch (code) {
  'planned' => l.txStatusPlanned,
  'administered' => l.txStatusAdministered,
  'delayed' => l.txStatusDelayed,
  'held' => l.txStatusHeld,
  'completed' => l.txStatusCompleted,
  'noted' => l.txStatusNoted,
  _ => code ?? '—',
};

String alertStatusLabel(AppLocalizations l, String? code) => switch (code) {
  'new' => l.alertStatusNew,
  'acknowledged' => l.alertStatusAcknowledged,
  'reviewed' => l.alertStatusReviewed,
  'closed' => l.alertStatusClosed,
  _ => code ?? '—',
};

String funeralRequestStatusLabel(AppLocalizations l, String? code) =>
    switch (code) {
      'requested' => l.frRequested,
      'quoted' => l.frQuoted,
      'interested' => l.frInterested,
      'declined' => l.frDeclined,
      _ => code ?? '—',
    };

String claimStatusLabel(AppLocalizations l, String? code) => switch (code) {
  'not_started' => l.claimNotStarted,
  'gathering_documents' => l.claimGathering,
  'ready_to_contact_insurer' => l.claimReady,
  _ => code ?? '—',
};

const claimStatusCodes = [
  'not_started',
  'gathering_documents',
  'ready_to_contact_insurer',
];

String dispositionLabel(AppLocalizations l, String? code) => switch (code) {
  'cremation' => l.dispCremation,
  'burial' => l.dispBurial,
  'other' => l.dispOther,
  _ => code ?? '—',
};

const dispositionCodes = ['cremation', 'burial', 'other'];

String fileStatusLabel(AppLocalizations l, String? code) => switch (code) {
  'reference_only' => l.fileRefOnly,
  'mock_attachment' => l.fileMockAttachment,
  _ => code ?? '—',
};

String accessStatusLabel(AppLocalizations l, String? code) => switch (code) {
  'not_shared' => l.accessNotShared,
  'shared' => l.accessShared,
  'revoked' => l.accessRevoked,
  _ => code ?? '—',
};

const severityCodes = ['mild', 'moderate', 'severe'];
const trendCodes = ['better', 'same', 'worse'];
const checkInCodes = ['comfortable', 'some_symptoms', 'need_help'];
const alertStatusCodes = ['new', 'acknowledged', 'reviewed', 'closed'];

/// Labels for `FuneralRequest.minimalDetails` keys; disposition values are
/// codes and get labelled too.
String funeralDetailLabel(AppLocalizations l, String key) => switch (key) {
  'family' => l.fdFamily,
  'contact' => l.fdContact,
  'ceremony' => l.fdCeremony,
  'disposition' => l.fdDisposition,
  'religion' => l.fdReligion,
  'venue' => l.fdVenue,
  'budget' => l.fdBudget,
  'flowersMusic' => l.fdFlowersMusic,
  _ => key,
};

String funeralDetailValue(AppLocalizations l, String key, String value) =>
    key == 'disposition' ? dispositionLabel(l, value) : value;

/// Demo persona subtitle (names stay Thai; descriptions translate).
String personaSubtitle(AppLocalizations l, UserRole role) => switch (role) {
  UserRole.patient => l.personaPatient,
  UserRole.caregiver => l.personaCaregiver,
  UserRole.clinician => l.personaClinician,
  UserRole.organizer => l.personaOrganizer,
  UserRole.admin => l.personaAdmin,
};
