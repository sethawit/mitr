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
  String get switchToMock => 'Switch to DEMO data (mock)';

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
  String get back => 'Back';

  @override
  String get next => 'Next';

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
  String get navPlan => 'Plan';

  @override
  String get navSettings => 'Settings';

  @override
  String get welcomeEyebrow => 'Welcome';

  @override
  String get welcomeTitle => 'Prepare what matters, your way';

  @override
  String get welcomeBody =>
      'Mitr helps you plan your Living Will, funeral, belongings and messages for the people you love, one step at a time.';

  @override
  String get welcomeWho => 'Who are you?';

  @override
  String get welcomePatient => 'Patient / planning for myself';

  @override
  String get welcomePatientBody =>
      'Answer a few short questions and get your own plan';

  @override
  String get welcomeFamily => 'Family member';

  @override
  String get welcomeFamilyBody =>
      'Sign up with the invitation code from the patient';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get haveAccountSignIn => 'I have an account, sign in';

  @override
  String get noAccount => 'No account yet?';

  @override
  String get respectTitle => 'We respect every choice you make';

  @override
  String get respectBody =>
      'Planning ahead does not mean time is running out. Many people plan while they are well, so the people they love never have to guess what they wanted.';

  @override
  String get respectPoint1 =>
      'Answer only what feels right. You can skip and come back any time.';

  @override
  String get respectPoint2 => 'You decide who sees what.';

  @override
  String get respectPoint3 => 'The plan is yours, not a binding contract.';

  @override
  String get respectContinue => 'Start the questions';

  @override
  String get questionsSourceNote =>
      'Questions and the plan come from the team\'s service (DEMO mode uses a local question set). General information, not legal or medical advice.';

  @override
  String get keepPlan => 'Keep this plan, sign up';

  @override
  String get startQuestions => 'Start the questions';

  @override
  String get qReadiness => 'How prepared do you feel right now?';

  @override
  String get qReadinessHelp => 'There is no right or wrong answer.';

  @override
  String get optNotStarted => 'Not started yet';

  @override
  String get optThought => 'I have thought about it';

  @override
  String get optStarted => 'I have done some of it';

  @override
  String get optMostly => 'Mostly ready';

  @override
  String get qTopics => 'Which of these would you like to take care of?';

  @override
  String get qTopicsHelp => 'Pick as many as you like.';

  @override
  String get optTopicLivingWill => 'Make a Living Will';

  @override
  String get optTopicLovedOne => 'Someone I care about should know';

  @override
  String get optTopicAssets => 'Manage my assets';

  @override
  String get optTopicFuneral => 'Prepare my funeral';

  @override
  String get optTopicLawyer => 'A lawyer for my will';

  @override
  String get optTopicHouse => 'House cleaning / moving unused things';

  @override
  String get optTopicMessage => 'A last message to loved ones';

  @override
  String get optTopicDigital => 'Social and online accounts to close';

  @override
  String get optTopicUnsure => 'Not sure, suggest for me';

  @override
  String get qLivingWill => 'Do you know about the Living Will?';

  @override
  String get qLivingWillHelp =>
      'A written wish about end-of-life treatment, under Section 12 of Thailand\'s National Health Act.';

  @override
  String get optNeverHeard => 'Never heard of it';

  @override
  String get optNotMade => 'I know it, but have not made one';

  @override
  String get optMade => 'I have made one';

  @override
  String get qReligion => 'What kind of ceremony would you like?';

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
  String get qLovedOne => 'Who do you care about most?';

  @override
  String get optSpouse => 'Partner';

  @override
  String get optChild => 'Child';

  @override
  String get optSibling => 'Sibling';

  @override
  String get optFriend => 'Friend';

  @override
  String get qAssets => 'What kinds of assets need sorting out?';

  @override
  String get qPickAny => 'Pick any that apply.';

  @override
  String get optProperty => 'House / land';

  @override
  String get optBank => 'Bank accounts';

  @override
  String get optVehicle => 'Vehicles';

  @override
  String get optInvestment => 'Shares / funds / insurance';

  @override
  String get qWill => 'Do you have a will now?';

  @override
  String get optHasWill => 'Yes, I have one';

  @override
  String get optNeedLawyer => 'Not yet, I want a lawyer\'s help';

  @override
  String get optUnsure => 'Not sure';

  @override
  String get qHouse => 'What help with the house would you like?';

  @override
  String get optCleaning => 'Clean the house';

  @override
  String get optMoveItems => 'Move unused things';

  @override
  String get optDonateItems => 'Donate belongings';

  @override
  String get qDigital => 'Which online accounts do you have?';

  @override
  String get optSocial => 'Social media';

  @override
  String get optEmail => 'Email';

  @override
  String get optBanking => 'Banking apps / e-wallets';

  @override
  String get optSubscriptions => 'Subscriptions';

  @override
  String get qMessage => 'Who would you like to leave a message for?';

  @override
  String get qMessageHelp =>
      'Just their names for now; write the message later in Documents (optional).';

  @override
  String get summaryNotStarted =>
      'Start with the first two; the rest can come slowly.';

  @override
  String get summaryThought =>
      'You have thought about it; now write it down so others understand.';

  @override
  String get summaryStarted => 'You have started. Here is what is left.';

  @override
  String get summaryMostly => 'Nearly there. Check these last few things.';

  @override
  String get itemLivingWill => 'Make your Living Will';

  @override
  String get itemLivingWillDetail =>
      'Make it online with the NHCO e-Living Will service, then tell the person responsible.';

  @override
  String get itemShareLivingWill =>
      'Tell your family where your Living Will is';

  @override
  String get itemShareLivingWillDetail =>
      'Make sure the person responsible can find it and knows to contact our team.';

  @override
  String get itemFuneral => 'Choose the venue, coffin, flowers and food';

  @override
  String get itemFuneralDetail =>
      'Pick from shops near you, see the total and pay ahead if you wish.';

  @override
  String get itemFuneralChristianDetail =>
      'Pick a church and shops near you, see the total and pay ahead.';

  @override
  String get itemFuneralMuslimDetail =>
      'Islamic funerals happen within 24 hours, so choosing the mosque and services ahead helps your family a lot.';

  @override
  String get itemFamily => 'Invite the person you care about';

  @override
  String get itemFamilyDetail =>
      'They will see only the funeral venue and the company caring for the body.';

  @override
  String get itemAssets => 'List your assets and upload the papers';

  @override
  String get itemAssetsDetail =>
      'Title deeds, bank books, vehicle books, policies.';

  @override
  String get itemKeepWill => 'Keep a copy of your will in Documents';

  @override
  String get itemKeepWillDetail =>
      'Note where the original is and who the executor is.';

  @override
  String get itemLawyer => 'Let our team find a lawyer for your will';

  @override
  String get itemLawyerDetail => 'We will call you back to arrange a lawyer.';

  @override
  String get itemHouse => 'Arrange cleaning and your belongings';

  @override
  String get itemHouseDetail =>
      'Cleaning, moving or donating things you no longer use.';

  @override
  String get itemDigital => 'List online accounts to close';

  @override
  String get itemDigitalDetail =>
      'Note each account and what should happen to it (never the password).';

  @override
  String get itemMessage => 'Write messages to the people you love';

  @override
  String get itemMessageDetail => 'They receive them when the time comes.';

  @override
  String get itemIdDocs =>
      'Upload copies of your ID card and house registration';

  @override
  String get itemIdDocsDetail =>
      'Your family needs them to register the death and hold the funeral.';

  @override
  String get planTitle => 'Your plan';

  @override
  String get planIntro => 'In order of priority.';

  @override
  String get yourPlanBelow => 'The plan you just made';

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
  String get signUpNeedsPlanTitle => 'Answer the questions first';

  @override
  String get signUpNeedsPlanBody =>
      'Your plan is built from your answers. About 3 minutes.';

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
  String get fieldAnswer => 'Answer';

  @override
  String get fieldRelation => 'Relationship';

  @override
  String get fieldRelationHint => 'e.g. daughter, partner';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get securityTitle => 'Security question';

  @override
  String get securityHelp =>
      'Used with your email if you forget your password.';

  @override
  String get secCareMost => 'Who do you care about most?';

  @override
  String get secBirthPlace => 'Which province were you born in?';

  @override
  String get secFirstSchool => 'What was your first school?';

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
  String get authWrongAnswer => 'That answer does not match';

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
  String get forgotAnswerIntro =>
      'Answer your security question, then choose a new password.';

  @override
  String get resetSubmit => 'Set new password';

  @override
  String get resetDone => 'Password changed. You can sign in now.';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get planUpdatedOnSignIn =>
      'Saved the plan you just made in place of your old one';

  @override
  String get demoLoginsTitle => 'Demo accounts';

  @override
  String demoLoginsBody(String password) {
    return 'Both use the password $password';
  }

  @override
  String get demoFillPatient => 'Patient: Somsri';

  @override
  String get demoFillFamily => 'Family: Witaya';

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
      'Our team will call you within 1 business day to talk through details and costs (DEMO: no real call).';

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
      'A written statement that you do not want treatment that only prolongs dying at the end of life, under Section 12 of Thailand\'s National Health Act B.E. 2550 (2007).';

  @override
  String get lwPoint1 =>
      'Anyone 18 or over with full mental capacity can make one.';

  @override
  String get lwPoint2 =>
      'You can say which treatments you do or do not want, such as a breathing tube.';

  @override
  String get lwPoint3 => 'You still receive care that eases suffering.';

  @override
  String get lwPoint4 =>
      'You can change it any time; the latest version counts.';

  @override
  String get lwNotLastWill =>
      'A Living Will is about medical care. It is not a will that divides your property.';

  @override
  String get lwMakeTitle => 'Make an e-Living Will online';

  @override
  String get lwMakeBody =>
      'The official service of the National Health Commission Office (NHCO). You verify yourself with ThaiID.';

  @override
  String get lwOpen => 'Open Thai e-Living Will';

  @override
  String get lwTellTitle => 'Tell the person responsible for you';

  @override
  String get lwTellBody =>
      'When the time comes, they can contact our team. We can take care of:';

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
  String get payQrDemo => 'Sample QR';

  @override
  String get payCheck => 'Check payment';

  @override
  String get payReopen => 'Reopen 2C2P page';

  @override
  String get payOtherMethod => 'Use another method';

  @override
  String get payNotYet => 'Payment not received yet';

  @override
  String get payDemoNote =>
      'DEMO mode: no money moves. Use the button below to simulate 2C2P confirming.';

  @override
  String get paySimulate => 'Simulate successful payment';

  @override
  String get paySuccess => 'Payment complete';

  @override
  String get backToPlan => 'Back to plan';

  @override
  String get documentsTitle => 'Documents and messages';

  @override
  String get documentsIntro =>
      'Keep the files your family will need, and write messages to the people you love.';

  @override
  String get filesTitle => 'Files';

  @override
  String get filesHelp => 'ID copies, house registration, deeds, policies';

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
  String get messagesHelp => 'Delivered when the time comes';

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
  String get documentsDemoNote =>
      'DEMO mode keeps only the file name and size on this device. Do not upload real documents.';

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
  String get familiesSubtitle =>
      'Invite family to see the funeral venue and the company caring for the body';

  @override
  String get manageFamily => 'Manage family';

  @override
  String get demoTitle => 'Demo tools';

  @override
  String get demoBody => 'For demos only';

  @override
  String get demoAgePlan => 'Pretend 5 years have passed';

  @override
  String get demoAgePlanDone => 'Plan date moved back 5 years';

  @override
  String get demoReset => 'Reset demo data';

  @override
  String get demoResetTitle => 'Reset demo data?';

  @override
  String get demoResetBody =>
      'Erases every change on this device, restores the sample data and signs you out.';

  @override
  String get familyIntro =>
      'Family who join see only the funeral venue and the company caring for the body, plus a button to tell our team when you pass away.';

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
  String get familyJoinedBody => 'Sees the funeral venue and body-care company';

  @override
  String familyHomeTitle(String name) {
    return 'Plan of $name';
  }

  @override
  String get familyHomeIntro => 'What the patient chose to share with family.';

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
  String get passingBody =>
      'We will call back and start the funeral the patient chose.';

  @override
  String passingReported(String date) {
    return 'Reported $date. Our team will call you.';
  }

  @override
  String get passingNotify => 'Tell the team';

  @override
  String get passingConfirmTitle => 'Confirm';

  @override
  String get passingConfirmBody =>
      'Our team will call you to confirm and begin (DEMO: no one is actually notified).';

  @override
  String get passingSent => 'Team notified';

  @override
  String get brandName => 'Mitr';

  @override
  String get brandTagline => 'Warm companionship';

  @override
  String get titleJoin => 'Join';

  @override
  String get titleForgot => 'Password';

  @override
  String get titleDocuments => 'Documents';

  @override
  String get chatTitle => 'Mitr';

  @override
  String get chatGreeting =>
      'Hello, I\'m Mitr. I\'m here to help you prepare what matters, at your own pace.';

  @override
  String get chatAskWorry =>
      'What worries you most right now? Tell me in your own words, or pick below.';

  @override
  String get chatNotSure =>
      'That\'s okay. Many people don\'t know where to start. These are what most people prepare; pick any.';

  @override
  String get chatAnythingElse =>
      'Is there anything else you would like to prepare?';

  @override
  String get chatLeadLivingWill =>
      'If you worry about more pain, or treatments you would not want at the very end, a Living Will lets you decide ahead. Do you know about it?';

  @override
  String get chatLeadLovedOne =>
      'The people you love won\'t have to face this alone. Who do you worry about most?';

  @override
  String get chatLeadFuneral =>
      'Let\'s plan a farewell the way you want it. What kind of ceremony would you like?';

  @override
  String get chatLeadAssets => 'What kinds of assets need sorting out?';

  @override
  String get chatLeadLawyer => 'About your will: do you have one now?';

  @override
  String get chatLeadHouse =>
      'What help with the house and your belongings would you like?';

  @override
  String get chatLeadDigital => 'Which online accounts need taking care of?';

  @override
  String get chatLeadMessage =>
      'Who would you like to leave a message for? Names are enough for now.';

  @override
  String get chatLwExplain =>
      'A Living Will says which treatments you do not want if they would only prolong dying, such as a breathing tube. You still get care that keeps you comfortable. You can make it online on the official site; when you come back, I will check in.';

  @override
  String get chatAskLwDone =>
      'Welcome back. Did you finish your e-Living Will?';

  @override
  String get optDoneYes => 'Yes, done';

  @override
  String get optDoneNotYet => 'Not yet';

  @override
  String get chatLwDoneYes => 'Well done. Your family will know what you want.';

  @override
  String get chatLwDoneNotYet =>
      'That\'s fine. Finish when you\'re ready; it stays in your plan.';

  @override
  String get chatTherapistLead =>
      'I can find a licensed therapist for them. Book now, or set sessions to start after you pass.';

  @override
  String chatTherapistCard(String who) {
    return 'Find a therapist for your $who';
  }

  @override
  String get chatTherapistBody =>
      'Licensed, specialised in their age, near your hospital.';

  @override
  String get chatFuneralLead =>
      'I can match the place, food, flowers and budget to what you want.';

  @override
  String get chatFuneralCard => 'Plan the funeral';

  @override
  String get chatFuneralBody =>
      'Choose the place of worship, theme, music, food, flowers and budget. A low-cost package is available.';

  @override
  String get chatDocsLead =>
      'Keep the papers in one place so your family doesn\'t have to search.';

  @override
  String get chatDocsCard => 'Keep your asset papers';

  @override
  String get chatDocsBody =>
      'Title deeds, bank books, vehicle books, policies.';

  @override
  String get chatAskReadiness =>
      'One last question: how prepared do you feel now?';

  @override
  String get chatPlanReady => 'Here is your plan, most important first.';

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
  String get homeTalkBody =>
      'Tell Mitr what worries you and it will update your plan.';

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
  String get therapyIntro =>
      'Licensed therapists help the people you worry about through the hardest time. Book now, or set sessions to start after you pass.';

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
    return 'Paid ahead. When your family tells our team, the therapist contacts $name for the first session.';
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
  String get therapyStatusDraft => 'Not paid';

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
  String get therapyNote =>
      'DEMO mode: therapists, licence numbers and reviews are fictional.';

  @override
  String get itemTherapy => 'Arrange a therapist for the one you worry about';

  @override
  String get itemTherapyDetail =>
      'Book now, or set it to start after you pass.';

  @override
  String get familyTherapyTitle => 'Support the patient arranged';

  @override
  String get funeralPrefsTitle => 'The farewell you want';

  @override
  String get funeralPrefsIntro =>
      'Tell Mitr how you want it, and Mitr matches the shops to you.';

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
  String get chatAnswerLivingWill =>
      'Your care team can help manage pain. A living will records your treatment wishes, and I can help you prepare one.';

  @override
  String get chatAnswerTherapyShe =>
      'Yes. You can reserve sessions with an experienced child grief therapist, so she has support whenever she\'s ready.';

  @override
  String get chatAnswerTherapyHe =>
      'Yes. You can reserve sessions with an experienced child grief therapist, so he has support whenever he\'s ready.';

  @override
  String get chatAnswerTherapyChild =>
      'Yes. You can reserve sessions with an experienced child grief therapist, so your child has support whenever they\'re ready.';

  @override
  String get chatAnswerTherapyAdult =>
      'Yes. You can reserve sessions with an experienced grief therapist, so they have support whenever they\'re ready.';

  @override
  String get chatTherapistCardChild => 'Find a child grief therapist';

  @override
  String get chatTherapistCardAdult => 'Find a grief therapist';

  @override
  String get chatAnswerFuneral =>
      'Of course. I\'ll help you find the right funeral provider.';

  @override
  String get demoFillMali => 'Patient: Mali (single mom)';
}
