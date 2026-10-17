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
  String get roleClinician => 'Clinician';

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
  String get scopeTreatment => 'Treatment';

  @override
  String get scopeSymptoms => 'Symptoms & check-ins';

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
  String get symFever => 'Fever / chills';

  @override
  String get symPain => 'Pain';

  @override
  String get symNausea => 'Nausea / vomiting';

  @override
  String get symFatigue => 'Fatigue';

  @override
  String get symDiarrhea => 'Diarrhea';

  @override
  String get symDyspnea => 'Shortness of breath';

  @override
  String get symOther => 'Other (describe)';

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
  String get sevMild => 'Mild';

  @override
  String get sevModerate => 'Moderate';

  @override
  String get sevSevere => 'Severe';

  @override
  String get trendBetter => 'Better';

  @override
  String get trendSame => 'Same';

  @override
  String get trendWorse => 'Worse';

  @override
  String get srcPatientSelf => 'Patient self-report';

  @override
  String get srcCaregiverObserved => 'Caregiver observed';

  @override
  String get srcCaregiverRelayed => 'Caregiver relayed for patient';

  @override
  String get checkInComfortable => 'Comfortable';

  @override
  String get checkInSomeSymptoms => 'Some symptoms';

  @override
  String get checkInNeedHelp => 'Need help';

  @override
  String get txChemotherapy => 'Chemotherapy';

  @override
  String get txRadiotherapy => 'Radiotherapy';

  @override
  String get txTargeted => 'Targeted therapy';

  @override
  String get txSupportive => 'Supportive medication';

  @override
  String get txLab => 'Lab result';

  @override
  String get txAdr => 'Adverse drug reaction';

  @override
  String get txDelay => 'Delay / hold';

  @override
  String get txDoseChange => 'Dose change (history)';

  @override
  String get txVisit => 'Hospital visit';

  @override
  String get txSymptom => 'Reported symptom';

  @override
  String get txStatusPlanned => 'Planned';

  @override
  String get txStatusAdministered => 'Administered';

  @override
  String get txStatusDelayed => 'Delayed';

  @override
  String get txStatusHeld => 'Held';

  @override
  String get txStatusCompleted => 'Completed';

  @override
  String get txStatusNoted => 'Noted';

  @override
  String get alertStatusNew => 'New';

  @override
  String get alertStatusAcknowledged => 'Acknowledged';

  @override
  String get alertStatusReviewed => 'Reviewed';

  @override
  String get alertStatusClosed => 'Closed';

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
  String get monitoringDisclaimer =>
      'This app is not monitored 24/7. In an emergency call 1669 or go to the nearest emergency department.';

  @override
  String get redFlagDyspnea =>
      'Severe breathing difficulty: call 1669 or go to the emergency department now.';

  @override
  String get redFlagFever =>
      'Fever ≥ 38°C during chemotherapy: contact your oncology team immediately.';

  @override
  String get redFlagNeedHelp => 'Patient checked in as \"Need help\".';

  @override
  String get apiTimeout => 'Server did not respond (timeout)';

  @override
  String apiUnreachable(String detail) {
    return 'Could not reach the server: $detail';
  }

  @override
  String get tplWishHeading => 'What I want the people who matter to know';

  @override
  String tplVisitHeading(String days) {
    return 'Pre-visit summary draft (TEMPLATE — not AI, must be reviewed), last $days days';
  }

  @override
  String get tplVisitNoReports => 'No symptom reports in this period';

  @override
  String tplVisitReports(String count) {
    return 'Reported symptoms ($count):';
  }

  @override
  String get tplVisitNoTreatment => 'No treatment data in this period';

  @override
  String get tplVisitTreatment => 'Treatment:';

  @override
  String tplPlannedGiven(String planned, String given) {
    return 'planned $planned / given $given';
  }

  @override
  String get tplVisitNoCheckIns => 'No daily check-ins';

  @override
  String get tplVisitNoExam =>
      'No physical exam findings — the system never generates them';

  @override
  String get tplNoReportsSelected => 'No symptom reports selected';

  @override
  String get guideFallback =>
      'Nothing in the guide matches this question yet. Please ask your care team.';

  @override
  String get noteSignedLocked =>
      'A signed note cannot be edited; add an addendum instead.';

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
  String get personaPatient => 'Colorectal cancer patient, 62 — fictional';

  @override
  String get personaCaregiver => 'Son / main caregiver — fictional';

  @override
  String get personaClinician => 'Oncology unit nurse — fictional';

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
  String daysN(String n) {
    return '$n days';
  }

  @override
  String get loading => 'Loading';

  @override
  String get navHome => 'Home';

  @override
  String get navWishes => 'Wishes';

  @override
  String get navSymptoms => 'Symptoms';

  @override
  String get navTreatment => 'Treatment';

  @override
  String get navMore => 'More';

  @override
  String get navToday => 'Today';

  @override
  String get navReport => 'Report';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navGuide => 'Guide';

  @override
  String get navPatients => 'Patients';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navNotes => 'Nursing notes';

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
  String get careTeamNote =>
      'Symptoms and treatment are part of the medical record; the care team already sees them.';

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
  String byRole(String role) {
    return 'by $role';
  }

  @override
  String doneNofM(String done, String total) {
    return '$done of $total done';
  }

  @override
  String plannedOn(String date, String relative) {
    return 'Planned $date ($relative)';
  }

  @override
  String get deathBannerTitle => 'Death verification received (SIMULATED)';

  @override
  String get latestCheckIns => 'Latest check-ins';

  @override
  String get noCheckIns => 'No check-ins yet';

  @override
  String get symptomWarnings => 'Symptom warnings (DEMO)';

  @override
  String get noWarnings7d =>
      'No symptoms met a warning rule in the last 7 days';

  @override
  String get homeCareToday => 'Home care today';

  @override
  String get openList => 'Open list';

  @override
  String get upcomingTreatment => 'Upcoming treatment';

  @override
  String get noPlannedVisits => 'No planned appointments';

  @override
  String get symptomTimeline7d => '7-day symptom timeline';

  @override
  String get caregiverReportTitle => 'Caregiver report';

  @override
  String get caregiverReportBanner =>
      'Your reports are stored separately from the patient\'s and show you as the reporter.';

  @override
  String get caregiverReportSection => 'Symptom report / observations';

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
  String get dailyCare => 'Daily care';

  @override
  String get noTasks => 'No tasks';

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
  String alertsCount(String count) {
    return '$count alerts';
  }

  @override
  String itemsCount(String count) {
    return '$count items';
  }

  @override
  String get rosterTitle => 'Patient roster (DEMO)';

  @override
  String get noPatients => 'No patients';

  @override
  String get lastCheckIn => 'Last check-in';

  @override
  String get symptomReports7d => 'Symptom reports (7 days)';

  @override
  String get lastTreatment => 'Last treatment';

  @override
  String get nextVisit => 'Next visit';

  @override
  String ageYears(String age) {
    return 'age $age';
  }

  @override
  String get clinicWishesNote =>
      'Only care wishes the patient shared with the care team are shown. Funeral wishes, insurance and estate documents stay hidden.';

  @override
  String get pendingReview => 'pending review';

  @override
  String nextFollowUp(String title, String date) {
    return 'Next follow-up: $title $date';
  }

  @override
  String get localTemplateDraft => 'Local template draft — not AI';

  @override
  String missingData(String items) {
    return 'Missing: $items';
  }

  @override
  String sources(String ids) {
    return 'Sources: $ids';
  }

  @override
  String symptomTimelineWithTx(String days) {
    return '$days-day symptoms + treatment';
  }

  @override
  String get hideFullTimeline => 'Hide full treatment timeline';

  @override
  String get showFullTimeline =>
      'Show full treatment timeline (planned vs given)';

  @override
  String get patientDetail => 'Patient detail';

  @override
  String get exportSummary => 'Export summary';

  @override
  String get diagnosis => 'Diagnosis';

  @override
  String get regimen => 'Regimen';

  @override
  String get patientAlerts => 'Alerts for this patient';

  @override
  String get alertInbox => 'Alert inbox';

  @override
  String get noOpenAlerts => 'No open alerts';

  @override
  String get medLabMonitoring => 'Medication & lab monitoring';

  @override
  String get medLabMonitoringSubtitle =>
      'Previously flagged items — read-only, no prescribing';

  @override
  String get visitSummary => 'Pre-visit summary';

  @override
  String get draftNursingNote => 'Draft nursing note';

  @override
  String get alertsDisclaimer =>
      'Alerts come from simple demo rules, not a validated clinical triage system.';

  @override
  String get filterOpen => 'Open';

  @override
  String get filterAll => 'All';

  @override
  String statusChangedTo(String status) {
    return 'Status changed to \"$status\"';
  }

  @override
  String createdAtRule(String date, String rule) {
    return 'Created $date • rule $rule';
  }

  @override
  String reportId(String id) {
    return 'report $id';
  }

  @override
  String ownerId(String id) {
    return 'owner $id';
  }

  @override
  String followUpValue(String note) {
    return 'Follow-up: $note';
  }

  @override
  String get noAlerts => 'No alerts';

  @override
  String get followUp => 'Follow-up note';

  @override
  String get followUpHint =>
      'e.g. called the patient; blood test booked for tomorrow';

  @override
  String get followUpSaved => 'Follow-up saved';

  @override
  String get acknowledge => 'Acknowledge';

  @override
  String get close => 'Close';

  @override
  String get assignedToYou => 'Assigned to you';

  @override
  String get takeOwnership => 'Take ownership';

  @override
  String get viewPatient => 'View patient';

  @override
  String draftFromNReports(String count) {
    return 'Draft from $count reports';
  }

  @override
  String get signConfirmTitle => 'Apply simulated signature?';

  @override
  String get signConfirmBody =>
      'This signature is a simulation only — not EHR attestation, and nothing is sent to the HIS.\nAfter signing the note is locked; add an addendum instead.';

  @override
  String get signSimulated => 'Sign (simulated)';

  @override
  String noteTitle(String id) {
    return 'Note $id';
  }

  @override
  String signedAt(String date) {
    return 'Signed (simulated) $date';
  }

  @override
  String get noteDraftNotice =>
      'This draft only pulls text the patient/caregiver reported. The system never invents exam findings or medication given. Review and complete it yourself.';

  @override
  String get selectReportsForNote =>
      'Select symptom reports to draft from (30 days)';

  @override
  String get noSymptomReports => 'No symptom reports';

  @override
  String get noteDraftCreated => 'Draft note created';

  @override
  String get noNotesForPatient => 'No nursing notes for this patient yet';

  @override
  String get signedDone => 'Simulated signature applied';

  @override
  String get objectiveHint =>
      'Entered by the nurse — the system never generates findings';

  @override
  String get draftSaved2 => 'Draft saved';

  @override
  String get saveDraftShort => 'Save draft';

  @override
  String get signSimulatedButton => 'Sign (simulated)';

  @override
  String get addAddendum => 'Add addendum';

  @override
  String get addendumAdded => 'Addendum added';

  @override
  String get saveAddendum => 'Save addendum';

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
  String get needHelpBody =>
      'A demo alert (DEMO) is now visible to the nursing team in the app, but nobody has reviewed it until a nurse acknowledges it.';

  @override
  String get saving => 'Saving…';

  @override
  String get saveCheckIn => 'Save check-in';

  @override
  String get checkInSaved => 'Check-in saved';

  @override
  String get checkInToday => 'Today\'s check-in';

  @override
  String get extraNoteOptional => 'Additional note (optional)';

  @override
  String get chooseSymptom => 'Please choose a symptom';

  @override
  String get redFlagAlertCreated =>
      'A demo alert was created in the app. No nurse has reviewed it until they acknowledge it, and no emergency call was made.';

  @override
  String reporterValue(String name) {
    return 'Reporter: $name';
  }

  @override
  String occurredAt(String date) {
    return 'Started: $date';
  }

  @override
  String get submitSymptom => 'Submit symptom report';

  @override
  String get symptomSaved => 'Symptom report saved';

  @override
  String get urgentAdvice => 'Urgent advice (DEMO)';

  @override
  String get iObserved => 'I observed it';

  @override
  String get patientToldMe => 'The patient told me';

  @override
  String get measuredTemp => 'Measured temperature (°C)';

  @override
  String get tempRange => 'Enter a number from 30 to 45';

  @override
  String get describeSymptom => 'Describe it in your own words';

  @override
  String get otherSymptomHint =>
      'e.g. mouth sores, trouble swallowing, rash, tingling, bleeding, urinary, mood, memory';

  @override
  String get symptomHint => 'What happened, and how bad is it?';

  @override
  String get describeShort => 'Please describe it briefly';

  @override
  String get severity => 'Severity';

  @override
  String get trend => 'Trend';

  @override
  String get moreDetailsOptional => 'More details (optional)';

  @override
  String get frequency => 'Frequency';

  @override
  String get frequencyHint => 'e.g. 3 times a day';

  @override
  String get dailyImpact => 'Effect on daily activities';

  @override
  String get actionsTaken => 'What have you done so far';

  @override
  String get actionsHint => 'e.g. took a painkiller';

  @override
  String get outcome => 'Result';

  @override
  String get wantCallback => 'I want the care team to contact me';

  @override
  String givenOn(String date) {
    return 'given $date';
  }

  @override
  String plannedDate(String date) {
    return 'planned $date';
  }

  @override
  String severityValue(String value) {
    return 'Severity: $value';
  }

  @override
  String trendValue(String value) {
    return 'Trend: $value';
  }

  @override
  String temperatureValue(String temp) {
    return 'Temperature $temp°C';
  }

  @override
  String get nothingInRange => 'Nothing in this period';

  @override
  String symptomTimelineCount(String count) {
    return 'Symptom timeline ($count)';
  }

  @override
  String get mySymptoms => 'My symptoms';

  @override
  String get reportSymptom => 'Report a symptom';

  @override
  String get chemoDatesShown => 'Treatment dates are shown for comparison';

  @override
  String get reportSymptomText => 'Report a symptom (text)';

  @override
  String get labs => 'Labs';

  @override
  String referenceRange(String range) {
    return 'Reference range $range';
  }

  @override
  String get low => 'Low';

  @override
  String get high => 'High';

  @override
  String symptomValue(String symptom) {
    return 'Symptom: $symptom';
  }

  @override
  String get diffFromPlan => 'Difference from plan';

  @override
  String get stage => 'Stage';

  @override
  String get unknown => 'Unknown';

  @override
  String get treatmentType => 'Treatment type';

  @override
  String get exportHeading =>
      'Treatment and symptom summary — fictional data (DEMO), not for medical use';

  @override
  String generatedAt(String date) {
    return 'Generated $date';
  }

  @override
  String exportPatient(String name, String hn) {
    return 'Patient: $name ($hn)';
  }

  @override
  String exportDiagnosis(String value) {
    return 'Diagnosis: $value';
  }

  @override
  String exportRegimen(String value) {
    return 'Regimen: $value';
  }

  @override
  String get exportTimeline => 'Treatment timeline:';

  @override
  String get exportSymptoms90 => 'Symptoms, last 90 days:';

  @override
  String get nothingForFilter => 'Nothing matches this filter';

  @override
  String get cycle => 'Cycle';

  @override
  String get plannedDateLabel => 'Planned date';

  @override
  String get givenDateLabel => 'Date given';

  @override
  String get dose => 'Dose';

  @override
  String get details => 'Details';

  @override
  String get nearbyLabs => 'Nearby labs (±7 days)';

  @override
  String get nearbySymptoms => 'Nearby reported symptoms (±7 days)';

  @override
  String get readOnlyNoDose =>
      'Read-only. The app never calculates doses or approves treatment.';

  @override
  String get treatmentOverview => 'Treatment overview';

  @override
  String get regimenCycle => 'Regimen / current cycle';

  @override
  String get lastGiven => 'Last given';

  @override
  String get nextPlanned => 'Next (planned)';

  @override
  String get ancTrend => 'ANC trend (Mock FHIR)';

  @override
  String get exportTitle => 'Export summary (text)';

  @override
  String get copiedSummary => 'Summary copied — paste it to share';

  @override
  String get copyToShare => 'Copy to share';

  @override
  String get myTreatment => 'My treatment';

  @override
  String get exportShare => 'Export / share';

  @override
  String get treatmentBanner =>
      'Treatment data is read-only. \"Mock FHIR\" marks simulated hospital-system data.';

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
  String get onb1Point3 => 'Symptom reports and the treatment timeline';

  @override
  String get onb2Eyebrow => 'Guidance, not an emergency room';

  @override
  String get onb2Title => 'The app offers information,\nnot a diagnosis';

  @override
  String get onb2Point1 => 'Emergency: call 1669';

  @override
  String get onb2Point2 =>
      'Fever ≥ 38°C during chemo: contact your care team immediately';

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
  String get onb3Point2 => 'Please do not enter real health data or documents';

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
  String get latestStatus => 'Latest status';

  @override
  String get nextAppointments => 'Next appointments and treatment';

  @override
  String get seeAll => 'See all';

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
  String get questionsForTeam => 'Questions for my care team';

  @override
  String get questionsHowTo =>
      'Type a question in your check-in note (ending with ?) and it will appear here to take to your appointment.';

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
  String get guideAfterChemoTitle =>
      'Looking after yourself after chemotherapy';

  @override
  String get guideAfterChemoCategory => 'After treatment';

  @override
  String get guideAfterChemoBody =>
      'Rest well, wash your hands often and stay away from people with colds. Note your symptoms every day and bring the notes to your next appointment.';

  @override
  String get guideAfterChemoKeywords =>
      'chemo, chemotherapy, after treatment, self-care';

  @override
  String get guideHydrationTitle => 'Drinking enough fluids';

  @override
  String get guideHydrationCategory => 'Daily living';

  @override
  String get guideHydrationBody =>
      'Sip water often through the day and watch the colour of your urine. If diarrhea or vomiting stops you drinking, contact your care team.';

  @override
  String get guideHydrationKeywords =>
      'water, drink, fluids, dehydration, diarrhea, urine';

  @override
  String get guideMouthTitle => 'Mouth care';

  @override
  String get guideMouthCategory => 'Body care';

  @override
  String get guideMouthBody =>
      'Use a soft toothbrush and rinse with mild salt water after meals. Avoid very spicy or very hot food. If pain stops you eating, tell your care team.';

  @override
  String get guideMouthKeywords => 'mouth, mouth sores, ulcer, swallow, teeth';

  @override
  String get guideFatigueTitle => 'Coping with fatigue';

  @override
  String get guideFatigueCategory => 'Symptoms';

  @override
  String get guideFatigueBody =>
      'Split activities into short blocks, rest during the day, move gently as you can, and let family help with heavy housework.';

  @override
  String get guideFatigueKeywords =>
      'tired, fatigue, exhausted, no energy, sleep';

  @override
  String get guideFeverTitle =>
      'Fever and symptoms that need your care team now';

  @override
  String get guideFeverCategory => 'Urgent symptoms';

  @override
  String get guideFeverBody =>
      'A fever of 38°C or higher during chemotherapy means contact your care team immediately. For severe breathing difficulty, chest pain or collapse, call 1669.';

  @override
  String get guideFeverKeywords =>
      'fever, chills, temperature, emergency, breathing, bleeding';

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
  String get nextVisitShort => 'Next visit';
}
