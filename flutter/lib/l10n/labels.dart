import '../data/models/people.dart';
import '../data/models/wishes.dart';
import 'app_localizations.dart';

/// Display labels for model enums and status codes. Models stay
/// locale-free; screens and templates resolve labels here.

extension UserRoleLabel on UserRole {
  String label(AppLocalizations l) => switch (this) {
    UserRole.patient => l.rolePatient,
    UserRole.caregiver => l.roleCaregiver,
    UserRole.organizer => l.roleOrganizer,
    UserRole.admin => l.roleAdmin,
  };
}

extension ShareScopeLabel on ShareScope {
  String label(AppLocalizations l) => switch (this) {
    ShareScope.careWishes => l.scopeCareWishes,
    ShareScope.funeralWishes => l.scopeFuneralWishes,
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
  UserRole.organizer => l.personaOrganizer,
  UserRole.admin => l.personaAdmin,
};
