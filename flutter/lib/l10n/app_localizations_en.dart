// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mitr — Plan Ahead with Care';

  @override
  String get languageLabel => 'Language';

  @override
  String get loadFailed => 'Could not load data';

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Retry';

  @override
  String saveFailed(String error) {
    return 'Could not save: $error';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get understood => 'Got it';

  @override
  String get apiTimeout => 'Server did not respond (timeout)';

  @override
  String apiUnreachable(String detail) {
    return 'Could not reach the server: $detail';
  }

  @override
  String get permissionDenied => 'This account cannot see or change this part';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get open => 'Open';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get upload => 'Upload';

  @override
  String get total => 'Total';

  @override
  String openLinkFailed(String url) {
    return 'Could not open the link: $url';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navSettings => 'Settings';

  @override
  String get welcomeEyebrow => 'Welcome';

  @override
  String get welcomeTitle => 'Protect the people you love, in one place';

  @override
  String get welcomeBody =>
      'Insurance, family sharing, claims help and planning ahead, in one place.';

  @override
  String get welcomeWho => 'Who are you?';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get noAccount => 'No account yet?';

  @override
  String get optBuddhist => 'Buddhist';

  @override
  String get optChristian => 'Christian';

  @override
  String get optMuslim => 'Muslim';

  @override
  String get optOther => 'Other';

  @override
  String get optNoReligion => 'No religious ceremony';

  @override
  String get optSpouse => 'Partner';

  @override
  String get optChild => 'Child';

  @override
  String get optSibling => 'Sibling';

  @override
  String get planTitle => 'Your plan';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signUpTitle => 'Sign up to keep your plan';

  @override
  String get signUpIntro =>
      'Use your email and a password, plus a question in case you forget it.';

  @override
  String get signUpSubmit => 'Sign up and keep my plan';

  @override
  String get joinTitle => 'Join as family';

  @override
  String get joinIntro =>
      'Enter the invitation code from the patient, then sign up with your email.';

  @override
  String get joinSubmit => 'Sign up and join';

  @override
  String get inviteCodeTitle => 'Invitation code';

  @override
  String get inviteCodeHelp => 'The patient creates it in Settings > Family.';

  @override
  String get inviteCheck => 'Check code';

  @override
  String inviteExpires(String date) {
    return 'Works until $date';
  }

  @override
  String get inviteExpired => 'This code has expired';

  @override
  String get inviteNewCode => 'New code';

  @override
  String get inviteNewCodeDone =>
      'New code ready. The old one no longer works.';

  @override
  String get fileTypeUnsupported =>
      'Only PDF files and photos (JPG, PNG, HEIC) can be kept here.';

  @override
  String get fileTooLarge => 'This file is too large. Try a smaller copy.';

  @override
  String get storageFull =>
      'Your document space is full. Remove a file to add another.';

  @override
  String get navCircle => 'My Circle';

  @override
  String get navSpace => 'My Space';

  @override
  String get welcomeHowTitle => 'How can Mitr help today?';

  @override
  String get welcomeHowBody =>
      'Pick what fits right now. You can change it any time.';

  @override
  String get sitNeedSupport => 'I need support';

  @override
  String get sitNeedSupportBody =>
      'You\'re receiving care or going through a hard time.';

  @override
  String get sitNeedSupportLead =>
      'People you trust can help with everyday things, and you decide what they see.';

  @override
  String get sitNeedSupportStep1 =>
      'Think of one or two people you\'d like close by.';

  @override
  String get sitNeedSupportStep2 =>
      'Note small things that would help, like a lift or a meal.';

  @override
  String get sitNeedSupportStep3 =>
      'Share only what you\'re comfortable sharing.';

  @override
  String get sitSupporting => 'I\'m here for someone';

  @override
  String get sitSupportingBody => 'You\'re caring for or helping somebody.';

  @override
  String get sitSupportingLead =>
      'People you trust, helping in practical ways.';

  @override
  String get sitSupportingStep1 => 'Ask what would help, rather than guessing.';

  @override
  String get sitSupportingStep2 =>
      'Share tasks with others so no one carries it all.';

  @override
  String get sitSupportingStep3 => 'Look after yourself too.';

  @override
  String get sitPreparing => 'I want to prepare';

  @override
  String get sitPreparingBody => 'Organise wishes, documents and contacts.';

  @override
  String get sitPreparingLead => 'Prepare what matters, at your own pace.';

  @override
  String get sitPreparingStep1 => 'Choose someone to contact in an emergency.';

  @override
  String get sitPreparingStep2 =>
      'Keep one essential document where it can be found.';

  @override
  String get sitPreparingStep3 =>
      'Write down what matters to you about your care.';

  @override
  String get sitBereaved => 'We\'ve lost someone';

  @override
  String get sitBereavedBody => 'Practical help and support after a loss.';

  @override
  String get sitBereavedLead => 'You don\'t have to organise everything alone.';

  @override
  String get sitBereavedStep1 =>
      'Only a few things are urgent. The rest can wait.';

  @override
  String get sitBereavedStep2 => 'Let someone you trust take on a task.';

  @override
  String get sitBereavedStep3 =>
      'Talking to someone can help, when you\'re ready.';

  @override
  String get startFirstSteps => 'First steps';

  @override
  String get startNotSaved =>
      'Nothing here is saved. Once you have an account, only the people you choose see what you add.';

  @override
  String get startSave => 'Create an account to save and share';

  @override
  String get startOtherSituation => 'Something else';

  @override
  String get nextCircle => 'Your Circle';

  @override
  String get nextCircleBody =>
      'See who\'s with you, and invite someone you trust.';

  @override
  String get nextAsk => 'What would help right now?';

  @override
  String get nextAskBody => 'Add a small request that someone can take on.';

  @override
  String get nextPrivacy => 'Who sees what';

  @override
  String get nextPrivacyBody => 'Choose what each person can see.';

  @override
  String get nextHelping => 'People you\'re helping';

  @override
  String get nextHelpingBody => 'See their Circle and what they\'ve asked for.';

  @override
  String get nextGuidance => 'Helpful guidance';

  @override
  String get nextGuidanceBody => 'Simple ways to support someone.';

  @override
  String get nextOwnCircle => 'People who can help you';

  @override
  String get nextOwnCircleBody => 'Caring is easier when it\'s shared.';

  @override
  String get nextContact => 'Add a trusted contact';

  @override
  String get nextContactBody => 'Someone to call if something happens.';

  @override
  String get nextDocument => 'Save an essential document';

  @override
  String get nextDocumentBody => 'Only you can see it until you share it.';

  @override
  String get nextWishes => 'Write down what matters';

  @override
  String get nextWishesBody => 'Your care wishes, at your own pace.';

  @override
  String get nextAttention => 'What needs attention now';

  @override
  String get nextAttentionBody => 'What\'s urgent, and what can wait.';

  @override
  String get nextAskSomeone => 'Ask someone for help';

  @override
  String get nextAskSomeoneBody => 'Let someone you trust take on a task.';

  @override
  String get nextSupport => 'Support for you';

  @override
  String get nextSupportBody => 'Talk to someone, when you\'re ready.';

  @override
  String get homeWhoSees =>
      'What you add is private until you share it with someone.';

  @override
  String get homeChangeSituation => 'Something else brings me here';

  @override
  String get spaceWhoSees => 'Only the people you choose can see this.';

  @override
  String get spaceContacts => 'Trusted people and sharing';

  @override
  String get spaceLater => 'When you\'re ready';

  @override
  String get inviteCodeLabel => 'Invitation code';

  @override
  String inviteJoining(String patient, String relation) {
    return 'You are joining the plan of $patient as their $relation.';
  }

  @override
  String get fieldName => 'Name';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldConfirmPassword => 'Confirm password';

  @override
  String get fieldNewPassword => 'New password';

  @override
  String get fieldRelation => 'Relationship';

  @override
  String get fieldRelationHint => 'e.g. daughter, partner';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get errEmail => 'Enter a valid email';

  @override
  String get errRequired => 'This field is required';

  @override
  String get errPasswordShort => 'At least 8 characters';

  @override
  String get errPasswordMismatch => 'Passwords do not match';

  @override
  String get authEmailTaken =>
      'This email already has an account. Try signing in.';

  @override
  String get authWrongCredentials => 'Wrong email or password';

  @override
  String get authUnknownEmail => 'No account for this email';

  @override
  String get authInvalidInvite =>
      'This invitation code is wrong or already used';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotTitle => 'Reset password';

  @override
  String get forgotIntro => 'Enter the email you signed up with.';

  @override
  String get resetSubmit => 'Set new password';

  @override
  String get resetDone => 'Password changed. You can sign in now.';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homePlanEyebrow => 'Current plan';

  @override
  String get homeSeePlan => 'See the whole plan';

  @override
  String get homeTodoTitle => 'Still to do';

  @override
  String homeTodoCount(String count) {
    return '$count left';
  }

  @override
  String get homeAllDone =>
      'Everything is done\nCome back to review your plan any time.';

  @override
  String get noPlan => 'No plan yet\nAnswer the questions to make one.';

  @override
  String planProgress(String done, String total) {
    return '$done/$total done';
  }

  @override
  String planRenewOn(String date) {
    return 'Review again $date';
  }

  @override
  String get renewTitle => 'Time to review your plan';

  @override
  String renewBody(String date) {
    return 'You made this plan on $date. A lot can change in 5 years; answer the questions again.';
  }

  @override
  String get renewStart => 'Review my plan';

  @override
  String get renewCardTitle => 'Reviewed every 5 years';

  @override
  String renewCardBody(String created, String renew) {
    return 'Made $created • next review $renew';
  }

  @override
  String get renewSave => 'Use this new plan';

  @override
  String get renewSaved => 'New plan saved';

  @override
  String get serviceLawyer => 'Lawyer for your will';

  @override
  String get serviceCleaning => 'Cleaning and belongings';

  @override
  String get serviceOrganize => 'Organize everything';

  @override
  String get serviceConfirmBody =>
      'Our team will call you within 1 business day to talk through details and costs.';

  @override
  String get serviceConfirm => 'Ask the team to call';

  @override
  String get serviceSent => 'Request sent; the team will call you';

  @override
  String get livingWillTitle => 'Living Will';

  @override
  String get lwWhatTitle => 'What is a Living Will?';

  @override
  String get lwWhatBody =>
      'Your written wish to refuse treatment that only prolongs dying (National Health Act 2007, section 12).';

  @override
  String get lwPoint1 => 'Age 18 or over, of sound mind.';

  @override
  String get lwPoint2 => 'Choose what you refuse, such as a breathing tube.';

  @override
  String get lwPoint3 => 'Comfort care continues.';

  @override
  String get lwPoint4 => 'Change it any time.';

  @override
  String get lwNotLastWill => 'It is about medical care, not property.';

  @override
  String get lwMakeTitle => 'Make an e-Living Will online';

  @override
  String get lwMakeBody => 'The official NHCO service. Sign in with ThaiID.';

  @override
  String get lwOpen => 'Open Thai e-Living Will';

  @override
  String get lwTellTitle => 'Tell the person responsible for you';

  @override
  String get lwTellBody => 'Our team can then help with:';

  @override
  String get lwTellFuneral => 'The funeral you chose';

  @override
  String get lwTellWill => 'Your will and the lawyer';

  @override
  String get lwTellOrganize => 'Your house and belongings';

  @override
  String get teamPhoneLabel => 'Phone';

  @override
  String get teamLineLabel => 'LINE';

  @override
  String get lwMarkDone => 'I have made my e-Living Will';

  @override
  String get lwMarkDoneNote =>
      'Mitr takes your word for it and does not check.';

  @override
  String get lwStatusTitle => 'Where it stands';

  @override
  String lwOpenedOn(String date) {
    return 'You went to the official site on $date. Mitr cannot see what you did there.';
  }

  @override
  String get lwReported =>
      'You told us you have made it. Mitr has not checked the official record, so this does not show that it is valid.';

  @override
  String get lwTellSomeone =>
      'If you want, tell someone you trust that you have made it and how to find it.';

  @override
  String get lwNotAdvice =>
      'Mitr gives general information, not medical or legal advice.';

  @override
  String get funeralTitle => 'Funeral';

  @override
  String get funeralArea => 'Area for the funeral';

  @override
  String funeralReplaceNote(String km) {
    return 'If a shop you pick is more than $km km from the area, we will replace it with a nearby partner at a similar price.';
  }

  @override
  String get kindTemple => 'Temple / place of worship';

  @override
  String get kindCoffin => 'Coffin and body care';

  @override
  String get kindFlower => 'Flowers';

  @override
  String get kindFood => 'Food';

  @override
  String vendorWhere(String area, String km) {
    return '$area • $km km';
  }

  @override
  String get mayBeReplaced => 'May be replaced';

  @override
  String get funeralSummary => 'Cost summary';

  @override
  String get funeralPickAll => 'Pick one in each of the 4 groups to pay';

  @override
  String get funeralPickNow => 'Choose the services';

  @override
  String get funeralGoPay => 'Go to payment';

  @override
  String get funeralSaved => 'Choices saved';

  @override
  String get funeralPaidTitle => 'Paid';

  @override
  String funeralPaidBody(String date, String method) {
    return 'Paid $date by $method';
  }

  @override
  String get funeralPaidChange => 'To change anything, contact our team.';

  @override
  String get paymentRef => 'Reference';

  @override
  String get payTitle => 'Payment';

  @override
  String get payMethod => 'Payment method';

  @override
  String get payVia2c2p => 'Processed by 2C2P';

  @override
  String get payCard => 'Credit / debit card';

  @override
  String get payPromptPay => 'PromptPay';

  @override
  String get payCardBody =>
      'Enter your card on 2C2P\'s secure page; the app never sees the card number.';

  @override
  String get payPromptPayBody => 'Scan the QR with any banking app.';

  @override
  String payAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get payScanTitle => 'Scan to pay';

  @override
  String get payScanBody => 'Open your banking app and scan the PromptPay QR.';

  @override
  String get payCardTitle => 'Pay by card';

  @override
  String get payCardPending =>
      'Finish on the 2C2P page, then come back and check.';

  @override
  String get payCheck => 'Check payment';

  @override
  String get payReopen => 'Reopen 2C2P page';

  @override
  String get payOtherMethod => 'Use another method';

  @override
  String get payNotYet => 'Payment not received yet';

  @override
  String get backToPlan => 'Back to plan';

  @override
  String get documentsTitle => 'Documents and messages';

  @override
  String get filesTitle => 'Files';

  @override
  String get filesEmpty => 'No files yet\nTap Upload to add one.';

  @override
  String fileUploaded(String name) {
    return 'Uploaded $name';
  }

  @override
  String get deleteFileTitle => 'Delete this file?';

  @override
  String get messagesTitle => 'Messages to loved ones';

  @override
  String get messagesEmpty => 'No messages yet\nWrite to someone.';

  @override
  String get messageNew => 'Write a message';

  @override
  String get messageEdit => 'Edit message';

  @override
  String messageTo(String recipients) {
    return 'To $recipients';
  }

  @override
  String get messageRecipients => 'To';

  @override
  String get messageRecipientsHint => 'e.g. my children, Malee';

  @override
  String get messageBody => 'Message';

  @override
  String get messageSaved => 'Message saved';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutBody => 'Your plan stays saved. Sign in again any time.';

  @override
  String familyOf(String name) {
    return 'Family of $name';
  }

  @override
  String get familiesTitle => 'Family';

  @override
  String get manageFamily => 'Manage family';

  @override
  String get familyAdd => 'Add a family member';

  @override
  String get familyInvite => 'Create invitation code';

  @override
  String get familyEmpty => 'No one yet\nAdd someone you trust.';

  @override
  String familyCodeTitle(String name) {
    return 'Invitation code for $name';
  }

  @override
  String get familyCodeBody =>
      'Send them this code and ask them to choose \"Family member\" when they open the app.';

  @override
  String get familyJoined => 'Joined';

  @override
  String get familyPending => 'Waiting';

  @override
  String familyHomeTitle(String name) {
    return 'Plan of $name';
  }

  @override
  String get familyPlace => 'Funeral venue';

  @override
  String get familyCompany => 'Company caring for the body';

  @override
  String get familyNotChosen => 'Not chosen yet';

  @override
  String get familyArea => 'Area';

  @override
  String get familyPhone => 'Phone';

  @override
  String get familyPaid => 'The patient has already paid.';

  @override
  String get familyNotPaid => 'Not paid yet.';

  @override
  String get passingTitle => 'Tell our team the patient has passed away';

  @override
  String get passingBody => 'The team calls to confirm before anything starts.';

  @override
  String get passingNotify => 'Tell the team';

  @override
  String get passingConfirmTitle => 'Confirm';

  @override
  String get passingConfirmBody =>
      'Our team will call you to confirm and begin.';

  @override
  String get passingSent => 'Team notified';

  @override
  String get brandName => 'Mitr';

  @override
  String get titleJoin => 'Join';

  @override
  String get titleForgot => 'Password';

  @override
  String get chatTitle => 'Mitr';

  @override
  String get chatTypeHint => 'Type a message…';

  @override
  String get chatSend => 'Send';

  @override
  String get chatNote =>
      'Mitr gives general information, not medical or legal advice. Talk to your doctor before deciding about treatment.';

  @override
  String get chatStartOver => 'Start over';

  @override
  String get chatStartOverBody =>
      'Clear this conversation and start again. A plan you already saved stays.';

  @override
  String get chatAfterSignUp => 'Available after you sign up';

  @override
  String get homeTalkTitle => 'Talk to Mitr';

  @override
  String get homeTalkButton => 'Start talking';

  @override
  String get chatMic => 'Speak';

  @override
  String get chatMicStop => 'Stop listening';

  @override
  String get chatListening => 'Listening… go ahead';

  @override
  String get chatSpeakOn => 'Read replies aloud';

  @override
  String get chatSpeakOff => 'Stop reading aloud';

  @override
  String get chatVoiceUnavailable =>
      'Voice isn\'t available on this device, or the microphone isn\'t allowed. You can type instead.';

  @override
  String get optParent => 'Parent';

  @override
  String get therapyTitle => 'Support for loved ones';

  @override
  String get therapyNone =>
      'No sessions yet\nFind a therapist for someone you love below.';

  @override
  String get therapyFind => 'Find a therapist';

  @override
  String get therapyForWho => 'Who it is for';

  @override
  String get fieldAge => 'Age (years)';

  @override
  String get errAge => 'Enter an age from 1 to 110';

  @override
  String get fieldHospital => 'Your hospital';

  @override
  String get fieldDistance => 'Within this distance of the hospital';

  @override
  String kmValue(String km) {
    return '$km km';
  }

  @override
  String get fieldLanguage => 'Language';

  @override
  String get langThai => 'Thai';

  @override
  String get langEnglish => 'English';

  @override
  String get griefFocus => 'Specialises in grief';

  @override
  String get therapySearch => 'Search';

  @override
  String therapyResults(String count) {
    return '$count matching therapists';
  }

  @override
  String get therapyNoResults =>
      'No therapist in this range\nTry a longer distance or another language.';

  @override
  String licenseLabel(String no) {
    return 'Licence $no';
  }

  @override
  String perSession(String price) {
    return '$price / session';
  }

  @override
  String get specChild => 'Children (up to 12)';

  @override
  String get specTeen => 'Teenagers';

  @override
  String get specAdult => 'Adults';

  @override
  String get specElderly => 'Older adults';

  @override
  String get specGrief => 'Grief';

  @override
  String get specFamily => 'Family';

  @override
  String get therapyBookTitle => 'Book sessions';

  @override
  String get therapySessions => 'Sessions';

  @override
  String sessionsCount(String n) {
    return '$n sessions';
  }

  @override
  String get therapyWhen => 'When to start';

  @override
  String get modeNow => 'Book dates now';

  @override
  String get modeNowBody => 'First session on the date you pick, then weekly.';

  @override
  String get modeAfter => 'Start after I pass away';

  @override
  String modeAfterBody(String name) {
    return 'Arranged ahead. When your family tells our team, the therapist contacts $name for the first session.';
  }

  @override
  String get firstSession => 'First session';

  @override
  String get pickDate => 'Pick the first date';

  @override
  String get therapySummary => 'Session summary';

  @override
  String get therapistLabel => 'Therapist';

  @override
  String get therapyStatusDraft => 'Not confirmed';

  @override
  String get therapyStatusScheduled => 'Booked';

  @override
  String get therapyStatusWaiting => 'Starts after passing';

  @override
  String get therapyStatusActive => 'Started';

  @override
  String therapyFor(String name, String relation, String therapist) {
    return '$name ($relation) with $therapist';
  }

  @override
  String therapyDates(String dates) {
    return 'Sessions: $dates';
  }

  @override
  String therapyWaitingBody(String name) {
    return 'When your family tells our team, the therapist will contact $name.';
  }

  @override
  String get therapyPaid => 'See all bookings';

  @override
  String get familyTherapyTitle => 'Support the patient arranged';

  @override
  String get funeralPrefsTitle => 'The farewell you want';

  @override
  String get prefReligion => 'Faith / ceremony';

  @override
  String get prefTheme => 'Feel of the day';

  @override
  String get themeTraditional => 'Traditional';

  @override
  String get themeSimple => 'Simple';

  @override
  String get themeCelebration => 'Celebration of life';

  @override
  String get prefSong => 'A song to play';

  @override
  String get prefSongHint => 'e.g. Lao Duang Duean';

  @override
  String get prefFood => 'Food for guests';

  @override
  String get foodThai => 'Thai';

  @override
  String get foodHalal => 'Halal';

  @override
  String get foodVegetarian => 'Vegetarian';

  @override
  String get prefFlowers => 'Flowers';

  @override
  String get flowersWhite => 'White';

  @override
  String get flowersColourful => 'Colourful';

  @override
  String get prefCoffin => 'Coffin';

  @override
  String get coffinSimple => 'Plain';

  @override
  String get coffinCarved => 'Carved';

  @override
  String get prefHospital => 'Hospital to collect from';

  @override
  String get prefBudget => 'Budget';

  @override
  String get budgetLow => 'Low cost';

  @override
  String get budgetStandard => 'Standard';

  @override
  String get budgetPremium => 'Premium';

  @override
  String get prefBudgetLowNote =>
      'Mitr puts together the lowest-cost package that fits; you can still change any item.';

  @override
  String get prefsSave => 'Find matching shops';

  @override
  String get prefsEdit => 'Edit';

  @override
  String get packageTitle => 'Low-cost package';

  @override
  String packageBody(String total) {
    return 'The lowest-priced shops near you that fit, $total in total.';
  }

  @override
  String get packageUse => 'Use this package';

  @override
  String get bestFitFirst => 'Best fit first';

  @override
  String get fitsYou => 'Fits you';

  @override
  String get titleTherapy => 'Support';

  @override
  String ratingReviews(String rating, String count) {
    return '$rating ($count reviews)';
  }

  @override
  String yearsExp(String n) {
    return '$n yrs experience';
  }

  @override
  String sessionsDone(String n) {
    return '$n sessions given';
  }

  @override
  String get aboutTherapist => 'About';

  @override
  String get currentWork => 'Current work and experience';

  @override
  String currentWorkLine(String work, String years) {
    return '$work · $years years of experience';
  }

  @override
  String get education => 'Education';

  @override
  String get approaches => 'Specialties and approach';

  @override
  String get availability => 'When and where';

  @override
  String get callClinic => 'Call the clinic';

  @override
  String get openMap => 'Open map';

  @override
  String get reviewsTitle => 'What families said';

  @override
  String get therapyWhoFirst => 'Tell us who it is for first';

  @override
  String get reviewConfirm => 'Review and confirm';

  @override
  String get confirmTitle => 'Confirm';

  @override
  String get confirmBody =>
      'Our team will call you within 1 business day to arrange payment. Nothing is charged in the app.';

  @override
  String get confirmButton => 'Confirm';

  @override
  String get confirmDone => 'Confirmed. Our team will call you.';

  @override
  String get confirmedTitle => 'Confirmed';

  @override
  String confirmedBody(String date) {
    return 'Confirmed $date. Our team will call you about payment.';
  }

  @override
  String get familyConfirmed => 'The patient has arranged this with our team.';

  @override
  String get careTitle => 'Family Command Center';

  @override
  String get careFamily => 'Family';

  @override
  String get careNoCoordinator =>
      'No coordinator yet. Choose one person to lead the family\'s work.';

  @override
  String careCoordinator(String name) {
    return 'Coordinator: $name';
  }

  @override
  String careMembers(String joined, String total) {
    return '$joined of $total joined';
  }

  @override
  String careTasksOpen(String count) {
    return '$count open';
  }

  @override
  String get tasksTitle => 'Family tasks';

  @override
  String get tasksOpen => 'Open';

  @override
  String get tasksMine => 'Mine';

  @override
  String get tasksDone => 'Done';

  @override
  String get tasksEmpty => 'Nothing here';

  @override
  String get taskAdd => 'Add task';

  @override
  String get taskEdit => 'Edit task';

  @override
  String get taskTitleLabel => 'What needs doing';

  @override
  String get taskDetailLabel => 'Details (optional)';

  @override
  String get taskAssignee => 'Who does it';

  @override
  String get taskUnassigned => 'Nobody yet';

  @override
  String get taskPatient => 'Me';

  @override
  String get taskPickDue => 'Set a due date';

  @override
  String taskDue(String date) {
    return 'Due $date';
  }

  @override
  String taskDoneBy(String name) {
    return 'Done by $name';
  }

  @override
  String get taskTake => 'Take it';

  @override
  String get taskTaken => 'It\'s yours';

  @override
  String taskHelpers(int taken, int needed) {
    return '$taken of $needed helping';
  }

  @override
  String get taskJoin => 'I can help';

  @override
  String get taskHelpersNeeded => 'People needed';

  @override
  String get taskHelpersSignUp => 'Each person takes one place themselves.';

  @override
  String get helpTransport => 'A ride';

  @override
  String get helpMeals => 'Meals';

  @override
  String get helpErrands => 'Errands';

  @override
  String get helpVisiting => 'A visit';

  @override
  String get helpPaperwork => 'Paperwork';

  @override
  String get taskKind => 'What kind of help';

  @override
  String get taskPlaceLabel => 'Where (optional)';

  @override
  String get taskPlaceHidden => 'Place shared once someone takes it on';

  @override
  String get taskWhoSees =>
      'Everyone in this circle who can see tasks will see this request. Only the person who takes it on, and whoever runs the circle, sees the place.';

  @override
  String get taskGiveBack => 'Give back';

  @override
  String get taskGivenBack => 'Given back, so someone else can take it';

  @override
  String get checklistTitle => 'After-loss checklist';

  @override
  String get checklistBody =>
      'Death registration, insurance, banks and accounts. Added once the passing is verified.';

  @override
  String get checklistAdd => 'Add the checklist';

  @override
  String get checklistAdded => 'Checklist added';

  @override
  String get activityTitle => 'Activity';

  @override
  String get activityEmpty => 'Nothing yet';

  @override
  String actTaskAdded(String title) {
    return 'Added a task: $title';
  }

  @override
  String actTaskClaimed(String title) {
    return 'Took on: $title';
  }

  @override
  String actTaskReleased(String title) {
    return 'Handed back: $title';
  }

  @override
  String actTaskCancelled(String title) {
    return 'Cancelled: $title';
  }

  @override
  String get changedMeanwhile =>
      'Someone else got to this first. The list is up to date now.';

  @override
  String actTaskDone(String title) {
    return 'Finished: $title';
  }

  @override
  String actTaskReopened(String title) {
    return 'Reopened: $title';
  }

  @override
  String actTaskChanged(String title) {
    return 'Time or place changed: $title';
  }

  @override
  String get actChecklist => 'Added the after-loss checklist';

  @override
  String actInvited(String name) {
    return 'Invited $name';
  }

  @override
  String actCoordinator(String name) {
    return 'Made $name the coordinator';
  }

  @override
  String get actPassingReported => 'Told the Mitr team about the passing';

  @override
  String get actPassingVerified => 'The Mitr team verified the passing';

  @override
  String get actPassingCleared => 'The Mitr team cleared the report';

  @override
  String actFileAdded(String name) {
    return 'Added a document: $name';
  }

  @override
  String actVaultAdded(String title) {
    return 'Added to LifeVault: $title';
  }

  @override
  String get actWishes => 'The patient approved their wishes';

  @override
  String get actMemorial => 'Published the memorial page';

  @override
  String get actPartnerAccepted => 'A provider accepted';

  @override
  String get actPartnerDeclined =>
      'A provider declined; the team is finding another';

  @override
  String get actCaseStep => 'The Mitr team updated the progress';

  @override
  String get actRequest => 'Sent a request to the Mitr team';

  @override
  String get vaultTitle => 'LifeVault';

  @override
  String get filesNotYet => 'Nothing is open to you yet';

  @override
  String get fileShare => 'Who can open this';

  @override
  String get audiencePrivate => 'Only me';

  @override
  String get audienceSelected => 'People I choose';

  @override
  String get audienceCircle => 'Everyone with document access';

  @override
  String audienceCount(int count) {
    return 'Shared with $count';
  }

  @override
  String get fileShareImpactNone => 'Only you can open it.';

  @override
  String fileShareImpactPeople(String names) {
    return '$names will be able to open it.';
  }

  @override
  String get fileShareImpactLater =>
      'They can open it once the passing is verified.';

  @override
  String fileShareImpactLoses(String names) {
    return '$names will no longer be able to open it.';
  }

  @override
  String get fileShareNoMembers => 'Nobody has joined your circle yet.';

  @override
  String get fileStartsPrivate =>
      'New files are private. You choose who can open each one.';

  @override
  String fileShared(String name) {
    return 'Saved who can open $name';
  }

  @override
  String get fileCategory => 'Kind of document';

  @override
  String get download => 'Download';

  @override
  String get catIdentity => 'ID and registration';

  @override
  String get catInsurance => 'Insurance';

  @override
  String get catProperty => 'Property';

  @override
  String get catBank => 'Bank';

  @override
  String get catMedical => 'Medical';

  @override
  String get catOther => 'Other';

  @override
  String get kindVehicle => 'Vehicle';

  @override
  String get kindInvestment => 'Investment';

  @override
  String get kindDigital => 'Online account';

  @override
  String get releaseLabel => 'Family can open it';

  @override
  String get releaseNow => 'From now';

  @override
  String get releaseAfter => 'After the passing is verified';

  @override
  String get itemsTitle => 'Policies, accounts and assets';

  @override
  String get itemsEmpty => 'Nothing listed yet';

  @override
  String get itemNew => 'Add an entry';

  @override
  String get itemEdit => 'Edit entry';

  @override
  String get itemKind => 'Kind';

  @override
  String get itemTitle => 'Name';

  @override
  String get itemTitleHint => 'e.g. Life insurance, savings account';

  @override
  String get itemProvider => 'Company or bank';

  @override
  String get itemReference => 'Policy or account number';

  @override
  String get itemReferenceHelp =>
      'Stored encrypted. Never enter passwords or PINs.';

  @override
  String get itemInstructions => 'What your family should do';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get saved => 'Saved';

  @override
  String get messageDeliverTo => 'Deliver to';

  @override
  String get messageNoFamily =>
      'Invite family first, then choose who receives it.';

  @override
  String get messageAfterPassing => 'Deliver after the passing is verified';

  @override
  String get messageOnADate => 'Deliver on a date';

  @override
  String messageOnDate(String date) {
    return 'Deliver on $date';
  }

  @override
  String get messageDateNote => 'Never before the passing is verified';

  @override
  String get messageNotDelivered => 'No family recipient chosen yet';

  @override
  String get wishesTitle => 'My wishes';

  @override
  String get wishesDraft => 'Draft from my conversation';

  @override
  String get wishesDrafting => 'Drafting…';

  @override
  String get wishesFromAi =>
      'Drafted by AI from your words. Check it before approving.';

  @override
  String get wishesFromPlan => 'Drafted from your plan answers';

  @override
  String get wishesLineHint => 'One wish per line';

  @override
  String get wishesApprove => 'Approve my wishes';

  @override
  String get wishesApproved => 'Approved; family with access will see it';

  @override
  String wishesApprovedOn(String date) {
    return 'Approved $date';
  }

  @override
  String get wishesNone => 'The patient has not approved their wishes yet';

  @override
  String get wishCare => 'Care and treatment';

  @override
  String get wishFuneral => 'The funeral';

  @override
  String get wishPeople => 'People I care about';

  @override
  String get wishPractical => 'Practical matters';

  @override
  String get wishMessages => 'Things I want to say';

  @override
  String get memorialTitle => 'Remembrance';

  @override
  String get memorialPage => 'Memorial page';

  @override
  String get memorialName => 'Name shown';

  @override
  String get memorialStory => 'Their story';

  @override
  String get memorialPublish => 'Share with a link';

  @override
  String get memorialUnpublish => 'Stop sharing';

  @override
  String get memorialPublished => 'Shared';

  @override
  String get memorialPublic => 'Shared';

  @override
  String get memorialPrivate => 'Private';

  @override
  String get memorialPublishLater =>
      'Can be shared after the passing is verified';

  @override
  String get memoriesTitle => 'Memories';

  @override
  String get memoriesEmpty => 'Nobody has written yet';

  @override
  String get memoryHint => 'Share a memory';

  @override
  String get memoryAdd => 'Add memory';

  @override
  String get forYouTitle => 'Messages for you';

  @override
  String get forYouEmpty => 'No messages yet';

  @override
  String get forYouFrom => 'A message left for you';

  @override
  String get familyNoTasks => 'Nothing waiting for you';

  @override
  String familyMyTasks(String count) {
    return '$count waiting for you';
  }

  @override
  String get caseReportedTitle => 'The Mitr team is checking';

  @override
  String get caseReportedBody =>
      'The team will call the coordinator to confirm first.';

  @override
  String get caseTitle => 'After the passing';

  @override
  String caseProgress(String done, String total) {
    return '$done of $total steps done';
  }

  @override
  String get stepVerified => 'The team verified the passing';

  @override
  String get stepTransport => 'The body has been collected';

  @override
  String get stepVenue => 'Venue and dates confirmed';

  @override
  String get stepServices => 'All providers confirmed';

  @override
  String get stepPaperwork => 'Paperwork guided';

  @override
  String get stepClosed => 'Completed';

  @override
  String get passingNote => 'Note to the team (optional)';

  @override
  String get passingUrgent => 'Needs urgent help';

  @override
  String get passingUrgentBody =>
      'For example, the body must be collected today';

  @override
  String get griefTitle => 'Would you like someone to talk to?';

  @override
  String get griefBody => 'We can find a therapist or support group.';

  @override
  String get griefAsk => 'Ask the team to call';

  @override
  String get griefSent => 'Sent; the team will call';

  @override
  String get conciergeTitle => 'Care concierge';

  @override
  String get coordinatorRole => 'Coordinator';

  @override
  String get coordinatorRoleBody =>
      'Sees everything and takes the team\'s calls. One per family.';

  @override
  String get accessEdit => 'Access';

  @override
  String accessTitle(String name) {
    return 'What $name can see';
  }

  @override
  String get accessPick => 'Choose what to share';

  @override
  String get accessEverything => 'Sees everything (coordinator)';

  @override
  String get accessNothing => 'Nothing shared yet';

  @override
  String accessSome(String list) {
    return 'Sees: $list';
  }

  @override
  String get sharePlan => 'Plan and wishes';

  @override
  String get shareDocuments => 'Documents';

  @override
  String get shareVault => 'Policies and accounts';

  @override
  String get shareFuneral => 'Funeral';

  @override
  String get shareTherapy => 'Therapy';

  @override
  String get shareTasks => 'Family tasks';

  @override
  String get shareLegacy => 'Messages and remembrance';

  @override
  String get fieldOrgCode => 'Organisation code (optional)';

  @override
  String get fieldOrgCodeHelp =>
      'If your insurer, hospital or employer gave you one';

  @override
  String get authWrongCode => 'That code is not right';

  @override
  String get authCodeExpired =>
      'The code expired or was used; ask for a new one';

  @override
  String get consentRequired => 'Please agree to the terms and privacy policy';

  @override
  String get consentTerms => 'I agree to the terms of use and privacy policy';

  @override
  String get consentTermsBody =>
      'Mitr keeps only what it needs, encrypted, and never sells your data';

  @override
  String get consentMarketing => 'Send me news from Mitr (optional)';

  @override
  String get errCode => 'Enter the 6-digit code';

  @override
  String get fieldCode => 'Code from the email';

  @override
  String get forgotCodeIntro =>
      'If this email has an account, we sent a 6-digit code. It works for 10 minutes.';

  @override
  String get sendCode => 'Send code';

  @override
  String get privacyTitle => 'Privacy and account';

  @override
  String get privacySubtitle => 'Consents, your data, and signed-in devices';

  @override
  String get verifyPending => 'Email not verified yet';

  @override
  String get consentsTitle => 'Consents';

  @override
  String get consentRequiredNote => 'Required';

  @override
  String get consentOptionalNote => 'Optional';

  @override
  String get consentKindTerms => 'Terms of use';

  @override
  String get consentKindPrivacy => 'Privacy policy';

  @override
  String get consentKindMarketing => 'News from Mitr';

  @override
  String get consentKindPartners =>
      'Share my contact details with partners when I ask';

  @override
  String get yourDataTitle => 'Your data';

  @override
  String get exportData => 'Download my data';

  @override
  String get sessionsTitle => 'Signed-in devices';

  @override
  String get signOutEverywhere => 'Sign out everywhere';

  @override
  String get signOutEverywhereBody =>
      'You will need to sign in again on every device.';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountBody => 'Deletes everything, for good.';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountConfirm =>
      'This cannot be undone. Enter your password to confirm.';

  @override
  String get verifyTitle => 'Verify your email';

  @override
  String verifyBody(String email) {
    return 'We sent a 6-digit code to $email';
  }

  @override
  String get verifySubmit => 'Verify';

  @override
  String get verifyDone => 'Email verified';

  @override
  String get resendCode => 'Send a new code';

  @override
  String get codeSent => 'Code sent';

  @override
  String get consentGateBody =>
      'Before going on, please read and agree to Mitr\'s terms of use and privacy policy.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get notificationsEmpty => 'No notifications yet';

  @override
  String get navProfile => 'Profile';

  @override
  String get switchToIndividual => 'My view';

  @override
  String get switchToFamily => 'Family view';

  @override
  String get navProtection => 'Protection';

  @override
  String get navMarket => 'Insurance';

  @override
  String get navLifePlanning => 'Planning';

  @override
  String get navSupport => 'Support';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navMembers => 'Members';

  @override
  String get navFamilyInsurance => 'Insurance';

  @override
  String get navPlanning => 'Planning';

  @override
  String get supportEmotional => 'Emotional support';

  @override
  String get supportAfterLoss => 'After-loss assistance';

  @override
  String get supportClaims => 'Insurance claims';

  @override
  String get supportPerson => 'Talk to the Mitr team';

  @override
  String get supportPersonBody => 'A real person helps coordinate';

  @override
  String get supportAsk => 'Ask the team to call';

  @override
  String get supportAsked => 'Sent; the team will call';

  @override
  String get crisisTitle => 'Need urgent help';

  @override
  String get crisisMental => 'Mental health hotline';

  @override
  String get crisisEmergency => 'Medical emergency';

  @override
  String get familyMine => 'My family';

  @override
  String get goalTitle => 'Get started';

  @override
  String get goalQuestion => 'What would you like to do first?';

  @override
  String get goalMyself => 'Protect myself';

  @override
  String get goalMyselfBody =>
      'Record your insurance, beneficiaries and renewals';

  @override
  String get goalLoved => 'Protect my loved ones';

  @override
  String get goalLovedBody => 'Invite your family and share what matters';

  @override
  String get goalOrganise => 'Organise existing insurance';

  @override
  String get goalOrganiseBody =>
      'All policies in one place, with renewal dates';

  @override
  String get goalFuture => 'Prepare my future';

  @override
  String get goalFutureBody => 'Living Will, wishes, important documents';

  @override
  String get goalSupport => 'Get family support';

  @override
  String get goalSupportBody => 'Emotional support, after-loss help, claims';

  @override
  String get insLife => 'Life insurance';

  @override
  String get insHealth => 'Health insurance';

  @override
  String get insCritical => 'Critical illness insurance';

  @override
  String get insAccident => 'Personal accident insurance';

  @override
  String get marketDisclaimer =>
      'Mitr explains and coordinates; a licensed insurer decides on and issues any policy.';

  @override
  String get policiesEmpty => 'No policies yet';

  @override
  String get welcomeIndividual => 'For myself';

  @override
  String get welcomeIndividualBody =>
      'Your insurance, beneficiaries and plans for the future';

  @override
  String get welcomeFamilyStart => 'For my family';

  @override
  String get welcomeFamilyStartBody =>
      'Look after the people you love, together';

  @override
  String get welcomeHaveCode => 'I have an invitation code';

  @override
  String get prepareFuture => 'Prepare my future';

  @override
  String get lpTherapy => 'Support for loved ones';

  @override
  String get exploreTitle => 'Look around first';

  @override
  String get exploreBody =>
      'How each kind of insurance protects a family. Sign up when you are ready.';

  @override
  String get insOther => 'Other insurance';

  @override
  String get freqMonthly => 'Monthly';

  @override
  String get freqQuarterly => 'Quarterly';

  @override
  String get freqYearly => 'Yearly';

  @override
  String get freqSingle => 'Single premium';

  @override
  String get policiesEmptyOwn =>
      'No policies yet. Add your first to see all your cover in one place.';

  @override
  String get protectionSummary => 'Your cover';

  @override
  String get totalCoverage => 'Total cover';

  @override
  String get yearlyPremium => 'Premium per year';

  @override
  String get nextRenewal => 'Next renewal';

  @override
  String renewsOn(String date) {
    return 'Renews $date';
  }

  @override
  String get policyAdd => 'Add a policy';

  @override
  String get policyTitle => 'Policy';

  @override
  String get policySaved => 'Policy saved';

  @override
  String get policyDelete => 'Delete policy';

  @override
  String get policyDeleteBody =>
      'Removes this policy from Mitr. The policy itself is not cancelled.';

  @override
  String get policyMissing => 'This policy was not found';

  @override
  String get policyKind => 'Type';

  @override
  String get policyInsurer => 'Insurer';

  @override
  String get policyInsurerOther => 'Another insurer';

  @override
  String get policyInsurerName => 'Insurer name';

  @override
  String claimContact(String phone, String email) {
    return 'Claims: $phone · $email';
  }

  @override
  String get policyProduct => 'Plan name';

  @override
  String get policyNumber => 'Policy number';

  @override
  String get policyInsured => 'Insured person';

  @override
  String get policyCoverage => 'Cover (baht)';

  @override
  String get policyPremium => 'Premium (baht)';

  @override
  String get policyFrequency => 'Paid';

  @override
  String get policyRenewsPick => 'Pick the renewal date';

  @override
  String get beneficiariesTitle => 'Beneficiaries';

  @override
  String get beneficiaryAdd => 'Add a beneficiary';

  @override
  String get sharesOver100 => 'Shares add up to more than 100%';

  @override
  String get policyClaimInstructions => 'How the family claims';

  @override
  String get policyNotes => 'Notes';

  @override
  String get errNumber => 'Enter a number';

  @override
  String get relationLabel => 'Relationship';

  @override
  String get lwMade => 'Made';

  @override
  String get lwToDo => 'Not made yet';

  @override
  String get lwNotStarted => 'Not started';

  @override
  String get policiesRecorded => 'Policies recorded';

  @override
  String get lifeCover => 'Life cover';

  @override
  String get beneficiariesRecorded => 'With beneficiaries';

  @override
  String get nextStepsTitle => 'Next steps';

  @override
  String get sharePolicies => 'Insurance policies';

  @override
  String get sharesBackNothing => 'Shares nothing with you yet';

  @override
  String sharesBackSome(String items) {
    return 'Shares with you: $items';
  }

  @override
  String get familyInsuranceEmpty => 'No one shares with you yet';

  @override
  String policiesCount(int count) {
    return '$count policies';
  }

  @override
  String get noPolicyRecorded => 'No policy recorded';

  @override
  String get policiesNotShared => 'Not shared';

  @override
  String get reviewPolicies => 'Review policies';

  @override
  String get qaProtect => 'Protect someone I love';

  @override
  String get qaInvite => 'Invite';

  @override
  String get qaPolicies => 'Shared policies';

  @override
  String get qaHelp => 'Get help';

  @override
  String get claimDeath => 'Death claim';

  @override
  String get claimIllness => 'Illness claim';

  @override
  String get claimAccident => 'Accident claim';

  @override
  String get claimHospital => 'Hospital claim';

  @override
  String get claimPreparing => 'Preparing';

  @override
  String get claimSubmitted => 'Submitted';

  @override
  String get claimMoreDocs => 'More documents asked';

  @override
  String get claimPaid => 'Paid';

  @override
  String get claimDeclined => 'Declined';

  @override
  String get claimClosed => 'Closed';

  @override
  String get claimsEmpty => 'No claims yet';

  @override
  String get claimStart => 'Start a claim';

  @override
  String get claimNeedsPolicy => 'Record the policy before starting a claim';

  @override
  String get claimKind => 'Kind of claim';

  @override
  String get claimStarted =>
      'Claim started; the documents are now family tasks';

  @override
  String claimBy(String name, int done, int total) {
    return 'Started by $name · documents $done/$total';
  }

  @override
  String get claimInsurerContact => 'Insurer contact';

  @override
  String get claimStatus => 'Status (you record it)';

  @override
  String get claimAskHelp => 'Ask the Mitr team for help';

  @override
  String get claimHelpAsked => 'The Mitr team has your request';

  @override
  String get myInsuranceRequests => 'My insurance requests';

  @override
  String get myInsuranceRequestsBody => 'Follow what you asked insurers';

  @override
  String consentsWaiting(int count) {
    return '$count waiting for your consent';
  }

  @override
  String get premiumRange => 'Illustrative premium';

  @override
  String premiumRangeValue(String min, String max) {
    return '$min–$max a year';
  }

  @override
  String get illustrativeNote =>
      'For illustration only, not a quote; the insurer decides.';

  @override
  String get benefitsTitle => 'What it covers';

  @override
  String get conditionsTitle => 'Conditions';

  @override
  String get exclusionsTitle => 'Exclusions';

  @override
  String get signUpToAsk => 'Sign up to ask the insurer to get in touch';

  @override
  String get askInsurerTitle => 'Ask the insurer to get in touch';

  @override
  String get askFor => 'For';

  @override
  String get askForMe => 'Myself';

  @override
  String get askConsultation => 'Consultation';

  @override
  String get askQuote => 'Quote';

  @override
  String get askConsentMe =>
      'I agree to share my name and email with this insurer';

  @override
  String askConsentThem(String name) {
    return 'Mitr will ask $name first; nothing reaches the insurer until they agree.';
  }

  @override
  String get askSend => 'Send request';

  @override
  String get askSent => 'Sent to the insurer';

  @override
  String get askSentForConsent => 'We asked for their consent';

  @override
  String get inquiriesEmpty => 'No requests yet';

  @override
  String inqForSomeone(String requester, String subject) {
    return '$requester asked for $subject';
  }

  @override
  String get inqAwaitingConsent => 'Waiting for consent';

  @override
  String get inqSent => 'Sent';

  @override
  String get inqContacted => 'Contacted';

  @override
  String get inqApplying => 'Applying';

  @override
  String get inqIssued => 'Policy issued';

  @override
  String get inqDeclined => 'Declined';

  @override
  String get inqWithdrawn => 'Withdrawn';

  @override
  String get insurerNote => 'From the insurer';

  @override
  String consentAsk(String requester, String insurer) {
    return '$requester would like $insurer to contact you about this. Share your name and email with them?';
  }

  @override
  String get consentAgree => 'I agree';

  @override
  String get consentDecline => 'No thanks';

  @override
  String get continueWithInsurer => 'Continue with the insurer';

  @override
  String get reviewIssuedPolicy => 'Review the issued policy';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get needsReview => 'To review';

  @override
  String get analysisReferral => 'Talk to a licensed professional';

  @override
  String get goalDebts => 'Debts I would not leave to my family';

  @override
  String get goalIncome => 'Income my family relies on';

  @override
  String get goalEducation => 'Children’s education';

  @override
  String get goalFuneral => 'Funeral costs';

  @override
  String get goalMedical => 'Medical costs';

  @override
  String get goalOther => 'Other';

  @override
  String get goalsSaved => 'Goals saved';

  @override
  String get analysisTitle => 'Protection review';

  @override
  String get analysisQuestion =>
      'If something unexpected happens, what would you want to protect?';

  @override
  String get goalsTitle => 'My goals';

  @override
  String get bahtSuffix => 'baht';

  @override
  String get coverRecorded => 'Cover recorded';

  @override
  String get questionsTitle => 'Questions for a professional';

  @override
  String get questionsNote =>
      'Mitr does not recommend products or amounts; take these to a licensed professional.';

  @override
  String get renewalCalendar => 'Renewals in the next 12 months';

  @override
  String therapistConfirmed(String when) {
    return 'First session confirmed: $when';
  }

  @override
  String get therapistAccepted =>
      'The therapist accepted; the time will be confirmed';

  @override
  String get therapistDeclined =>
      'The therapist cannot take this; the Mitr team will help find another';

  @override
  String get therapistPending => 'Waiting for the therapist to answer';

  @override
  String get optSelf => 'Myself';

  @override
  String get assistantTitle => 'Ask Mitr';

  @override
  String get assistantNote =>
      'Mitr answers only from articles the team reviewed. It does not read your records or give financial, legal or medical advice.';

  @override
  String get assistantHint =>
      'Ask about insurance, claims, Living Wills or what to do after a loss';

  @override
  String get talkToPerson => 'Talk to a person';

  @override
  String articleSource(String source, String reviewed) {
    return 'Source: $source · reviewed $reviewed';
  }

  @override
  String get demoNote =>
      'This demo uses made-up data and needs no connection. Changes are forgotten when the app closes.';

  @override
  String get demoPick => 'Try Mitr as';

  @override
  String get demoAlex =>
      'Protects their family: policies, beneficiaries, a claim';

  @override
  String get demoPloy => 'Alex\'s spouse, the family organiser';

  @override
  String get demoPrasert =>
      'Alex\'s father, with an insurance request waiting for his consent';

  @override
  String get demoMali => 'Planning ahead: Living Will, funeral and family';

  @override
  String get demoFah => 'Mali\'s daughter, the family coordinator';

  @override
  String get demoNamsai =>
      'After losing her mother, claiming the life insurance';

  @override
  String get demoReadOnly =>
      'This is the demo, so this isn\'t saved. The rest of the demo works as normal.';

  @override
  String get demoNoData => 'This part has no demo data.';

  @override
  String get demoOwnAccount => 'Create my own demo account';

  @override
  String get noteShow => 'Show note';

  @override
  String get moreDetails => 'More details';

  @override
  String get rightsTitle => 'Healthcare rights';

  @override
  String get rightsCheckTitle => 'Check your scheme';

  @override
  String get rightsCheckBody =>
      'Gold Card, Social Security or civil servant. Have your ID number ready.';

  @override
  String get rightsNhso => 'Gold Card';

  @override
  String get rightsSso => 'Social Security';

  @override
  String get rightsSocial => 'Social help';

  @override
  String get rightsUcTitle => 'Gold Card (30 baht)';

  @override
  String get rightsUc1 =>
      'For Thai citizens without Social Security or the civil servant benefit.';

  @override
  String get rightsUc2 =>
      'Bring your ID card. Use your registered hospital or a \'30 baht anywhere\' unit.';

  @override
  String get rightsUc3 => 'Emergency: go to the nearest hospital.';

  @override
  String get rightsPalliativeTitle => 'Palliative care';

  @override
  String get rightsPal1 => 'Covered in hospital and at home.';

  @override
  String get rightsPal2 => 'Pain relief and home visits by a care team.';

  @override
  String get rightsPal3 => 'Some hospitals lend equipment, such as oxygen.';

  @override
  String get rightsAllowanceTitle => 'Old-age allowance';

  @override
  String rightsAge(String ages) {
    return 'Age $ages';
  }

  @override
  String rightsPerMonth(int baht) {
    final intl.NumberFormat bahtNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String bahtString = bahtNumberFormat.format(baht);

    return '$bahtString baht/month';
  }

  @override
  String get rightsAllowanceHow =>
      'Register at your local office (OrBorTor, municipality or district).';

  @override
  String get rightsElderTitle => 'Rights at 60+';

  @override
  String get rightsElder1 => 'Priority service at state hospitals.';

  @override
  String get rightsElder2 =>
      'Discounts on some public transport. Show your ID card.';

  @override
  String get rightsElder3 => 'Families in need can ask for funeral assistance.';

  @override
  String get rightsCheckNote =>
      'Rules and amounts can change. Check with the agency.';

  @override
  String get rightsAsk => 'Ask Mitr about your rights';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get packageSkip => 'Choose myself';

  @override
  String get optionalStep => 'Optional. You can skip this.';

  @override
  String get therapyChangeSearch => 'Change search';

  @override
  String get therapyAboutThem => 'Their name and age';

  @override
  String get planGroupAhead => 'Plan ahead';

  @override
  String get planGroupAfter => 'For afterwards';

  @override
  String get navWishes => 'My wishes';

  @override
  String get navFuneral => 'Funeral';

  @override
  String get navFamily => 'Family';

  @override
  String get backToStart => 'Back to start';

  @override
  String get startTitle => 'Start here';

  @override
  String get startIntro => 'One step at a time. No rush.';

  @override
  String get step1Title => 'Say what you want';

  @override
  String get step1Body => 'Talk with Mitr, then make your Living Will.';

  @override
  String get step2Title => 'Plan your funeral';

  @override
  String get step2Body => 'Pick the place and services. See the price first.';

  @override
  String get step3Title => 'Bring in your family';

  @override
  String get step3Body => 'Invite them and share what they need.';

  @override
  String get stepStart => 'Start';

  @override
  String get stepContinue => 'Continue';

  @override
  String get stepReview => 'Review';

  @override
  String get stepDoneLabel => 'Done';

  @override
  String get guideOpen => 'How Mitr works';

  @override
  String get guide1Title => 'Your wishes';

  @override
  String get guide1Body =>
      'Tell Mitr what worries you. Mitr helps you make a Living Will so doctors know your choices.';

  @override
  String get guide2Title => 'Your funeral';

  @override
  String get guide2Body =>
      'Choose the place, coffin, flowers and food. See the total before you pay.';

  @override
  String get guide3Title => 'Your family';

  @override
  String get guide3Body =>
      'Invite your family, share documents, and arrange support for the people you love.';

  @override
  String get guideDone => 'Get started';

  @override
  String get guideSkip => 'Skip';

  @override
  String get wishesIntro => 'Tell Mitr what matters to you.';

  @override
  String get wishesCare => 'Care and comfort';

  @override
  String get familyIntro => 'Let your family know your plan.';

  @override
  String get familyInviteButton => 'Invite family';

  @override
  String get familyNone => 'No one invited yet.';

  @override
  String get familySecWishes => 'Their wishes';

  @override
  String startProgress(String done, String total) {
    return '$done of $total done';
  }

  @override
  String guideStep(String n) {
    return 'Step $n';
  }

  @override
  String get passingReportTitle => 'Someone reported that you passed away';

  @override
  String get passingReportBody =>
      'The Mitr team has not confirmed it yet, and nothing has been sent. If you are reading this, it was a mistake. Tell us and your family will know.';

  @override
  String get passingReportWithdraw => 'I\'m here, it was a mistake';

  @override
  String get passingReportWithdrawn =>
      'Thank you. Your family has been told it was a mistake.';

  @override
  String get caseUnderReviewTitle => 'Someone from Mitr is checking now';

  @override
  String get caseDisputedTitle => 'Someone said the confirmation is wrong';

  @override
  String get caseDisputedBody =>
      'The Mitr team is checking again. Until then, nothing more that waited for the confirmation is shared.';

  @override
  String get passingDispute => 'This confirmation is wrong';

  @override
  String get passingDisputeTitle => 'Tell the Mitr team it is wrong?';

  @override
  String get passingDisputeBody =>
      'The team will check again. Until they decide, documents and messages that waited for the confirmation close again. What people already read stays read.';

  @override
  String get passingDisputeNote => 'What happened (optional)';

  @override
  String get passingDisputeSent =>
      'Sent. The Mitr team will check again and let everyone know.';

  @override
  String get passingVerifiedSelfTitle =>
      'The Mitr team confirmed that you passed away';

  @override
  String get passingVerifiedSelfBody =>
      'If you are reading this, it is a mistake. Tell us now and we will stop sharing anything more.';

  @override
  String get inviteRevoke => 'Cancel invitation';

  @override
  String get inviteRevoked => 'Invitation cancelled. The code no longer works.';

  @override
  String get reauthTitle => 'Enter your password again';

  @override
  String get reauthBody =>
      'We check it is you before anyone gets more of your records, or before they are downloaded.';

  @override
  String get reauthConfirm => 'Continue';
}
