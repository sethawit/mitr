// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mitr — Oncology Care & Wishes (DEMO)';

  @override
  String get rolePatient => 'Patient';

  @override
  String get roleCaregiver => 'Caregiver';

  @override
  String get roleOrganizer => 'Funeral organizer';

  @override
  String get roleAdmin => 'Demo admin';

  @override
  String get scopeCareWishes =>
      'Care wishes (What matters to me / Living Will)';

  @override
  String get scopeFuneralWishes => 'Funeral wishes';

  @override
  String get scopeDocuments => 'General documents';

  @override
  String get scopeInsurance => 'Insurance';

  @override
  String get scopeLastWill => 'Last will / estate';

  @override
  String get lwNotStarted => 'Not started';

  @override
  String get lwDraft => 'Wishes drafted';

  @override
  String get lwReadyToDiscuss => 'Ready to discuss with doctor/family';

  @override
  String get lwFormalRecorded => 'Formal document recorded';

  @override
  String get docTypeLivingWill => 'Living Will / advance directive';

  @override
  String get docTypeLastWill => 'Last will';

  @override
  String get docTypeInsurance => 'Insurance document';

  @override
  String get docTypeIdentity => 'Identity document checklist';

  @override
  String get docTypeOther => 'Other';

  @override
  String get promptMattersMostQ =>
      'What matters most to you? What does a good day look like?';

  @override
  String get promptMattersMostHint =>
      'e.g. being home with my grandchildren, dinner with family';

  @override
  String get promptMattersMostLabel => 'What matters most';

  @override
  String get promptComfortQ =>
      'What comfort, relationships, beliefs or priorities matter to you?';

  @override
  String get promptComfortHint =>
      'e.g. a monk visiting, my favourite music, not being in pain';

  @override
  String get promptComfortLabel => 'Comfort and beliefs';

  @override
  String get promptWhoQ =>
      'Who should clinicians and family contact or involve?';

  @override
  String get promptWhoHint =>
      'e.g. my son (Witthaya) decides for me if I cannot speak';

  @override
  String get promptWhoLabel => 'People to contact / involve';

  @override
  String get promptDoctorQ =>
      'What questions or worries do you want to discuss with a doctor?';

  @override
  String get promptDoctorHint =>
      'e.g. what further treatment looks like, what happens if I stop';

  @override
  String get promptDoctorLabel => 'Questions for my doctor';

  @override
  String get promptCannotCommunicateQ =>
      'If one day you cannot communicate, what preferences should be on record?';

  @override
  String get promptCannotCommunicateHint =>
      'e.g. no breathing tube, a peaceful death at home';

  @override
  String get promptCannotCommunicateLabel => 'If I cannot communicate';

  @override
  String get frRequested => 'Requested';

  @override
  String get frQuoted => 'Quote received';

  @override
  String get frInterested => 'Family interested';

  @override
  String get frDeclined => 'Declined';

  @override
  String get claimNotStarted => 'Not started';

  @override
  String get claimGathering => 'Gathering documents';

  @override
  String get claimReady => 'Ready to contact insurer (outside the app)';

  @override
  String get dispCremation => 'Cremation';

  @override
  String get dispBurial => 'Burial';

  @override
  String get dispOther => 'Other';

  @override
  String get fileRefOnly => 'Reference only';

  @override
  String get fileMockAttachment => 'Mock attachment (DEMO)';

  @override
  String get accessNotShared => 'Not shared';

  @override
  String get accessShared => 'Shared';

  @override
  String get accessRevoked => 'Revoked';

  @override
  String get apiTimeout => 'Server did not respond (timeout)';

  @override
  String apiUnreachable(String detail) {
    return 'Could not reach the server: $detail';
  }

  @override
  String get tplWishHeading => 'What I want the people who matter to know';

  @override
  String get guideFallback =>
      'Nothing in the guide matches this question yet. Please ask your care team.';

  @override
  String taskNoteInterested(String organizer) {
    return 'Interested in the quote from $organizer';
  }

  @override
  String taskNoteDeclined(String organizer) {
    return 'Declined the quote from $organizer';
  }

  @override
  String get fdFamily => 'Family';

  @override
  String get fdContact => 'Contact';

  @override
  String get fdCeremony => 'Ceremony';

  @override
  String get fdDisposition => 'Disposition';

  @override
  String get fdReligion => 'Religion / culture';

  @override
  String get fdVenue => 'Venue / area';

  @override
  String get fdBudget => 'Budget';

  @override
  String get fdFlowersMusic => 'Flowers / music';

  @override
  String get guideNotReady =>
      'The Q&A service is not ready yet. Please ask your care team.';

  @override
  String get remoteNoUndoDeath =>
      'There is no endpoint to undo the simulated event in remote mode yet.';

  @override
  String get modeBannerMock => 'All data is fictional • mock (offline)';

  @override
  String get modeBannerRemote => 'Fictional data • remote (team FastAPI)';

  @override
  String get chooseRole => 'Choose role';

  @override
  String get switchRoleTitle => 'Switch role';

  @override
  String get switchRoleDisclaimer =>
      'Demo only. Not authentication, and not a server permission.';

  @override
  String get personaPatient => 'Main user, 62 — fictional';

  @override
  String get personaCaregiver => 'Son / main caregiver — fictional';

  @override
  String get personaOrganizer =>
      'Sample funeral organizer — not a real company';

  @override
  String get personaAdmin => 'Controls the simulation only';

  @override
  String get permissionDeniedGeneric =>
      'You do not have access to this section';

  @override
  String permissionDeniedScope(String scope) {
    return 'The patient has not shared \"$scope\" with you';
  }

  @override
  String get permissionNotInherited =>
      'Access is never inherited automatically; the patient must choose to share.';

  @override
  String get loadFailed => 'Could not load data';

  @override
  String get retry => 'Retry';

  @override
  String get switchToMock => 'Switch to DEMO data (mock)';

  @override
  String noPermission(String scope) {
    return 'No access: $scope';
  }

  @override
  String get thisRole => 'this role';

  @override
  String saveFailed(String error) {
    return 'Could not save: $error';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String notConnectedBody(String what) {
    return '$what is not connected in this prototype. Nothing is sent anywhere.';
  }

  @override
  String get understood => 'Got it';

  @override
  String get loading => 'Loading';

  @override
  String get navHome => 'Home';

  @override
  String get navWishes => 'Wishes';

  @override
  String get navMore => 'More';

  @override
  String get navToday => 'Today';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navGuide => 'Guide';

  @override
  String get languageLabel => 'Language';

  @override
  String get statusNotStarted => 'Not started';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusDraft => 'Draft';

  @override
  String sharedNCategories(String count) {
    return 'Sharing $count categories';
  }

  @override
  String get stepFuneral => 'Funeral';

  @override
  String get stepSharing => 'Sharing';

  @override
  String get wishesStartHere => 'Start here';

  @override
  String get stepValues => 'What matters to me';

  @override
  String get wishesValuesBody =>
      'Answer 5 short typed questions, then review a plain-language summary before confirming.';

  @override
  String get wishesLivingWillBody =>
      'Explainer, status and the official e-Living Will link';

  @override
  String get wishesFuneralBody => 'Ceremony, venue, budget, contact person';

  @override
  String get contactsTitleLong => 'Trusted contacts and sharing';

  @override
  String get contactsSubtitle =>
      'Choose who sees which category; revoke any time';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get documentsSubtitle => 'Document references, not real uploads';

  @override
  String get insuranceSubtitle => 'Policies and contacts';

  @override
  String get lastWillSubtitle =>
      'Separate from the Living Will — where it is kept and who advises';

  @override
  String get myWishesTitle => 'My Wishes';

  @override
  String get promise =>
      'Even when you can no longer speak, your wishes will not be lost';

  @override
  String get wishesHubBody =>
      'Every part is optional and can be done a little at a time. Recording your wishes is about preserving preferences — it does not mean you are dying soon.';

  @override
  String get familyRecordsEyebrow => 'Records for your family';

  @override
  String get wishSummaryRequired =>
      'Please create or write a summary before confirming';

  @override
  String get wishConfirmTitle => 'Confirm this summary?';

  @override
  String get wishConfirmBody =>
      'This summary will be saved as a confirmed version. You can still edit it later (a new version is created). It is not a legal Living Will.';

  @override
  String wishConfirmedVersion(String version) {
    return 'Confirmed — version $version';
  }

  @override
  String wishCurrentVersion(String version) {
    return 'Current: version $version';
  }

  @override
  String updatedAt(String date) {
    return 'Updated $date';
  }

  @override
  String versionN(String version) {
    return 'Version $version';
  }

  @override
  String questionNofM(String n, String total) {
    return 'Question $n of $total';
  }

  @override
  String get summaryFromAi => 'AI draft (FastAPI) — needs review';

  @override
  String get summaryFromTemplate => 'Template summary — not AI';

  @override
  String get draftSaved => 'Draft saved';

  @override
  String get versionHistory => 'Version history';

  @override
  String get back => 'Back';

  @override
  String get skipQuestion => 'Skip this one';

  @override
  String get next => 'Next';

  @override
  String get originalAnswers => 'Your original answers (kept as typed)';

  @override
  String get skipped => '(skipped)';

  @override
  String get editAnswers => 'Edit answers';

  @override
  String get plainSummaryEditable => 'Plain-language summary (editable)';

  @override
  String get generateSummary => 'Create summary from answers';

  @override
  String get summary => 'Summary';

  @override
  String get summaryHint => 'Tap \"Create summary\" or write your own';

  @override
  String get summaryDraftNotice =>
      'The summary stays a draft until you confirm it, and it is not a legal document.';

  @override
  String get saveDraft => 'Save draft';

  @override
  String get approveSummary => 'I approve this summary';

  @override
  String openLinkFailed(String url) {
    return 'Could not open link: $url';
  }

  @override
  String get lwDocTitleRequired =>
      'Enter the formal document title before choosing \"Formal document recorded\"';

  @override
  String get lwDefaultDocType => 'Advance directive';

  @override
  String get lwSaved => 'Living Will status saved';

  @override
  String get lwExplainer =>
      '• Advance care preferences: what you record in this app helps your family and care team understand you, but has no legal force.\n• Living Will / advance directive: a legal document made through the official channel. This app is not connected to it.\n• Last will: about property and inheritance — a different kind of document.';

  @override
  String get lwOpensInBrowser =>
      '(opens in your browser — no data is exchanged)';

  @override
  String lastUpdated(String date) {
    return 'Last updated $date';
  }

  @override
  String get pickDocDate => 'Choose the document date';

  @override
  String dateValue(String date) {
    return 'Date: $date';
  }

  @override
  String get lwDifferenceTitle =>
      'Advance care preferences vs. a legal Living Will';

  @override
  String get lwOpenOfficial => 'Open the official e-Living Will site';

  @override
  String get myStatus => 'My status';

  @override
  String get lwFormalRefTitle => 'Formal document reference (if any)';

  @override
  String get lwFormalRefSubtitle =>
      'Reference details only — no file upload in this prototype';

  @override
  String get docTitle => 'Document title';

  @override
  String get docType => 'Document type';

  @override
  String get docTypeHint => 'e.g. Section 12 advance directive';

  @override
  String get docReference => 'Reference no. / where it is kept';

  @override
  String get docReferenceHint => 'mock://... or \"kept at home\"';

  @override
  String get save => 'Save';

  @override
  String get funeralConfirmed => 'Funeral wishes confirmed';

  @override
  String get funeralCeremonyHint =>
      'e.g. 3 nights of chanting / a simple ceremony';

  @override
  String get funeralBudget => 'Budget range';

  @override
  String get funeralBudgetHint => 'e.g. ฿100,000–200,000';

  @override
  String get notSpecified => 'Not specified';

  @override
  String sharedSince(String name, String date) {
    return '$name (since $date)';
  }

  @override
  String get funeralNotContract =>
      'These are your preferences, not a funeral contract or booking. Every field is optional.';

  @override
  String get funeralReligion => 'Religion / culture (optional)';

  @override
  String get funeralVenue => 'Venue / area';

  @override
  String get funeralFlowersMusic => 'Flowers / music';

  @override
  String get funeralNotes => 'Other personal wishes';

  @override
  String get funeralContactPerson => 'Preferred main contact person';

  @override
  String get funeralPreferredOrganizer =>
      'Preferred organizer (optional, DEMO)';

  @override
  String get whoCanSee => 'Who can see this';

  @override
  String get manageSharing => 'Manage sharing';

  @override
  String get sharedWithNobody => 'Not shared with anyone — only you can see it';

  @override
  String get confirmWishes => 'Confirm wishes';

  @override
  String get contactAdded => 'Contact added — nothing is shared yet';

  @override
  String get contactsBanner =>
      'Share one category at a time and revoke any time. Caregivers never get access automatically. In DEMO mode changes apply instantly (a real server must enforce the same rules).';

  @override
  String get hasAppAccount => 'Has an app account (DEMO)';

  @override
  String get noAppAccount =>
      'No app account yet — you can share, but they cannot view yet';

  @override
  String scopeShared(String scope) {
    return 'Shared \"$scope\"';
  }

  @override
  String scopeRevoked(String scope) {
    return 'Revoked \"$scope\"';
  }

  @override
  String allRevoked(String name) {
    return 'Revoked all access for $name';
  }

  @override
  String get addTrustedContact => 'Add a trusted contact (DEMO)';

  @override
  String get nameFictional => 'Name (fictional)';

  @override
  String get relationship => 'Relationship';

  @override
  String get phoneFictional => 'Phone (fictional)';

  @override
  String get add => 'Add';

  @override
  String get contactsTitle => 'Contacts & sharing';

  @override
  String get addContact => 'Add contact';

  @override
  String get noContacts => 'No contacts yet';

  @override
  String get revokeAll => 'Revoke all';

  @override
  String get confirmedByPatient => 'Confirmed by patient';

  @override
  String get aiDraft => 'AI draft';

  @override
  String get templateSummary => 'Template summary';

  @override
  String get whatMattersTitle => 'What matters to me';

  @override
  String get noConfirmedSummary => 'No confirmed summary yet';

  @override
  String patientYouCareFor(String name) {
    return 'Caring for: $name';
  }

  @override
  String deathBannerSubtitle(String date) {
    return '$date — see the family checklist';
  }

  @override
  String doneNofM(String done, String total) {
    return '$done of $total done';
  }

  @override
  String get deathBannerTitle => 'Death verification received (SIMULATED)';

  @override
  String get openList => 'Open list';

  @override
  String get familyChecklistTitle => 'Family checklist';

  @override
  String simulatedAt(String date) {
    return 'Simulated at $date';
  }

  @override
  String get afterDeathDisclaimer =>
      'A memory aid only. The app notifies no government office, sets no deadlines and gives no legal advice.';

  @override
  String get noAfterDeathTasks =>
      'No after-death checklist yet\n(It appears once the demo admin simulates the event and you are the nominated caregiver.)';

  @override
  String noteValue(String note) {
    return 'Note: $note';
  }

  @override
  String get noteSaved => 'Note saved';

  @override
  String get afterDeathTitle => 'After death (SIMULATED)';

  @override
  String get sharedWishesTitle => 'Shared wishes';

  @override
  String get documentsShort => 'Documents';

  @override
  String get addNote => 'Add note';

  @override
  String get chooseOrganizerAndQuote =>
      'Choose an organizer and request a quote';

  @override
  String get sendQuoteRequestTitle => 'Send a quote request?';

  @override
  String sendQuoteRequestBody(String organizer) {
    return '\"$organizer\" will see only: the family name, the contact (you) and the funeral wishes the patient shared.\nThey will not see diagnosis, symptoms, medication, insurance or private documents.\n\nThis is a price enquiry, not a booking or payment (DEMO).';
  }

  @override
  String get sendRequest => 'Send request';

  @override
  String requestSentTo(String organizer) {
    return 'Request sent to $organizer';
  }

  @override
  String get markedInterested => 'Marked as interested';

  @override
  String get quoteDeclined => 'Quote declined';

  @override
  String sentAt(String date) {
    return 'Sent $date';
  }

  @override
  String sampleQuote(String amount) {
    return 'Sample quote: $amount';
  }

  @override
  String remarkValue(String note) {
    return 'Remark: $note';
  }

  @override
  String receivedAt(String date) {
    return 'Received $date';
  }

  @override
  String get funeralOrganizersTitle => 'Funeral organizers (DEMO)';

  @override
  String get organizersFictional =>
      'Organizers are fictional. No real booking or payment.';

  @override
  String get yourRequests => 'Your requests';

  @override
  String get noRequests => 'No requests yet';

  @override
  String get chooseOrganizer => 'Choose an organizer';

  @override
  String get requestQuote => 'Request a quote';

  @override
  String get waitingForQuote => 'Waiting for the organizer\'s quote';

  @override
  String get interested => 'Interested';

  @override
  String get decline => 'Decline';

  @override
  String updatedByPatient(String date) {
    return 'Updated by the patient $date';
  }

  @override
  String get status => 'Status';

  @override
  String get yourAccess => 'Your access';

  @override
  String get nothingShared =>
      'The patient has not shared anything with you yet';

  @override
  String get reference => 'Reference';

  @override
  String get sharedDocuments => 'Shared documents';

  @override
  String get noFuneralWishes =>
      'The patient has not recorded funeral wishes yet';

  @override
  String get venue => 'Venue';

  @override
  String get otherWishes => 'Other wishes';

  @override
  String get mainContact => 'Main contact';

  @override
  String get patientPreferenceNotContract =>
      'These are the patient\'s preferences, not a contract or booking.';

  @override
  String get requestOrganizerQuote => 'Request a quote from an organizer';

  @override
  String get filterAll => 'All';

  @override
  String get insProviderFictional => 'Insurer (fictional)';

  @override
  String get insNickname => 'Policy nickname';

  @override
  String get insNumberFictional => 'Policy number (fictional)';

  @override
  String get insAgentContact => 'Agent / contact';

  @override
  String get insuranceBanner =>
      'This list helps your family know which policies exist. The app is not connected to insurers, does not calculate payouts and does not file claims.';

  @override
  String get addPolicyDemo => 'Add a policy (DEMO)';

  @override
  String get policyAdded => 'Policy added';

  @override
  String get addPolicy => 'Add policy';

  @override
  String get noPolicies => 'No policies yet';

  @override
  String get company => 'Company';

  @override
  String get policyNumber => 'Policy number';

  @override
  String get insBeneficiary => 'Beneficiary';

  @override
  String get claimStatusField => 'Claim paperwork status (self-tracked)';

  @override
  String get statusUpdated => 'Status updated';

  @override
  String get documentsPatientBanner =>
      'Only reference details (metadata) are stored; real uploads need the backend. Please do not add real documents to this prototype.';

  @override
  String get documentsSharedBanner =>
      'Only documents in categories the patient shared with you are shown';

  @override
  String fileStatusValue(String status) {
    return 'File status: $status';
  }

  @override
  String accessCategoryValue(String scope) {
    return 'Access category: $scope';
  }

  @override
  String referenceValue(String ref) {
    return 'Reference: $ref';
  }

  @override
  String contactValue(String contact) {
    return 'Contact: $contact';
  }

  @override
  String whoCanSeeCategory(String scope) {
    return 'Visible to: people you share \"$scope\" with';
  }

  @override
  String get addDocument => 'Add document';

  @override
  String get noAccessibleDocuments => 'No documents you can access yet';

  @override
  String get addDocumentDemo => 'Add document details (DEMO)';

  @override
  String get type => 'Type';

  @override
  String get referenceLocation => 'Reference / location';

  @override
  String get referenceLocationHint =>
      'e.g. kept at the lawyer\'s office (DEMO)';

  @override
  String get relatedContactOptional => 'Related contact (optional)';

  @override
  String get remark => 'Remark';

  @override
  String get saveReference => 'Save reference';

  @override
  String get referenceSaved => 'Reference saved (no file uploaded)';

  @override
  String get lastWillBanner =>
      'A last will is about property and inheritance, separate from the Living Will, which is about medical care.\nThis app only records whether a will exists, where it is kept and whom to contact. It does not draft wills and is not legal advice.';

  @override
  String get addReference => 'Add reference';

  @override
  String get noLastWill =>
      'No last-will details yet\nTap \"Add reference\" to record where it is kept and who advises';

  @override
  String get storedAtReference => 'Kept at / reference';

  @override
  String get legalAdvisor => 'Legal advisor';

  @override
  String get updated => 'Updated';

  @override
  String requestWithheld(String id) {
    return 'Request $id (details withdrawn)';
  }

  @override
  String get quoteRequests => 'Quote requests';

  @override
  String get organizerBanner =>
      'You only see the minimal funeral details the family allowed — no medical, insurance or private documents.';

  @override
  String get partnerFeeNote =>
      'Partner referral fee (future): a business hypothesis only. Nothing is charged in this prototype.';

  @override
  String get sendSampleQuote => 'Send a sample quote';

  @override
  String get editQuote => 'Edit quote';

  @override
  String lastSent(String date) {
    return 'Last sent $date';
  }

  @override
  String get sendQuote => 'Send quote';

  @override
  String get updateQuote => 'Update quote';

  @override
  String get sampleQuoteSent => 'Sample quote sent';

  @override
  String get requestDetail => 'Request detail';

  @override
  String get requestNotFound => 'Request not found';

  @override
  String get familySharedMinimal => 'Details the family shared (minimal)';

  @override
  String get detailsWithdrawn =>
      'The patient/family withdrew funeral-wish sharing, so the details are hidden.';

  @override
  String get estimatedTotal => 'Estimated total (THB)';

  @override
  String get enterAmount => 'Please enter an amount';

  @override
  String get items => 'Items';

  @override
  String get itemsHint => 'e.g. 3 nights of chanting, flowers, hearse';

  @override
  String get enterItems => 'Please enter the items';

  @override
  String get quoteNotContract =>
      'A sample quote — not a contract, and no payment.';

  @override
  String get requestDeclined => 'Request declined';

  @override
  String get cannotTakeJob => 'Cannot take this job';

  @override
  String get adminBanner =>
      'This screen only controls the demo scenario during a presentation. It is not a clinical feature; nothing notifies government offices or verifies anything medically.';

  @override
  String adminPatientNominee(String patient, String nominee) {
    return 'Patient: $patient • Nominee: $nominee';
  }

  @override
  String get adminNoEvent => 'Status: no event yet';

  @override
  String adminSimulatedAt(String date) {
    return 'Status: simulated at $date';
  }

  @override
  String simulateDeathBody(String time) {
    return 'Simulates the system receiving death verification for the fictional patient.\n• Not a caregiver declaration, not a government notification, not a medical verification.\n• The nominated caregiver will see the checklist.\nTime: $time';
  }

  @override
  String get simulateEvent => 'Simulate event';

  @override
  String get eventSimulated =>
      'Event simulated — switch to the caregiver role to see the checklist';

  @override
  String get notSet => 'Not set';

  @override
  String get isSet => 'Set';

  @override
  String get resetBody =>
      'All fictional data returns to its defaults (every edit is lost).';

  @override
  String get reset => 'Reset';

  @override
  String get adminTitle => 'Demo Admin (demo only)';

  @override
  String get deathEventTitle => 'Death verification event (SIMULATED)';

  @override
  String get eventCleared => 'Simulated event cleared';

  @override
  String get clearEvent => 'Clear simulated event';

  @override
  String get apiConnection => 'API connection';

  @override
  String get mode => 'Mode';

  @override
  String get modesNotMixed =>
      'Data from the two modes is never mixed; switching reloads everything.';

  @override
  String get resetDemo => 'Reset demo data';

  @override
  String get resetDemoQ => 'Reset demo data?';

  @override
  String get demoReset => 'Demo data reset';

  @override
  String get onb1Eyebrow => 'What the app does';

  @override
  String get onb1Title =>
      'Even when you cannot speak,\nyour wishes will not be lost';

  @override
  String get onb1Body =>
      'Record what matters to you so your family and care team understand — whenever you are ready, and editable any time.';

  @override
  String get onb1Point1 => 'What matters to me, and the Living Will';

  @override
  String get onb1Point2 => 'Funeral wishes';

  @override
  String get onb1Point3 => 'What to prepare for your family';

  @override
  String get onb2Eyebrow => 'Prepare ahead';

  @override
  String get onb2Title =>
      'Questions that follow your answers,\nending in a plan';

  @override
  String get onb2Point1 => 'Documents, insurance, will and funeral';

  @override
  String get onb2Point2 =>
      'People who depend on you, and a message for loved ones';

  @override
  String get onb3Eyebrow => 'Privacy';

  @override
  String get onb3Title => 'You choose\nwho sees what';

  @override
  String get onb3Body =>
      'Share one category at a time and revoke any time. Caregivers never get access automatically.';

  @override
  String get onb3Point1 => 'This prototype uses fictional (DEMO) data only';

  @override
  String get onb3Point2 => 'Please do not enter real data or documents';

  @override
  String get getStarted => 'Get started';

  @override
  String get previewReady => 'Ready to discuss';

  @override
  String get previewSharedWithSon => 'Shared with son';

  @override
  String get previewTwoCategories => '2 categories';

  @override
  String get skip => 'Skip';

  @override
  String get previewEyebrow => 'Preview (DEMO)';

  @override
  String get demoOnly => 'Demo only';

  @override
  String get chooseDemoRole => 'Choose a demo role (DEMO)';

  @override
  String get roleSelectBody =>
      'Everyone listed is fictional. Choosing a role is not authentication.';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get careGuideTitle => 'Self-care guide';

  @override
  String get heroEyebrow => 'My Wishes';

  @override
  String get heroBody =>
      'Record when you are ready — optional, and editable any time';

  @override
  String get openMyWishes => 'Open My Wishes';

  @override
  String get consentPrivacy => 'Consent & privacy';

  @override
  String get consentBody =>
      '• All data in this prototype is fictional\n• Choose what to share, category by category, under \"Contacts & sharing\"\n• DEMO data is stored on this device (not encrypted) — never enter real data';

  @override
  String get languageBody =>
      'Choose the app language. Names are always shown in Thai.';

  @override
  String get careGuideSubtitle => 'Articles, search and questions';

  @override
  String get profileDemo => 'Profile (DEMO)';

  @override
  String get name => 'Name';

  @override
  String get age => 'Age';

  @override
  String get replayOnboarding => 'Replay the introduction';

  @override
  String get educationNotice =>
      'Educational content, not individualized medical advice';

  @override
  String get searching => 'Searching…';

  @override
  String get ask => 'Ask';

  @override
  String get noMatchingSource => 'No matching source';

  @override
  String sourceArticle(String title) {
    return 'Source: the \"$title\" article in this guide';
  }

  @override
  String sourceValue(String source) {
    return 'Source: $source';
  }

  @override
  String get askTyped => 'Ask a question (typed)';

  @override
  String get askHint => 'e.g. what should I do if I have a fever?';

  @override
  String get searchArticles => 'Search articles';

  @override
  String get noArticles => 'No articles found';

  @override
  String get familyContacts => 'Family contacts';

  @override
  String get guideSource =>
      'Sample content for demonstration (DEMO) — not yet reviewed by the care team; not a substitute for individual advice';

  @override
  String get guideCaregiverTitle => 'Caring for the carer';

  @override
  String get guideCaregiverCategory => 'For caregivers';

  @override
  String get guideCaregiverBody =>
      'Share tasks across the family, take regular breaks, and ask the palliative care team for support.';

  @override
  String get guideCaregiverKeywords =>
      'caregiver, carer, stress, burnout, family';

  @override
  String get guidePalliativeTitle => 'What is palliative care?';

  @override
  String get guidePalliativeCategory => 'Palliative care';

  @override
  String get guidePalliativeBody =>
      'Care focused on comfort, relieving suffering and respecting wishes. It can run alongside cancer treatment and is not only for the final stage.';

  @override
  String get guidePalliativeKeywords =>
      'palliative, end of life, comfort, quality of life';

  @override
  String get guideLivingWillTitle => 'Living Will vs. last will';

  @override
  String get guideLivingWillCategory => 'Wishes';

  @override
  String get guideLivingWillBody =>
      'A Living Will (advance directive refusing certain health services) is about medical care. A last will is about property and inheritance. They are different documents. The wishes you record in this app are not a legal document.';

  @override
  String get guideLivingWillKeywords =>
      'living will, last will, advance directive, estate, section 12';

  @override
  String get guideInsuranceFuneralTitle =>
      'Insurance and funeral planning basics';

  @override
  String get guideInsuranceFuneralCategory => 'Family';

  @override
  String get guideInsuranceFuneralBody =>
      'List policies and contacts in advance and ask insurers directly which documents they need. Funeral wishes in this app are preferences, not a contract or booking.';

  @override
  String get guideInsuranceFuneralKeywords =>
      'insurance, claim, funeral, beneficiary, cremation';

  @override
  String get navPrepare => 'Prepare';

  @override
  String get prepTitle => 'Prepare for the people you love';

  @override
  String get prepIntro =>
      'Answer one question at a time and the app will sum up what to prepare in case one day you are no longer here. Every answer is saved, so you can come back any time.';

  @override
  String prepAnswered(String count) {
    return '$count answered';
  }

  @override
  String get prepBack => 'Back';

  @override
  String get prepNext => 'Next';

  @override
  String get prepSkip => 'Skip';

  @override
  String get prepTypeHint => 'Type your answer';

  @override
  String get prepPlanTitle => 'What to prepare';

  @override
  String get prepPlanIntro =>
      'Based on your answers. This is guidance only, not legal or financial advice.';

  @override
  String get prepOpen => 'Open';

  @override
  String get prepChangeLast => 'Change last answer';

  @override
  String get prepStartOver => 'Start over';

  @override
  String get prepStartOverTitle => 'Start all over?';

  @override
  String get prepStartOverBody =>
      'Your current answers will be cleared and you will start from the first question.';

  @override
  String get prepSourceNote =>
      'The backend sends the questions and picks each one from your earlier answers (currently a local demo set).';

  @override
  String get prepHomeTitle => 'Prepare ahead';

  @override
  String get prepHomeStart =>
      'Answer a few short questions to see what to prepare for your family.';

  @override
  String prepHomeInProgress(String count) {
    return '$count answered so far. Pick up where you left off.';
  }

  @override
  String prepHomeDone(String count) {
    return '$count things to prepare';
  }

  @override
  String get prepStartButton => 'Start';

  @override
  String get prepContinueButton => 'Continue';

  @override
  String get prepViewPlanButton => 'See what to prepare';

  @override
  String get prepQTrustedPerson =>
      'If one day you are no longer here, who would you want to take care of things?';

  @override
  String get prepHelpTrustedPerson =>
      'Pick the closest match. You can change your mind later.';

  @override
  String get prepQAssets =>
      'Do you have assets you want to pass on, such as a house, land or savings?';

  @override
  String get prepQWill => 'Do you have a will yet?';

  @override
  String get prepQInsurance => 'Do you have any of these benefits or policies?';

  @override
  String get prepHelpMulti => 'Choose all that apply.';

  @override
  String get prepQCareWishes =>
      'Have you recorded your wishes about care at the end of life?';

  @override
  String get prepHelpCareWishes =>
      'For example a Living Will, or telling your family which treatments you do or do not want.';

  @override
  String get prepQDependents => 'Is anyone depending on you?';

  @override
  String get prepQDigital =>
      'Do you have online accounts your family may need to handle, such as banking apps, social media or photos?';

  @override
  String get prepHelpDigital => 'Never type passwords into this app.';

  @override
  String get prepQReligion => 'Which beliefs should your ceremony follow?';

  @override
  String get prepQDonation => 'Are you interested in organ or body donation?';

  @override
  String get prepQMessage =>
      'Is there a message you would like to leave for the people you love?';

  @override
  String get prepHelpMessage => 'Optional. You can skip this.';

  @override
  String get prepOptSpouse => 'Spouse or partner';

  @override
  String get prepOptChild => 'A child';

  @override
  String get prepOptSibling => 'A sibling';

  @override
  String get prepOptFriend => 'A trusted friend';

  @override
  String get prepOptUnsure => 'Not sure yet';

  @override
  String get prepOptYes => 'Yes';

  @override
  String get prepOptNo => 'No';

  @override
  String get prepOptHasWill => 'I have one';

  @override
  String get prepOptInProgress => 'In progress';

  @override
  String get prepOptNoWill => 'Not yet';

  @override
  String get prepOptLifeInsurance => 'Life insurance';

  @override
  String get prepOptSocialSecurity => 'Social Security';

  @override
  String get prepOptGovPension => 'Government pension';

  @override
  String get prepOptNone => 'None';

  @override
  String get prepOptRecorded => 'Already recorded';

  @override
  String get prepOptWantTo => 'Not yet, but I want to';

  @override
  String get prepOptNotNow => 'Not ready to think about it';

  @override
  String get prepOptChildren => 'Young children';

  @override
  String get prepOptElders => 'Parents or elderly relatives';

  @override
  String get prepOptPets => 'Pets';

  @override
  String get prepOptBuddhist => 'Buddhist';

  @override
  String get prepOptChristian => 'Christian';

  @override
  String get prepOptMuslim => 'Muslim';

  @override
  String get prepOptOther => 'Other';

  @override
  String get prepOptOrgan => 'Organ donation';

  @override
  String get prepOptBody => 'Body donation';

  @override
  String get prepItemIdDocs =>
      'Keep copies of your ID card and house registration together';

  @override
  String get prepItemIdDocsDetail =>
      'Your family needs these to register the death, close accounts and make claims. Note in the app where they are kept.';

  @override
  String get prepItemChoosePerson => 'Choose a trusted person to act for you';

  @override
  String get prepItemChoosePersonDetail =>
      'Add them as a contact and talk with them about what you would like them to handle.';

  @override
  String get prepItemTellPerson =>
      'Tell the person you chose where your important papers are';

  @override
  String get prepItemTellPersonDetail =>
      'Share what they need in the app. They only see the categories you choose.';

  @override
  String get prepItemListAssets => 'List your assets and bank accounts';

  @override
  String get prepItemListAssetsDetail =>
      'Note the bank, account type and where title deeds are kept. No full account numbers or passwords.';

  @override
  String get prepItemWillLocation => 'Record where your will is kept';

  @override
  String get prepItemWillLocationDetail =>
      'And who the executor or legal contact is.';

  @override
  String get prepItemMakeWill => 'Finish making your will';

  @override
  String get prepItemMakeWillDetail =>
      'There are several ways, such as at the district office or with a lawyer. This app does not draft wills.';

  @override
  String get prepItemPolicies => 'Gather your policies and beneficiary details';

  @override
  String get prepItemPoliciesDetail =>
      'Record the insurer, policy name and contact so your family can claim.';

  @override
  String get prepItemSocialSecurity =>
      'Tell your family about your Social Security benefits';

  @override
  String get prepItemSocialSecurityDetail =>
      'Your family may be able to claim funeral and death benefits at the Social Security Office.';

  @override
  String get prepItemPension => 'Prepare your pension details';

  @override
  String get prepItemPensionDetail =>
      'Note your former agency and a contact. Your family must notify them to claim related benefits.';

  @override
  String get prepItemLivingWill => 'Record your end-of-life care wishes';

  @override
  String get prepItemLivingWillDetail =>
      'Start with \"What matters to me\", then do a Living Will when you are ready.';

  @override
  String get prepItemShareLivingWill =>
      'Tell your family where your Living Will is';

  @override
  String get prepItemShareLivingWillDetail =>
      'Add the document details in the app and share them with your caregiver.';

  @override
  String get prepItemGuardian => 'Plan a guardian for your children';

  @override
  String get prepItemGuardianDetail =>
      'Talk with the person you would choose, and ask a lawyer about naming a guardian.';

  @override
  String get prepItemElders =>
      'Plan who will look after your parents or elderly relatives';

  @override
  String get prepItemEldersDetail =>
      'Write down regular costs and who helps care for them now.';

  @override
  String get prepItemPets => 'Find a new home for your pets';

  @override
  String get prepItemPetsDetail =>
      'Name who will take them and note their vet.';

  @override
  String get prepItemDigital => 'List your online accounts';

  @override
  String get prepItemDigitalDetail =>
      'Note each service and what should happen to it, such as closing it or keeping the photos. Keep passwords outside this app.';

  @override
  String get prepItemFuneral => 'Record your funeral wishes';

  @override
  String get prepItemFuneralDetail =>
      'Note the ceremony, place, budget and contact person.';

  @override
  String get prepItemFuneralBuddhistDetail =>
      'Note the temple, how many nights of chanting, and the budget.';

  @override
  String get prepItemFuneralMuslimDetail =>
      'Islamic tradition usually holds the burial soon after death. Record the mosque and a contact person in advance.';

  @override
  String get prepItemOrgan => 'Register as an organ donor';

  @override
  String get prepItemOrganDetail =>
      'Contact the Thai Red Cross Organ Donation Centre and tell your family.';

  @override
  String get prepItemBody => 'Arrange body donation';

  @override
  String get prepItemBodyDetail =>
      'Contact a medical school that accepts body donation and tell your family.';

  @override
  String get prepItemDonationTalk => 'Talk with your family about donation';

  @override
  String get prepItemDonationTalkDetail =>
      'Decide when you are ready. Telling your family helps them follow your wishes.';

  @override
  String get prepItemMessage => 'Write a message for the people you love';

  @override
  String get prepItemMessageDetail =>
      'Add it to \"What matters to me\" when you are ready.';

  @override
  String get prepItemMessageSaved => 'Your message is saved';

  @override
  String get prepItemMessageSavedDetail =>
      'Review it in \"What matters to me\" and share it with your caregiver when ready.';

  @override
  String get onb2Body =>
      'Answer one at a time; each question depends on the ones before. Stop and come back any time.';
}
