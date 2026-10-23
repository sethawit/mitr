import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_th.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('th'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In th, this message translates to:
  /// **'มิตร — เตรียมใจ เตรียมพร้อม'**
  String get appTitle;

  /// No description provided for @languageLabel.
  ///
  /// In th, this message translates to:
  /// **'ภาษา'**
  String get languageLabel;

  /// No description provided for @loadFailed.
  ///
  /// In th, this message translates to:
  /// **'โหลดข้อมูลไม่สำเร็จ'**
  String get loadFailed;

  /// No description provided for @loading.
  ///
  /// In th, this message translates to:
  /// **'กำลังโหลด'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In th, this message translates to:
  /// **'ลองใหม่'**
  String get retry;

  /// No description provided for @saveFailed.
  ///
  /// In th, this message translates to:
  /// **'บันทึกไม่สำเร็จ: {error}'**
  String saveFailed(String error);

  /// No description provided for @cancel.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิก'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In th, this message translates to:
  /// **'ยืนยัน'**
  String get confirm;

  /// No description provided for @understood.
  ///
  /// In th, this message translates to:
  /// **'เข้าใจแล้ว'**
  String get understood;

  /// No description provided for @apiTimeout.
  ///
  /// In th, this message translates to:
  /// **'เซิร์ฟเวอร์ไม่ตอบสนอง (timeout)'**
  String get apiTimeout;

  /// No description provided for @apiUnreachable.
  ///
  /// In th, this message translates to:
  /// **'เชื่อมต่อเซิร์ฟเวอร์ไม่ได้: {detail}'**
  String apiUnreachable(String detail);

  /// No description provided for @permissionDenied.
  ///
  /// In th, this message translates to:
  /// **'บัญชีนี้ไม่มีสิทธิ์ดูหรือแก้ไขส่วนนี้'**
  String get permissionDenied;

  /// No description provided for @save.
  ///
  /// In th, this message translates to:
  /// **'บันทึก'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In th, this message translates to:
  /// **'ลบ'**
  String get delete;

  /// No description provided for @open.
  ///
  /// In th, this message translates to:
  /// **'เปิด'**
  String get open;

  /// No description provided for @copy.
  ///
  /// In th, this message translates to:
  /// **'คัดลอก'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In th, this message translates to:
  /// **'คัดลอกแล้ว'**
  String get copied;

  /// No description provided for @upload.
  ///
  /// In th, this message translates to:
  /// **'อัปโหลด'**
  String get upload;

  /// No description provided for @total.
  ///
  /// In th, this message translates to:
  /// **'รวมทั้งหมด'**
  String get total;

  /// No description provided for @openLinkFailed.
  ///
  /// In th, this message translates to:
  /// **'เปิดลิงก์ไม่ได้: {url}'**
  String openLinkFailed(String url);

  /// No description provided for @navHome.
  ///
  /// In th, this message translates to:
  /// **'หน้าหลัก'**
  String get navHome;

  /// No description provided for @navSettings.
  ///
  /// In th, this message translates to:
  /// **'ตั้งค่า'**
  String get navSettings;

  /// No description provided for @welcomeEyebrow.
  ///
  /// In th, this message translates to:
  /// **'ยินดีต้อนรับ'**
  String get welcomeEyebrow;

  /// No description provided for @welcomeTitle.
  ///
  /// In th, this message translates to:
  /// **'ดูแลการคุ้มครองของคนที่คุณรัก ในที่เดียว'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In th, this message translates to:
  /// **'ประกัน การแบ่งปันกับครอบครัว ความช่วยเหลือเรื่องเคลม และการเตรียมอนาคต ในที่เดียว'**
  String get welcomeBody;

  /// No description provided for @welcomeWho.
  ///
  /// In th, this message translates to:
  /// **'คุณคือใคร'**
  String get welcomeWho;

  /// No description provided for @haveAccount.
  ///
  /// In th, this message translates to:
  /// **'มีบัญชีแล้ว?'**
  String get haveAccount;

  /// No description provided for @noAccount.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีบัญชี?'**
  String get noAccount;

  /// No description provided for @optBuddhist.
  ///
  /// In th, this message translates to:
  /// **'พุทธ'**
  String get optBuddhist;

  /// No description provided for @optChristian.
  ///
  /// In th, this message translates to:
  /// **'คริสต์'**
  String get optChristian;

  /// No description provided for @optMuslim.
  ///
  /// In th, this message translates to:
  /// **'อิสลาม'**
  String get optMuslim;

  /// No description provided for @optOther.
  ///
  /// In th, this message translates to:
  /// **'อื่น ๆ'**
  String get optOther;

  /// No description provided for @optNoReligion.
  ///
  /// In th, this message translates to:
  /// **'ไม่ต้องมีพิธีทางศาสนา'**
  String get optNoReligion;

  /// No description provided for @optSpouse.
  ///
  /// In th, this message translates to:
  /// **'คู่ชีวิต'**
  String get optSpouse;

  /// No description provided for @optChild.
  ///
  /// In th, this message translates to:
  /// **'ลูก'**
  String get optChild;

  /// No description provided for @optSibling.
  ///
  /// In th, this message translates to:
  /// **'พี่น้อง'**
  String get optSibling;

  /// No description provided for @planTitle.
  ///
  /// In th, this message translates to:
  /// **'แผนของคุณ'**
  String get planTitle;

  /// No description provided for @signIn.
  ///
  /// In th, this message translates to:
  /// **'เข้าสู่ระบบ'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In th, this message translates to:
  /// **'สมัครใช้งาน'**
  String get signUp;

  /// No description provided for @signInTitle.
  ///
  /// In th, this message translates to:
  /// **'เข้าสู่ระบบ'**
  String get signInTitle;

  /// No description provided for @signUpTitle.
  ///
  /// In th, this message translates to:
  /// **'สมัครเพื่อเก็บแผน'**
  String get signUpTitle;

  /// No description provided for @signUpIntro.
  ///
  /// In th, this message translates to:
  /// **'ใช้อีเมลและรหัสผ่าน พร้อมคำถามกันลืมรหัสผ่าน'**
  String get signUpIntro;

  /// No description provided for @signUpSubmit.
  ///
  /// In th, this message translates to:
  /// **'สมัครและเก็บแผน'**
  String get signUpSubmit;

  /// No description provided for @joinTitle.
  ///
  /// In th, this message translates to:
  /// **'เข้าร่วมในฐานะครอบครัว'**
  String get joinTitle;

  /// No description provided for @joinIntro.
  ///
  /// In th, this message translates to:
  /// **'ใส่รหัสเชิญที่ได้รับจากผู้ป่วย แล้วสมัครด้วยอีเมล'**
  String get joinIntro;

  /// No description provided for @joinSubmit.
  ///
  /// In th, this message translates to:
  /// **'สมัครและเข้าร่วม'**
  String get joinSubmit;

  /// No description provided for @inviteCodeTitle.
  ///
  /// In th, this message translates to:
  /// **'รหัสเชิญ'**
  String get inviteCodeTitle;

  /// No description provided for @inviteCodeHelp.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยสร้างรหัสได้ที่ ตั้งค่า > ครอบครัว'**
  String get inviteCodeHelp;

  /// No description provided for @inviteCheck.
  ///
  /// In th, this message translates to:
  /// **'ตรวจสอบรหัส'**
  String get inviteCheck;

  /// No description provided for @inviteExpires.
  ///
  /// In th, this message translates to:
  /// **'ใช้ได้ถึง {date}'**
  String inviteExpires(String date);

  /// No description provided for @inviteExpired.
  ///
  /// In th, this message translates to:
  /// **'รหัสนี้หมดอายุแล้ว'**
  String get inviteExpired;

  /// No description provided for @inviteNewCode.
  ///
  /// In th, this message translates to:
  /// **'ขอรหัสใหม่'**
  String get inviteNewCode;

  /// No description provided for @inviteNewCodeDone.
  ///
  /// In th, this message translates to:
  /// **'ได้รหัสใหม่แล้ว รหัสเดิมใช้ไม่ได้อีก'**
  String get inviteNewCodeDone;

  /// No description provided for @fileTypeUnsupported.
  ///
  /// In th, this message translates to:
  /// **'เก็บได้เฉพาะไฟล์ PDF และรูปภาพ (JPG, PNG, HEIC)'**
  String get fileTypeUnsupported;

  /// No description provided for @fileTooLarge.
  ///
  /// In th, this message translates to:
  /// **'ไฟล์ใหญ่เกินไป ลองใช้ไฟล์ที่เล็กลง'**
  String get fileTooLarge;

  /// No description provided for @storageFull.
  ///
  /// In th, this message translates to:
  /// **'พื้นที่เก็บเอกสารเต็มแล้ว ลบไฟล์เดิมก่อนเพิ่มไฟล์ใหม่'**
  String get storageFull;

  /// No description provided for @navCircle.
  ///
  /// In th, this message translates to:
  /// **'วงของฉัน'**
  String get navCircle;

  /// No description provided for @navSpace.
  ///
  /// In th, this message translates to:
  /// **'พื้นที่ของฉัน'**
  String get navSpace;

  /// No description provided for @welcomeHowTitle.
  ///
  /// In th, this message translates to:
  /// **'วันนี้ให้มิตรช่วยอะไรดี'**
  String get welcomeHowTitle;

  /// No description provided for @welcomeHowBody.
  ///
  /// In th, this message translates to:
  /// **'เลือกสิ่งที่ตรงกับตอนนี้ เปลี่ยนได้ทุกเมื่อ'**
  String get welcomeHowBody;

  /// No description provided for @sitNeedSupport.
  ///
  /// In th, this message translates to:
  /// **'ฉันอยากมีคนช่วย'**
  String get sitNeedSupport;

  /// No description provided for @sitNeedSupportBody.
  ///
  /// In th, this message translates to:
  /// **'คุณกำลังได้รับการดูแล หรือกำลังผ่านช่วงที่ไม่ง่าย'**
  String get sitNeedSupportBody;

  /// No description provided for @sitNeedSupportLead.
  ///
  /// In th, this message translates to:
  /// **'คนที่คุณไว้ใจช่วยเรื่องในชีวิตประจำวันได้ และคุณเลือกเองว่าเขาจะเห็นอะไร'**
  String get sitNeedSupportLead;

  /// No description provided for @sitNeedSupportStep1.
  ///
  /// In th, this message translates to:
  /// **'นึกถึงคนหนึ่งหรือสองคนที่อยากให้อยู่ใกล้ๆ'**
  String get sitNeedSupportStep1;

  /// No description provided for @sitNeedSupportStep2.
  ///
  /// In th, this message translates to:
  /// **'จดเรื่องเล็กๆ ที่จะช่วยได้ เช่น ไปส่ง หรือทำอาหารให้'**
  String get sitNeedSupportStep2;

  /// No description provided for @sitNeedSupportStep3.
  ///
  /// In th, this message translates to:
  /// **'แบ่งปันเฉพาะสิ่งที่คุณสบายใจ'**
  String get sitNeedSupportStep3;

  /// No description provided for @sitSupporting.
  ///
  /// In th, this message translates to:
  /// **'ฉันอยู่ข้างใครบางคน'**
  String get sitSupporting;

  /// No description provided for @sitSupportingBody.
  ///
  /// In th, this message translates to:
  /// **'คุณกำลังดูแลหรือช่วยเหลือใครสักคน'**
  String get sitSupportingBody;

  /// No description provided for @sitSupportingLead.
  ///
  /// In th, this message translates to:
  /// **'คนที่ไว้ใจกัน ช่วยกันในเรื่องที่ทำได้จริง'**
  String get sitSupportingLead;

  /// No description provided for @sitSupportingStep1.
  ///
  /// In th, this message translates to:
  /// **'ถามเขาว่าอะไรจะช่วยได้ แทนการเดาเอง'**
  String get sitSupportingStep1;

  /// No description provided for @sitSupportingStep2.
  ///
  /// In th, this message translates to:
  /// **'แบ่งงานกับคนอื่น จะได้ไม่มีใครแบกไว้คนเดียว'**
  String get sitSupportingStep2;

  /// No description provided for @sitSupportingStep3.
  ///
  /// In th, this message translates to:
  /// **'ดูแลตัวเองด้วย'**
  String get sitSupportingStep3;

  /// No description provided for @sitPreparing.
  ///
  /// In th, this message translates to:
  /// **'ฉันอยากเตรียมตัวไว้'**
  String get sitPreparing;

  /// No description provided for @sitPreparingBody.
  ///
  /// In th, this message translates to:
  /// **'จัดเก็บความต้องการ เอกสาร และคนที่ติดต่อได้'**
  String get sitPreparingBody;

  /// No description provided for @sitPreparingLead.
  ///
  /// In th, this message translates to:
  /// **'เตรียมสิ่งสำคัญไว้ ตามจังหวะของคุณ'**
  String get sitPreparingLead;

  /// No description provided for @sitPreparingStep1.
  ///
  /// In th, this message translates to:
  /// **'เลือกคนที่ติดต่อได้เมื่อมีเหตุฉุกเฉิน'**
  String get sitPreparingStep1;

  /// No description provided for @sitPreparingStep2.
  ///
  /// In th, this message translates to:
  /// **'เก็บเอกสารสำคัญสักฉบับไว้ในที่ที่หาเจอ'**
  String get sitPreparingStep2;

  /// No description provided for @sitPreparingStep3.
  ///
  /// In th, this message translates to:
  /// **'จดสิ่งที่สำคัญกับคุณเรื่องการดูแล'**
  String get sitPreparingStep3;

  /// No description provided for @sitBereaved.
  ///
  /// In th, this message translates to:
  /// **'เราเพิ่งสูญเสียคนสำคัญ'**
  String get sitBereaved;

  /// No description provided for @sitBereavedBody.
  ///
  /// In th, this message translates to:
  /// **'ช่วยเรื่องที่ต้องจัดการ และเป็นกำลังใจหลังการสูญเสีย'**
  String get sitBereavedBody;

  /// No description provided for @sitBereavedLead.
  ///
  /// In th, this message translates to:
  /// **'คุณไม่ต้องจัดการทุกอย่างคนเดียว'**
  String get sitBereavedLead;

  /// No description provided for @sitBereavedStep1.
  ///
  /// In th, this message translates to:
  /// **'มีไม่กี่เรื่องที่เร่งด่วน เรื่องอื่นรอได้'**
  String get sitBereavedStep1;

  /// No description provided for @sitBereavedStep2.
  ///
  /// In th, this message translates to:
  /// **'ให้คนที่ไว้ใจช่วยรับไปทำสักเรื่อง'**
  String get sitBereavedStep2;

  /// No description provided for @sitBereavedStep3.
  ///
  /// In th, this message translates to:
  /// **'ได้คุยกับใครสักคนก็ช่วยได้ เมื่อคุณพร้อม'**
  String get sitBereavedStep3;

  /// No description provided for @startFirstSteps.
  ///
  /// In th, this message translates to:
  /// **'เริ่มจากตรงนี้'**
  String get startFirstSteps;

  /// No description provided for @startNotSaved.
  ///
  /// In th, this message translates to:
  /// **'หน้านี้ยังไม่บันทึกอะไร เมื่อมีบัญชีแล้ว เฉพาะคนที่คุณเลือกเท่านั้นที่เห็นสิ่งที่คุณเพิ่ม'**
  String get startNotSaved;

  /// No description provided for @startSave.
  ///
  /// In th, this message translates to:
  /// **'สร้างบัญชีเพื่อบันทึกและแบ่งปัน'**
  String get startSave;

  /// No description provided for @startOtherSituation.
  ///
  /// In th, this message translates to:
  /// **'เรื่องอื่น'**
  String get startOtherSituation;

  /// No description provided for @nextCircle.
  ///
  /// In th, this message translates to:
  /// **'วงของคุณ'**
  String get nextCircle;

  /// No description provided for @nextCircleBody.
  ///
  /// In th, this message translates to:
  /// **'ดูว่าใครอยู่ข้างคุณ และชวนคนที่ไว้ใจ'**
  String get nextCircleBody;

  /// No description provided for @nextAsk.
  ///
  /// In th, this message translates to:
  /// **'ตอนนี้อะไรจะช่วยได้'**
  String get nextAsk;

  /// No description provided for @nextAskBody.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มเรื่องเล็กๆ ที่มีคนรับไปช่วยได้'**
  String get nextAskBody;

  /// No description provided for @nextPrivacy.
  ///
  /// In th, this message translates to:
  /// **'ใครเห็นอะไร'**
  String get nextPrivacy;

  /// No description provided for @nextPrivacyBody.
  ///
  /// In th, this message translates to:
  /// **'เลือกว่าแต่ละคนเห็นอะไรได้บ้าง'**
  String get nextPrivacyBody;

  /// No description provided for @nextHelping.
  ///
  /// In th, this message translates to:
  /// **'คนที่คุณช่วยอยู่'**
  String get nextHelping;

  /// No description provided for @nextHelpingBody.
  ///
  /// In th, this message translates to:
  /// **'ดูวงของเขา และเรื่องที่เขาขอให้ช่วย'**
  String get nextHelpingBody;

  /// No description provided for @nextGuidance.
  ///
  /// In th, this message translates to:
  /// **'แนวทางที่ช่วยได้'**
  String get nextGuidance;

  /// No description provided for @nextGuidanceBody.
  ///
  /// In th, this message translates to:
  /// **'วิธีง่ายๆ ในการอยู่ข้างใครสักคน'**
  String get nextGuidanceBody;

  /// No description provided for @nextOwnCircle.
  ///
  /// In th, this message translates to:
  /// **'คนที่ช่วยคุณได้'**
  String get nextOwnCircle;

  /// No description provided for @nextOwnCircleBody.
  ///
  /// In th, this message translates to:
  /// **'การดูแลง่ายขึ้นเมื่อมีคนช่วยกัน'**
  String get nextOwnCircleBody;

  /// No description provided for @nextContact.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มคนที่ติดต่อได้'**
  String get nextContact;

  /// No description provided for @nextContactBody.
  ///
  /// In th, this message translates to:
  /// **'คนที่โทรหาได้เมื่อมีอะไรเกิดขึ้น'**
  String get nextContactBody;

  /// No description provided for @nextDocument.
  ///
  /// In th, this message translates to:
  /// **'เก็บเอกสารสำคัญ'**
  String get nextDocument;

  /// No description provided for @nextDocumentBody.
  ///
  /// In th, this message translates to:
  /// **'มีแค่คุณที่เห็น จนกว่าคุณจะแบ่งปัน'**
  String get nextDocumentBody;

  /// No description provided for @nextWishes.
  ///
  /// In th, this message translates to:
  /// **'จดสิ่งที่สำคัญกับคุณ'**
  String get nextWishes;

  /// No description provided for @nextWishesBody.
  ///
  /// In th, this message translates to:
  /// **'ความต้องการเรื่องการดูแล ตามจังหวะของคุณ'**
  String get nextWishesBody;

  /// No description provided for @nextAttention.
  ///
  /// In th, this message translates to:
  /// **'เรื่องที่ต้องดูตอนนี้'**
  String get nextAttention;

  /// No description provided for @nextAttentionBody.
  ///
  /// In th, this message translates to:
  /// **'อะไรเร่งด่วน และอะไรรอได้'**
  String get nextAttentionBody;

  /// No description provided for @nextAskSomeone.
  ///
  /// In th, this message translates to:
  /// **'ขอให้ใครสักคนช่วย'**
  String get nextAskSomeone;

  /// No description provided for @nextAskSomeoneBody.
  ///
  /// In th, this message translates to:
  /// **'ให้คนที่ไว้ใจช่วยรับไปทำสักเรื่อง'**
  String get nextAskSomeoneBody;

  /// No description provided for @nextSupport.
  ///
  /// In th, this message translates to:
  /// **'กำลังใจสำหรับคุณ'**
  String get nextSupport;

  /// No description provided for @nextSupportBody.
  ///
  /// In th, this message translates to:
  /// **'คุยกับใครสักคน เมื่อคุณพร้อม'**
  String get nextSupportBody;

  /// No description provided for @homeWhoSees.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่คุณเพิ่มเป็นของคุณคนเดียว จนกว่าคุณจะแบ่งปันกับใคร'**
  String get homeWhoSees;

  /// No description provided for @homeChangeSituation.
  ///
  /// In th, this message translates to:
  /// **'ฉันมาด้วยเรื่องอื่น'**
  String get homeChangeSituation;

  /// No description provided for @spaceWhoSees.
  ///
  /// In th, this message translates to:
  /// **'เฉพาะคนที่คุณเลือกเท่านั้นที่เห็นส่วนนี้'**
  String get spaceWhoSees;

  /// No description provided for @spaceContacts.
  ///
  /// In th, this message translates to:
  /// **'คนที่ไว้ใจ และสิ่งที่แบ่งปัน'**
  String get spaceContacts;

  /// No description provided for @spaceLater.
  ///
  /// In th, this message translates to:
  /// **'เมื่อคุณพร้อม'**
  String get spaceLater;

  /// No description provided for @inviteCodeLabel.
  ///
  /// In th, this message translates to:
  /// **'รหัสเชิญ'**
  String get inviteCodeLabel;

  /// No description provided for @inviteJoining.
  ///
  /// In th, this message translates to:
  /// **'คุณกำลังเข้าร่วมแผนของ {patient} ในฐานะ{relation}'**
  String inviteJoining(String patient, String relation);

  /// No description provided for @fieldName.
  ///
  /// In th, this message translates to:
  /// **'ชื่อ'**
  String get fieldName;

  /// No description provided for @fieldEmail.
  ///
  /// In th, this message translates to:
  /// **'อีเมล'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In th, this message translates to:
  /// **'รหัสผ่าน'**
  String get fieldPassword;

  /// No description provided for @fieldConfirmPassword.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันรหัสผ่าน'**
  String get fieldConfirmPassword;

  /// No description provided for @fieldNewPassword.
  ///
  /// In th, this message translates to:
  /// **'รหัสผ่านใหม่'**
  String get fieldNewPassword;

  /// No description provided for @fieldRelation.
  ///
  /// In th, this message translates to:
  /// **'ความสัมพันธ์'**
  String get fieldRelation;

  /// No description provided for @fieldRelationHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น ลูกสาว คู่ชีวิต'**
  String get fieldRelationHint;

  /// No description provided for @showPassword.
  ///
  /// In th, this message translates to:
  /// **'แสดงรหัสผ่าน'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In th, this message translates to:
  /// **'ซ่อนรหัสผ่าน'**
  String get hidePassword;

  /// No description provided for @errEmail.
  ///
  /// In th, this message translates to:
  /// **'กรุณาใส่อีเมลให้ถูกต้อง'**
  String get errEmail;

  /// No description provided for @errRequired.
  ///
  /// In th, this message translates to:
  /// **'กรุณากรอกช่องนี้'**
  String get errRequired;

  /// No description provided for @errPasswordShort.
  ///
  /// In th, this message translates to:
  /// **'รหัสผ่านอย่างน้อย 8 ตัวอักษร'**
  String get errPasswordShort;

  /// No description provided for @errPasswordMismatch.
  ///
  /// In th, this message translates to:
  /// **'รหัสผ่านไม่ตรงกัน'**
  String get errPasswordMismatch;

  /// No description provided for @authEmailTaken.
  ///
  /// In th, this message translates to:
  /// **'อีเมลนี้มีบัญชีแล้ว ลองเข้าสู่ระบบ'**
  String get authEmailTaken;

  /// No description provided for @authWrongCredentials.
  ///
  /// In th, this message translates to:
  /// **'อีเมลหรือรหัสผ่านไม่ถูกต้อง'**
  String get authWrongCredentials;

  /// No description provided for @authUnknownEmail.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบบัญชีของอีเมลนี้'**
  String get authUnknownEmail;

  /// No description provided for @authInvalidInvite.
  ///
  /// In th, this message translates to:
  /// **'รหัสเชิญไม่ถูกต้องหรือถูกใช้ไปแล้ว'**
  String get authInvalidInvite;

  /// No description provided for @forgotPassword.
  ///
  /// In th, this message translates to:
  /// **'ลืมรหัสผ่าน?'**
  String get forgotPassword;

  /// No description provided for @forgotTitle.
  ///
  /// In th, this message translates to:
  /// **'ตั้งรหัสผ่านใหม่'**
  String get forgotTitle;

  /// No description provided for @forgotIntro.
  ///
  /// In th, this message translates to:
  /// **'ใส่อีเมลที่ใช้สมัคร'**
  String get forgotIntro;

  /// No description provided for @resetSubmit.
  ///
  /// In th, this message translates to:
  /// **'ตั้งรหัสผ่านใหม่'**
  String get resetSubmit;

  /// No description provided for @resetDone.
  ///
  /// In th, this message translates to:
  /// **'ตั้งรหัสผ่านใหม่แล้ว เข้าสู่ระบบได้เลย'**
  String get resetDone;

  /// No description provided for @backToSignIn.
  ///
  /// In th, this message translates to:
  /// **'กลับไปหน้าเข้าสู่ระบบ'**
  String get backToSignIn;

  /// No description provided for @homeGreeting.
  ///
  /// In th, this message translates to:
  /// **'สวัสดี {name}'**
  String homeGreeting(String name);

  /// No description provided for @homePlanEyebrow.
  ///
  /// In th, this message translates to:
  /// **'แผนปัจจุบัน'**
  String get homePlanEyebrow;

  /// No description provided for @homeSeePlan.
  ///
  /// In th, this message translates to:
  /// **'ดูแผนทั้งหมด'**
  String get homeSeePlan;

  /// No description provided for @homeTodoTitle.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่ยังเหลือ'**
  String get homeTodoTitle;

  /// No description provided for @homeTodoCount.
  ///
  /// In th, this message translates to:
  /// **'เหลือ {count} รายการ'**
  String homeTodoCount(String count);

  /// No description provided for @homeAllDone.
  ///
  /// In th, this message translates to:
  /// **'ทำครบทุกข้อแล้ว\nกลับมาทบทวนแผนได้ทุกเมื่อ'**
  String get homeAllDone;

  /// No description provided for @noPlan.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีแผน\nตอบคำถามเพื่อสร้างแผน'**
  String get noPlan;

  /// No description provided for @planProgress.
  ///
  /// In th, this message translates to:
  /// **'เสร็จ {done}/{total}'**
  String planProgress(String done, String total);

  /// No description provided for @planRenewOn.
  ///
  /// In th, this message translates to:
  /// **'ทบทวนอีกครั้ง {date}'**
  String planRenewOn(String date);

  /// No description provided for @renewTitle.
  ///
  /// In th, this message translates to:
  /// **'ถึงเวลาทบทวนแผน'**
  String get renewTitle;

  /// No description provided for @renewBody.
  ///
  /// In th, this message translates to:
  /// **'แผนนี้ทำไว้เมื่อ {date} ชีวิตเปลี่ยนไปได้ใน 5 ปี ลองตอบคำถามอีกครั้ง'**
  String renewBody(String date);

  /// No description provided for @renewStart.
  ///
  /// In th, this message translates to:
  /// **'ทบทวนแผน'**
  String get renewStart;

  /// No description provided for @renewCardTitle.
  ///
  /// In th, this message translates to:
  /// **'ทบทวนทุก 5 ปี'**
  String get renewCardTitle;

  /// No description provided for @renewCardBody.
  ///
  /// In th, this message translates to:
  /// **'ทำเมื่อ {created} • ทบทวนครั้งถัดไป {renew}'**
  String renewCardBody(String created, String renew);

  /// No description provided for @renewSave.
  ///
  /// In th, this message translates to:
  /// **'ใช้แผนใหม่นี้'**
  String get renewSave;

  /// No description provided for @renewSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกแผนใหม่แล้ว'**
  String get renewSaved;

  /// No description provided for @serviceLawyer.
  ///
  /// In th, this message translates to:
  /// **'ทนายช่วยทำพินัยกรรม'**
  String get serviceLawyer;

  /// No description provided for @serviceCleaning.
  ///
  /// In th, this message translates to:
  /// **'ทำความสะอาดและจัดการของ'**
  String get serviceCleaning;

  /// No description provided for @serviceOrganize.
  ///
  /// In th, this message translates to:
  /// **'จัดการทุกเรื่องให้'**
  String get serviceOrganize;

  /// No description provided for @serviceConfirmBody.
  ///
  /// In th, this message translates to:
  /// **'ทีมของเราจะโทรกลับภายใน 1 วันทำการเพื่อคุยรายละเอียดและค่าใช้จ่าย'**
  String get serviceConfirmBody;

  /// No description provided for @serviceConfirm.
  ///
  /// In th, this message translates to:
  /// **'ให้ทีมโทรหา'**
  String get serviceConfirm;

  /// No description provided for @serviceSent.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอแล้ว ทีมจะติดต่อกลับ'**
  String get serviceSent;

  /// No description provided for @livingWillTitle.
  ///
  /// In th, this message translates to:
  /// **'Living Will'**
  String get livingWillTitle;

  /// No description provided for @lwWhatTitle.
  ///
  /// In th, this message translates to:
  /// **'Living Will คืออะไร'**
  String get lwWhatTitle;

  /// No description provided for @lwWhatBody.
  ///
  /// In th, this message translates to:
  /// **'หนังสือแสดงเจตนาไม่รับการรักษาที่เพียงยืดการตาย (มาตรา 12 พ.ร.บ.สุขภาพแห่งชาติ พ.ศ. 2550)'**
  String get lwWhatBody;

  /// No description provided for @lwPoint1.
  ///
  /// In th, this message translates to:
  /// **'อายุ 18 ปีขึ้นไป มีสติสัมปชัญญะสมบูรณ์'**
  String get lwPoint1;

  /// No description provided for @lwPoint2.
  ///
  /// In th, this message translates to:
  /// **'เลือกได้ว่าไม่รับการรักษาใด เช่น ท่อช่วยหายใจ'**
  String get lwPoint2;

  /// No description provided for @lwPoint3.
  ///
  /// In th, this message translates to:
  /// **'ยังได้รับการดูแลบรรเทาอาการ'**
  String get lwPoint3;

  /// No description provided for @lwPoint4.
  ///
  /// In th, this message translates to:
  /// **'แก้ไขได้ตลอด'**
  String get lwPoint4;

  /// No description provided for @lwNotLastWill.
  ///
  /// In th, this message translates to:
  /// **'เป็นเรื่องการรักษา ไม่ใช่การแบ่งทรัพย์สิน'**
  String get lwNotLastWill;

  /// No description provided for @lwMakeTitle.
  ///
  /// In th, this message translates to:
  /// **'ทำ e-Living Will ออนไลน์'**
  String get lwMakeTitle;

  /// No description provided for @lwMakeBody.
  ///
  /// In th, this message translates to:
  /// **'ระบบทางการของ สช. ยืนยันตัวตนด้วย ThaiID'**
  String get lwMakeBody;

  /// No description provided for @lwOpen.
  ///
  /// In th, this message translates to:
  /// **'เปิด Thai e-Living Will'**
  String get lwOpen;

  /// No description provided for @lwTellTitle.
  ///
  /// In th, this message translates to:
  /// **'บอกคนที่รับผิดชอบดูแลคุณ'**
  String get lwTellTitle;

  /// No description provided for @lwTellBody.
  ///
  /// In th, this message translates to:
  /// **'จากนั้นทีมเราช่วยเรื่อง'**
  String get lwTellBody;

  /// No description provided for @lwTellFuneral.
  ///
  /// In th, this message translates to:
  /// **'งานศพตามที่คุณเลือกไว้'**
  String get lwTellFuneral;

  /// No description provided for @lwTellWill.
  ///
  /// In th, this message translates to:
  /// **'พินัยกรรมและการติดต่อทนาย'**
  String get lwTellWill;

  /// No description provided for @lwTellOrganize.
  ///
  /// In th, this message translates to:
  /// **'จัดการบ้านและข้าวของ'**
  String get lwTellOrganize;

  /// No description provided for @teamPhoneLabel.
  ///
  /// In th, this message translates to:
  /// **'โทร'**
  String get teamPhoneLabel;

  /// No description provided for @teamLineLabel.
  ///
  /// In th, this message translates to:
  /// **'LINE'**
  String get teamLineLabel;

  /// No description provided for @lwMarkDone.
  ///
  /// In th, this message translates to:
  /// **'ฉันทำ e-Living Will แล้ว'**
  String get lwMarkDone;

  /// No description provided for @lwMarkDoneNote.
  ///
  /// In th, this message translates to:
  /// **'มิตรเชื่อตามที่คุณแจ้ง และไม่ได้ตรวจสอบ'**
  String get lwMarkDoneNote;

  /// No description provided for @lwStatusTitle.
  ///
  /// In th, this message translates to:
  /// **'สถานะตอนนี้'**
  String get lwStatusTitle;

  /// No description provided for @lwOpenedOn.
  ///
  /// In th, this message translates to:
  /// **'คุณเปิดเว็บไซต์ทางการเมื่อ {date} มิตรไม่เห็นว่าคุณทำอะไรที่นั่น'**
  String lwOpenedOn(String date);

  /// No description provided for @lwReported.
  ///
  /// In th, this message translates to:
  /// **'คุณแจ้งว่าทำแล้ว มิตรไม่ได้ตรวจกับระบบทางการ จึงไม่ได้แสดงว่าเอกสารมีผลแล้ว'**
  String get lwReported;

  /// No description provided for @lwTellSomeone.
  ///
  /// In th, this message translates to:
  /// **'ถ้าต้องการ บอกคนที่คุณไว้ใจว่าคุณทำไว้แล้ว และหาได้ที่ไหน'**
  String get lwTellSomeone;

  /// No description provided for @lwNotAdvice.
  ///
  /// In th, this message translates to:
  /// **'มิตรให้ข้อมูลทั่วไป ไม่ใช่คำแนะนำทางการแพทย์หรือกฎหมาย'**
  String get lwNotAdvice;

  /// No description provided for @funeralTitle.
  ///
  /// In th, this message translates to:
  /// **'งานศพ'**
  String get funeralTitle;

  /// No description provided for @funeralArea.
  ///
  /// In th, this message translates to:
  /// **'พื้นที่จัดงาน'**
  String get funeralArea;

  /// No description provided for @funeralReplaceNote.
  ///
  /// In th, this message translates to:
  /// **'ถ้าร้านที่เลือกอยู่ไกลจากพื้นที่เกิน {km} กม. เราจะเปลี่ยนเป็นร้านพันธมิตรใกล้พื้นที่ในราคาใกล้เคียงกัน'**
  String funeralReplaceNote(String km);

  /// No description provided for @kindTemple.
  ///
  /// In th, this message translates to:
  /// **'วัด / ศาสนสถาน'**
  String get kindTemple;

  /// No description provided for @kindCoffin.
  ///
  /// In th, this message translates to:
  /// **'โลงศพและบริการรับศพ'**
  String get kindCoffin;

  /// No description provided for @kindFlower.
  ///
  /// In th, this message translates to:
  /// **'ดอกไม้'**
  String get kindFlower;

  /// No description provided for @kindFood.
  ///
  /// In th, this message translates to:
  /// **'อาหาร'**
  String get kindFood;

  /// No description provided for @vendorWhere.
  ///
  /// In th, this message translates to:
  /// **'{area} • {km} กม.'**
  String vendorWhere(String area, String km);

  /// No description provided for @mayBeReplaced.
  ///
  /// In th, this message translates to:
  /// **'อาจเปลี่ยนเป็นร้านใกล้กว่า'**
  String get mayBeReplaced;

  /// No description provided for @funeralSummary.
  ///
  /// In th, this message translates to:
  /// **'สรุปค่าใช้จ่าย'**
  String get funeralSummary;

  /// No description provided for @funeralPickAll.
  ///
  /// In th, this message translates to:
  /// **'เลือกให้ครบทั้ง 4 หมวดก่อนชำระเงิน'**
  String get funeralPickAll;

  /// No description provided for @funeralPickNow.
  ///
  /// In th, this message translates to:
  /// **'เลือกบริการ'**
  String get funeralPickNow;

  /// No description provided for @funeralGoPay.
  ///
  /// In th, this message translates to:
  /// **'ไปชำระเงิน'**
  String get funeralGoPay;

  /// No description provided for @funeralSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกตัวเลือกแล้ว'**
  String get funeralSaved;

  /// No description provided for @funeralPaidTitle.
  ///
  /// In th, this message translates to:
  /// **'ชำระเงินแล้ว'**
  String get funeralPaidTitle;

  /// No description provided for @funeralPaidBody.
  ///
  /// In th, this message translates to:
  /// **'ชำระเมื่อ {date} ผ่าน {method}'**
  String funeralPaidBody(String date, String method);

  /// No description provided for @funeralPaidChange.
  ///
  /// In th, this message translates to:
  /// **'ต้องการเปลี่ยนแปลง ติดต่อทีมของเรา'**
  String get funeralPaidChange;

  /// No description provided for @paymentRef.
  ///
  /// In th, this message translates to:
  /// **'เลขอ้างอิง'**
  String get paymentRef;

  /// No description provided for @payTitle.
  ///
  /// In th, this message translates to:
  /// **'ชำระเงิน'**
  String get payTitle;

  /// No description provided for @payMethod.
  ///
  /// In th, this message translates to:
  /// **'วิธีชำระเงิน'**
  String get payMethod;

  /// No description provided for @payVia2c2p.
  ///
  /// In th, this message translates to:
  /// **'ดำเนินการผ่าน 2C2P'**
  String get payVia2c2p;

  /// No description provided for @payCard.
  ///
  /// In th, this message translates to:
  /// **'บัตรเครดิต / เดบิต'**
  String get payCard;

  /// No description provided for @payPromptPay.
  ///
  /// In th, this message translates to:
  /// **'พร้อมเพย์'**
  String get payPromptPay;

  /// No description provided for @payCardBody.
  ///
  /// In th, this message translates to:
  /// **'กรอกบัตรบนหน้าชำระเงินที่ปลอดภัยของ 2C2P แอปไม่เห็นเลขบัตร'**
  String get payCardBody;

  /// No description provided for @payPromptPayBody.
  ///
  /// In th, this message translates to:
  /// **'สแกน QR ด้วยแอปธนาคารใดก็ได้'**
  String get payPromptPayBody;

  /// No description provided for @payAmount.
  ///
  /// In th, this message translates to:
  /// **'ชำระ {amount}'**
  String payAmount(String amount);

  /// No description provided for @payScanTitle.
  ///
  /// In th, this message translates to:
  /// **'สแกนเพื่อชำระ'**
  String get payScanTitle;

  /// No description provided for @payScanBody.
  ///
  /// In th, this message translates to:
  /// **'เปิดแอปธนาคาร แล้วสแกน QR พร้อมเพย์'**
  String get payScanBody;

  /// No description provided for @payCardTitle.
  ///
  /// In th, this message translates to:
  /// **'ชำระด้วยบัตร'**
  String get payCardTitle;

  /// No description provided for @payCardPending.
  ///
  /// In th, this message translates to:
  /// **'ทำรายการบนหน้า 2C2P ให้เสร็จ แล้วกลับมาตรวจสอบ'**
  String get payCardPending;

  /// No description provided for @payCheck.
  ///
  /// In th, this message translates to:
  /// **'ตรวจสอบการชำระเงิน'**
  String get payCheck;

  /// No description provided for @payReopen.
  ///
  /// In th, this message translates to:
  /// **'เปิดหน้า 2C2P อีกครั้ง'**
  String get payReopen;

  /// No description provided for @payOtherMethod.
  ///
  /// In th, this message translates to:
  /// **'เปลี่ยนวิธีชำระ'**
  String get payOtherMethod;

  /// No description provided for @payNotYet.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้รับการชำระเงิน'**
  String get payNotYet;

  /// No description provided for @backToPlan.
  ///
  /// In th, this message translates to:
  /// **'กลับไปที่แผน'**
  String get backToPlan;

  /// No description provided for @documentsTitle.
  ///
  /// In th, this message translates to:
  /// **'เอกสารและข้อความ'**
  String get documentsTitle;

  /// No description provided for @filesTitle.
  ///
  /// In th, this message translates to:
  /// **'ไฟล์'**
  String get filesTitle;

  /// No description provided for @filesEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีไฟล์\nกดอัปโหลดเพื่อเพิ่ม'**
  String get filesEmpty;

  /// No description provided for @fileUploaded.
  ///
  /// In th, this message translates to:
  /// **'อัปโหลด {name} แล้ว'**
  String fileUploaded(String name);

  /// No description provided for @deleteFileTitle.
  ///
  /// In th, this message translates to:
  /// **'ลบไฟล์นี้?'**
  String get deleteFileTitle;

  /// No description provided for @messagesTitle.
  ///
  /// In th, this message translates to:
  /// **'ข้อความถึงคนที่รัก'**
  String get messagesTitle;

  /// No description provided for @messagesEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีข้อความ\nเขียนถึงใครสักคนได้เลย'**
  String get messagesEmpty;

  /// No description provided for @messageNew.
  ///
  /// In th, this message translates to:
  /// **'เขียนข้อความ'**
  String get messageNew;

  /// No description provided for @messageEdit.
  ///
  /// In th, this message translates to:
  /// **'แก้ไขข้อความ'**
  String get messageEdit;

  /// No description provided for @messageTo.
  ///
  /// In th, this message translates to:
  /// **'ถึง {recipients}'**
  String messageTo(String recipients);

  /// No description provided for @messageRecipients.
  ///
  /// In th, this message translates to:
  /// **'ถึงใคร'**
  String get messageRecipients;

  /// No description provided for @messageRecipientsHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น ลูก ๆ, คุณมาลี'**
  String get messageRecipientsHint;

  /// No description provided for @messageBody.
  ///
  /// In th, this message translates to:
  /// **'ข้อความ'**
  String get messageBody;

  /// No description provided for @messageSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกข้อความแล้ว'**
  String get messageSaved;

  /// No description provided for @signOut.
  ///
  /// In th, this message translates to:
  /// **'ออกจากระบบ'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In th, this message translates to:
  /// **'ออกจากระบบ?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In th, this message translates to:
  /// **'แผนของคุณยังอยู่ เข้าสู่ระบบอีกครั้งได้ทุกเมื่อ'**
  String get signOutBody;

  /// No description provided for @familyOf.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัวของ {name}'**
  String familyOf(String name);

  /// No description provided for @familiesTitle.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัว'**
  String get familiesTitle;

  /// No description provided for @manageFamily.
  ///
  /// In th, this message translates to:
  /// **'จัดการครอบครัว'**
  String get manageFamily;

  /// No description provided for @familyAdd.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มสมาชิกครอบครัว'**
  String get familyAdd;

  /// No description provided for @familyInvite.
  ///
  /// In th, this message translates to:
  /// **'สร้างรหัสเชิญ'**
  String get familyInvite;

  /// No description provided for @familyEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีสมาชิก\nเพิ่มคนที่คุณไว้ใจ'**
  String get familyEmpty;

  /// No description provided for @familyCodeTitle.
  ///
  /// In th, this message translates to:
  /// **'รหัสเชิญของ {name}'**
  String familyCodeTitle(String name);

  /// No description provided for @familyCodeBody.
  ///
  /// In th, this message translates to:
  /// **'ส่งรหัสนี้ให้เขา แล้วให้เลือก \"สมาชิกครอบครัว\" ตอนเปิดแอป'**
  String get familyCodeBody;

  /// No description provided for @familyJoined.
  ///
  /// In th, this message translates to:
  /// **'เข้าร่วมแล้ว'**
  String get familyJoined;

  /// No description provided for @familyPending.
  ///
  /// In th, this message translates to:
  /// **'รอสมัคร'**
  String get familyPending;

  /// No description provided for @familyHomeTitle.
  ///
  /// In th, this message translates to:
  /// **'แผนของ {name}'**
  String familyHomeTitle(String name);

  /// No description provided for @familyPlace.
  ///
  /// In th, this message translates to:
  /// **'สถานที่จัดงาน'**
  String get familyPlace;

  /// No description provided for @familyCompany.
  ///
  /// In th, this message translates to:
  /// **'บริษัทที่ดูแลร่าง'**
  String get familyCompany;

  /// No description provided for @familyNotChosen.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้เลือก'**
  String get familyNotChosen;

  /// No description provided for @familyArea.
  ///
  /// In th, this message translates to:
  /// **'พื้นที่'**
  String get familyArea;

  /// No description provided for @familyPhone.
  ///
  /// In th, this message translates to:
  /// **'โทร'**
  String get familyPhone;

  /// No description provided for @familyPaid.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยชำระค่าใช้จ่ายไว้แล้ว'**
  String get familyPaid;

  /// No description provided for @familyNotPaid.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้ชำระค่าใช้จ่าย'**
  String get familyNotPaid;

  /// No description provided for @passingTitle.
  ///
  /// In th, this message translates to:
  /// **'แจ้งทีมเมื่อผู้ป่วยเสียชีวิต'**
  String get passingTitle;

  /// No description provided for @passingBody.
  ///
  /// In th, this message translates to:
  /// **'ทีมจะโทรยืนยันก่อนเริ่มทุกอย่าง'**
  String get passingBody;

  /// No description provided for @passingNotify.
  ///
  /// In th, this message translates to:
  /// **'แจ้งทีม'**
  String get passingNotify;

  /// No description provided for @passingConfirmTitle.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันการแจ้ง'**
  String get passingConfirmTitle;

  /// No description provided for @passingConfirmBody.
  ///
  /// In th, this message translates to:
  /// **'ทีมของเราจะโทรหาคุณเพื่อยืนยันและเริ่มดำเนินการ'**
  String get passingConfirmBody;

  /// No description provided for @passingSent.
  ///
  /// In th, this message translates to:
  /// **'แจ้งทีมแล้ว'**
  String get passingSent;

  /// No description provided for @brandName.
  ///
  /// In th, this message translates to:
  /// **'มิตร — Mitr'**
  String get brandName;

  /// No description provided for @titleJoin.
  ///
  /// In th, this message translates to:
  /// **'เข้าร่วม'**
  String get titleJoin;

  /// No description provided for @titleForgot.
  ///
  /// In th, this message translates to:
  /// **'ลืมรหัสผ่าน'**
  String get titleForgot;

  /// No description provided for @chatTitle.
  ///
  /// In th, this message translates to:
  /// **'มิตร'**
  String get chatTitle;

  /// No description provided for @chatTypeHint.
  ///
  /// In th, this message translates to:
  /// **'พิมพ์ข้อความ…'**
  String get chatTypeHint;

  /// No description provided for @chatSend.
  ///
  /// In th, this message translates to:
  /// **'ส่ง'**
  String get chatSend;

  /// No description provided for @chatNote.
  ///
  /// In th, this message translates to:
  /// **'มิตรให้ข้อมูลทั่วไป ไม่ใช่คำแนะนำทางการแพทย์หรือกฎหมาย ปรึกษาแพทย์ก่อนตัดสินใจเรื่องการรักษา'**
  String get chatNote;

  /// No description provided for @chatStartOver.
  ///
  /// In th, this message translates to:
  /// **'เริ่มคุยใหม่'**
  String get chatStartOver;

  /// No description provided for @chatStartOverBody.
  ///
  /// In th, this message translates to:
  /// **'ลบบทสนทนานี้และเริ่มใหม่ แผนที่บันทึกไว้แล้วจะยังอยู่'**
  String get chatStartOverBody;

  /// No description provided for @chatAfterSignUp.
  ///
  /// In th, this message translates to:
  /// **'ใช้ได้หลังสมัครใช้งาน'**
  String get chatAfterSignUp;

  /// No description provided for @homeTalkTitle.
  ///
  /// In th, this message translates to:
  /// **'คุยกับมิตร'**
  String get homeTalkTitle;

  /// No description provided for @homeTalkButton.
  ///
  /// In th, this message translates to:
  /// **'เริ่มคุย'**
  String get homeTalkButton;

  /// No description provided for @chatMic.
  ///
  /// In th, this message translates to:
  /// **'พูด'**
  String get chatMic;

  /// No description provided for @chatMicStop.
  ///
  /// In th, this message translates to:
  /// **'หยุดฟัง'**
  String get chatMicStop;

  /// No description provided for @chatListening.
  ///
  /// In th, this message translates to:
  /// **'กำลังฟัง… พูดได้เลย'**
  String get chatListening;

  /// No description provided for @chatSpeakOn.
  ///
  /// In th, this message translates to:
  /// **'อ่านคำตอบออกเสียง'**
  String get chatSpeakOn;

  /// No description provided for @chatSpeakOff.
  ///
  /// In th, this message translates to:
  /// **'หยุดอ่านออกเสียง'**
  String get chatSpeakOff;

  /// No description provided for @chatVoiceUnavailable.
  ///
  /// In th, this message translates to:
  /// **'อุปกรณ์นี้ใช้เสียงไม่ได้ หรือยังไม่ได้อนุญาตไมโครโฟน พิมพ์แทนได้เลยค่ะ'**
  String get chatVoiceUnavailable;

  /// No description provided for @optParent.
  ///
  /// In th, this message translates to:
  /// **'พ่อหรือแม่'**
  String get optParent;

  /// No description provided for @therapyTitle.
  ///
  /// In th, this message translates to:
  /// **'ดูแลใจคนที่คุณรัก'**
  String get therapyTitle;

  /// No description provided for @therapyNone.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีการจอง\nหานักบำบัดให้คนที่คุณห่วงด้านล่าง'**
  String get therapyNone;

  /// No description provided for @therapyFind.
  ///
  /// In th, this message translates to:
  /// **'หานักบำบัด'**
  String get therapyFind;

  /// No description provided for @therapyForWho.
  ///
  /// In th, this message translates to:
  /// **'สำหรับใคร'**
  String get therapyForWho;

  /// No description provided for @fieldAge.
  ///
  /// In th, this message translates to:
  /// **'อายุ (ปี)'**
  String get fieldAge;

  /// No description provided for @errAge.
  ///
  /// In th, this message translates to:
  /// **'ใส่อายุ 1–110'**
  String get errAge;

  /// No description provided for @fieldHospital.
  ///
  /// In th, this message translates to:
  /// **'โรงพยาบาลที่คุณรักษา'**
  String get fieldHospital;

  /// No description provided for @fieldDistance.
  ///
  /// In th, this message translates to:
  /// **'อยู่ห่างจากโรงพยาบาลไม่เกิน'**
  String get fieldDistance;

  /// No description provided for @kmValue.
  ///
  /// In th, this message translates to:
  /// **'{km} กม.'**
  String kmValue(String km);

  /// No description provided for @fieldLanguage.
  ///
  /// In th, this message translates to:
  /// **'ภาษาที่ใช้คุย'**
  String get fieldLanguage;

  /// No description provided for @langThai.
  ///
  /// In th, this message translates to:
  /// **'ไทย'**
  String get langThai;

  /// No description provided for @langEnglish.
  ///
  /// In th, this message translates to:
  /// **'อังกฤษ'**
  String get langEnglish;

  /// No description provided for @griefFocus.
  ///
  /// In th, this message translates to:
  /// **'เชี่ยวชาญการรับมือกับการสูญเสีย'**
  String get griefFocus;

  /// No description provided for @therapySearch.
  ///
  /// In th, this message translates to:
  /// **'ค้นหา'**
  String get therapySearch;

  /// No description provided for @therapyResults.
  ///
  /// In th, this message translates to:
  /// **'ตรงกับความต้องการ {count} คน'**
  String therapyResults(String count);

  /// No description provided for @therapyNoResults.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบนักบำบัดในระยะนี้\nลองเพิ่มระยะทางหรือเปลี่ยนภาษา'**
  String get therapyNoResults;

  /// No description provided for @licenseLabel.
  ///
  /// In th, this message translates to:
  /// **'ใบอนุญาต {no}'**
  String licenseLabel(String no);

  /// No description provided for @perSession.
  ///
  /// In th, this message translates to:
  /// **'{price} / ครั้ง'**
  String perSession(String price);

  /// No description provided for @specChild.
  ///
  /// In th, this message translates to:
  /// **'เด็ก (ไม่เกิน 12 ปี)'**
  String get specChild;

  /// No description provided for @specTeen.
  ///
  /// In th, this message translates to:
  /// **'วัยรุ่น'**
  String get specTeen;

  /// No description provided for @specAdult.
  ///
  /// In th, this message translates to:
  /// **'ผู้ใหญ่'**
  String get specAdult;

  /// No description provided for @specElderly.
  ///
  /// In th, this message translates to:
  /// **'ผู้สูงอายุ'**
  String get specElderly;

  /// No description provided for @specGrief.
  ///
  /// In th, this message translates to:
  /// **'การสูญเสีย'**
  String get specGrief;

  /// No description provided for @specFamily.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัว'**
  String get specFamily;

  /// No description provided for @therapyBookTitle.
  ///
  /// In th, this message translates to:
  /// **'จองการบำบัด'**
  String get therapyBookTitle;

  /// No description provided for @therapySessions.
  ///
  /// In th, this message translates to:
  /// **'จำนวนครั้ง'**
  String get therapySessions;

  /// No description provided for @sessionsCount.
  ///
  /// In th, this message translates to:
  /// **'{n} ครั้ง'**
  String sessionsCount(String n);

  /// No description provided for @therapyWhen.
  ///
  /// In th, this message translates to:
  /// **'เริ่มเมื่อไร'**
  String get therapyWhen;

  /// No description provided for @modeNow.
  ///
  /// In th, this message translates to:
  /// **'จองวันตอนนี้'**
  String get modeNow;

  /// No description provided for @modeNowBody.
  ///
  /// In th, this message translates to:
  /// **'ครั้งแรกวันที่เลือก แล้วต่อเนื่องทุกสัปดาห์'**
  String get modeNowBody;

  /// No description provided for @modeAfter.
  ///
  /// In th, this message translates to:
  /// **'เริ่มหลังฉันจากไป'**
  String get modeAfter;

  /// No description provided for @modeAfterBody.
  ///
  /// In th, this message translates to:
  /// **'จองไว้ก่อน เมื่อครอบครัวแจ้งทีม นักบำบัดจะติดต่อ{name}เพื่อนัดครั้งแรก'**
  String modeAfterBody(String name);

  /// No description provided for @firstSession.
  ///
  /// In th, this message translates to:
  /// **'ครั้งแรก'**
  String get firstSession;

  /// No description provided for @pickDate.
  ///
  /// In th, this message translates to:
  /// **'เลือกวันครั้งแรก'**
  String get pickDate;

  /// No description provided for @therapySummary.
  ///
  /// In th, this message translates to:
  /// **'สรุปการบำบัด'**
  String get therapySummary;

  /// No description provided for @therapistLabel.
  ///
  /// In th, this message translates to:
  /// **'นักบำบัด'**
  String get therapistLabel;

  /// No description provided for @therapyStatusDraft.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ยืนยัน'**
  String get therapyStatusDraft;

  /// No description provided for @therapyStatusScheduled.
  ///
  /// In th, this message translates to:
  /// **'นัดแล้ว'**
  String get therapyStatusScheduled;

  /// No description provided for @therapyStatusWaiting.
  ///
  /// In th, this message translates to:
  /// **'รอเริ่มหลังจากไป'**
  String get therapyStatusWaiting;

  /// No description provided for @therapyStatusActive.
  ///
  /// In th, this message translates to:
  /// **'เริ่มแล้ว'**
  String get therapyStatusActive;

  /// No description provided for @therapyFor.
  ///
  /// In th, this message translates to:
  /// **'{name} ({relation}) กับ {therapist}'**
  String therapyFor(String name, String relation, String therapist);

  /// No description provided for @therapyDates.
  ///
  /// In th, this message translates to:
  /// **'นัด: {dates}'**
  String therapyDates(String dates);

  /// No description provided for @therapyWaitingBody.
  ///
  /// In th, this message translates to:
  /// **'เมื่อครอบครัวแจ้งทีม นักบำบัดจะติดต่อ{name}'**
  String therapyWaitingBody(String name);

  /// No description provided for @therapyPaid.
  ///
  /// In th, this message translates to:
  /// **'ดูการจองทั้งหมด'**
  String get therapyPaid;

  /// No description provided for @familyTherapyTitle.
  ///
  /// In th, this message translates to:
  /// **'การดูแลใจที่ผู้ป่วยจองไว้ให้'**
  String get familyTherapyTitle;

  /// No description provided for @funeralPrefsTitle.
  ///
  /// In th, this message translates to:
  /// **'งานแบบที่คุณต้องการ'**
  String get funeralPrefsTitle;

  /// No description provided for @prefReligion.
  ///
  /// In th, this message translates to:
  /// **'ศาสนา / พิธี'**
  String get prefReligion;

  /// No description provided for @prefTheme.
  ///
  /// In th, this message translates to:
  /// **'บรรยากาศงาน'**
  String get prefTheme;

  /// No description provided for @themeTraditional.
  ///
  /// In th, this message translates to:
  /// **'ตามประเพณี'**
  String get themeTraditional;

  /// No description provided for @themeSimple.
  ///
  /// In th, this message translates to:
  /// **'เรียบง่าย'**
  String get themeSimple;

  /// No description provided for @themeCelebration.
  ///
  /// In th, this message translates to:
  /// **'เฉลิมฉลองชีวิต'**
  String get themeCelebration;

  /// No description provided for @prefSong.
  ///
  /// In th, this message translates to:
  /// **'เพลงที่อยากให้เปิด'**
  String get prefSong;

  /// No description provided for @prefSongHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น ลาวดวงเดือน'**
  String get prefSongHint;

  /// No description provided for @prefFood.
  ///
  /// In th, this message translates to:
  /// **'อาหารเลี้ยงแขก'**
  String get prefFood;

  /// No description provided for @foodThai.
  ///
  /// In th, this message translates to:
  /// **'อาหารไทย'**
  String get foodThai;

  /// No description provided for @foodHalal.
  ///
  /// In th, this message translates to:
  /// **'ฮาลาล'**
  String get foodHalal;

  /// No description provided for @foodVegetarian.
  ///
  /// In th, this message translates to:
  /// **'เจ / มังสวิรัติ'**
  String get foodVegetarian;

  /// No description provided for @prefFlowers.
  ///
  /// In th, this message translates to:
  /// **'ดอกไม้'**
  String get prefFlowers;

  /// No description provided for @flowersWhite.
  ///
  /// In th, this message translates to:
  /// **'โทนขาว'**
  String get flowersWhite;

  /// No description provided for @flowersColourful.
  ///
  /// In th, this message translates to:
  /// **'หลากสี'**
  String get flowersColourful;

  /// No description provided for @prefCoffin.
  ///
  /// In th, this message translates to:
  /// **'โลงศพ'**
  String get prefCoffin;

  /// No description provided for @coffinSimple.
  ///
  /// In th, this message translates to:
  /// **'เรียบ'**
  String get coffinSimple;

  /// No description provided for @coffinCarved.
  ///
  /// In th, this message translates to:
  /// **'แกะสลัก'**
  String get coffinCarved;

  /// No description provided for @prefHospital.
  ///
  /// In th, this message translates to:
  /// **'โรงพยาบาลที่รับร่าง'**
  String get prefHospital;

  /// No description provided for @prefBudget.
  ///
  /// In th, this message translates to:
  /// **'งบประมาณ'**
  String get prefBudget;

  /// No description provided for @budgetLow.
  ///
  /// In th, this message translates to:
  /// **'ประหยัด'**
  String get budgetLow;

  /// No description provided for @budgetStandard.
  ///
  /// In th, this message translates to:
  /// **'มาตรฐาน'**
  String get budgetStandard;

  /// No description provided for @budgetPremium.
  ///
  /// In th, this message translates to:
  /// **'พิเศษ'**
  String get budgetPremium;

  /// No description provided for @prefBudgetLowNote.
  ///
  /// In th, this message translates to:
  /// **'มิตรจะจัดแพ็กเกจที่ตรงใจในราคาต่ำสุดให้ ปรับเปลี่ยนเองได้ทุกรายการ'**
  String get prefBudgetLowNote;

  /// No description provided for @prefsSave.
  ///
  /// In th, this message translates to:
  /// **'หาร้านที่ตรงใจ'**
  String get prefsSave;

  /// No description provided for @prefsEdit.
  ///
  /// In th, this message translates to:
  /// **'แก้ไข'**
  String get prefsEdit;

  /// No description provided for @packageTitle.
  ///
  /// In th, this message translates to:
  /// **'แพ็กเกจประหยัด'**
  String get packageTitle;

  /// No description provided for @packageBody.
  ///
  /// In th, this message translates to:
  /// **'ร้านที่ตรงใจและราคาต่ำสุดใกล้คุณ รวม {total}'**
  String packageBody(String total);

  /// No description provided for @packageUse.
  ///
  /// In th, this message translates to:
  /// **'ใช้แพ็กเกจนี้'**
  String get packageUse;

  /// No description provided for @bestFitFirst.
  ///
  /// In th, this message translates to:
  /// **'ตรงใจที่สุดก่อน'**
  String get bestFitFirst;

  /// No description provided for @fitsYou.
  ///
  /// In th, this message translates to:
  /// **'ตรงใจ'**
  String get fitsYou;

  /// No description provided for @titleTherapy.
  ///
  /// In th, this message translates to:
  /// **'ดูแลใจ'**
  String get titleTherapy;

  /// No description provided for @ratingReviews.
  ///
  /// In th, this message translates to:
  /// **'{rating} ({count} รีวิว)'**
  String ratingReviews(String rating, String count);

  /// No description provided for @yearsExp.
  ///
  /// In th, this message translates to:
  /// **'ประสบการณ์ {n} ปี'**
  String yearsExp(String n);

  /// No description provided for @sessionsDone.
  ///
  /// In th, this message translates to:
  /// **'ให้คำปรึกษาแล้ว {n} ครั้ง'**
  String sessionsDone(String n);

  /// No description provided for @aboutTherapist.
  ///
  /// In th, this message translates to:
  /// **'เกี่ยวกับ'**
  String get aboutTherapist;

  /// No description provided for @currentWork.
  ///
  /// In th, this message translates to:
  /// **'งานปัจจุบันและประสบการณ์'**
  String get currentWork;

  /// No description provided for @currentWorkLine.
  ///
  /// In th, this message translates to:
  /// **'{work} · ประสบการณ์ {years} ปี'**
  String currentWorkLine(String work, String years);

  /// No description provided for @education.
  ///
  /// In th, this message translates to:
  /// **'การศึกษา'**
  String get education;

  /// No description provided for @approaches.
  ///
  /// In th, this message translates to:
  /// **'ความเชี่ยวชาญและแนวทาง'**
  String get approaches;

  /// No description provided for @availability.
  ///
  /// In th, this message translates to:
  /// **'วันเวลาและสถานที่'**
  String get availability;

  /// No description provided for @callClinic.
  ///
  /// In th, this message translates to:
  /// **'โทรหาคลินิก'**
  String get callClinic;

  /// No description provided for @openMap.
  ///
  /// In th, this message translates to:
  /// **'เปิดแผนที่'**
  String get openMap;

  /// No description provided for @reviewsTitle.
  ///
  /// In th, this message translates to:
  /// **'รีวิวจากครอบครัว'**
  String get reviewsTitle;

  /// No description provided for @therapyWhoFirst.
  ///
  /// In th, this message translates to:
  /// **'บอกก่อนว่าจองให้ใคร'**
  String get therapyWhoFirst;

  /// No description provided for @reviewConfirm.
  ///
  /// In th, this message translates to:
  /// **'ตรวจสอบและยืนยัน'**
  String get reviewConfirm;

  /// No description provided for @confirmTitle.
  ///
  /// In th, this message translates to:
  /// **'ยืนยัน'**
  String get confirmTitle;

  /// No description provided for @confirmBody.
  ///
  /// In th, this message translates to:
  /// **'ทีมของเราจะโทรหาคุณภายใน 1 วันทำการเพื่อนัดเรื่องการชำระเงิน แอปไม่ตัดเงินใด ๆ'**
  String get confirmBody;

  /// No description provided for @confirmButton.
  ///
  /// In th, this message translates to:
  /// **'ยืนยัน'**
  String get confirmButton;

  /// No description provided for @confirmDone.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันแล้ว ทีมของเราจะโทรหาคุณ'**
  String get confirmDone;

  /// No description provided for @confirmedTitle.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันแล้ว'**
  String get confirmedTitle;

  /// No description provided for @confirmedBody.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันเมื่อ {date} ทีมของเราจะโทรหาคุณเรื่องการชำระเงิน'**
  String confirmedBody(String date);

  /// No description provided for @familyConfirmed.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยจัดการเรื่องนี้กับทีมของเราไว้แล้ว'**
  String get familyConfirmed;

  /// No description provided for @careTitle.
  ///
  /// In th, this message translates to:
  /// **'ศูนย์ดูแลครอบครัว'**
  String get careTitle;

  /// No description provided for @careFamily.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัว'**
  String get careFamily;

  /// No description provided for @careNoCoordinator.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีผู้ประสานงาน เลือกหนึ่งคนให้ดูแลงานแทนครอบครัว'**
  String get careNoCoordinator;

  /// No description provided for @careCoordinator.
  ///
  /// In th, this message translates to:
  /// **'ผู้ประสานงาน: {name}'**
  String careCoordinator(String name);

  /// No description provided for @careMembers.
  ///
  /// In th, this message translates to:
  /// **'เข้าร่วมแล้ว {joined} จาก {total} คน'**
  String careMembers(String joined, String total);

  /// No description provided for @careTasksOpen.
  ///
  /// In th, this message translates to:
  /// **'งานค้าง {count} รายการ'**
  String careTasksOpen(String count);

  /// No description provided for @tasksTitle.
  ///
  /// In th, this message translates to:
  /// **'งานของครอบครัว'**
  String get tasksTitle;

  /// No description provided for @tasksOpen.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่เสร็จ'**
  String get tasksOpen;

  /// No description provided for @tasksMine.
  ///
  /// In th, this message translates to:
  /// **'ของฉัน'**
  String get tasksMine;

  /// No description provided for @tasksDone.
  ///
  /// In th, this message translates to:
  /// **'เสร็จแล้ว'**
  String get tasksDone;

  /// No description provided for @tasksEmpty.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีงานในรายการนี้'**
  String get tasksEmpty;

  /// No description provided for @taskAdd.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มงาน'**
  String get taskAdd;

  /// No description provided for @taskEdit.
  ///
  /// In th, this message translates to:
  /// **'แก้ไขงาน'**
  String get taskEdit;

  /// No description provided for @taskTitleLabel.
  ///
  /// In th, this message translates to:
  /// **'ต้องทำอะไร'**
  String get taskTitleLabel;

  /// No description provided for @taskDetailLabel.
  ///
  /// In th, this message translates to:
  /// **'รายละเอียด (ไม่บังคับ)'**
  String get taskDetailLabel;

  /// No description provided for @taskAssignee.
  ///
  /// In th, this message translates to:
  /// **'ผู้รับผิดชอบ'**
  String get taskAssignee;

  /// No description provided for @taskUnassigned.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีผู้รับผิดชอบ'**
  String get taskUnassigned;

  /// No description provided for @taskPatient.
  ///
  /// In th, this message translates to:
  /// **'ฉันเอง'**
  String get taskPatient;

  /// No description provided for @taskPickDue.
  ///
  /// In th, this message translates to:
  /// **'กำหนดวัน'**
  String get taskPickDue;

  /// No description provided for @taskDue.
  ///
  /// In th, this message translates to:
  /// **'ภายใน {date}'**
  String taskDue(String date);

  /// No description provided for @taskDoneBy.
  ///
  /// In th, this message translates to:
  /// **'ทำโดย {name}'**
  String taskDoneBy(String name);

  /// No description provided for @taskTake.
  ///
  /// In th, this message translates to:
  /// **'รับงานนี้'**
  String get taskTake;

  /// No description provided for @taskTaken.
  ///
  /// In th, this message translates to:
  /// **'รับงานแล้ว'**
  String get taskTaken;

  /// No description provided for @taskHelpers.
  ///
  /// In th, this message translates to:
  /// **'มีคนช่วยแล้ว {taken} จาก {needed} คน'**
  String taskHelpers(int taken, int needed);

  /// No description provided for @taskJoin.
  ///
  /// In th, this message translates to:
  /// **'ฉันช่วยได้'**
  String get taskJoin;

  /// No description provided for @taskHelpersNeeded.
  ///
  /// In th, this message translates to:
  /// **'ต้องการกี่คน'**
  String get taskHelpersNeeded;

  /// No description provided for @taskHelpersSignUp.
  ///
  /// In th, this message translates to:
  /// **'แต่ละคนกดรับเองได้คนละที่'**
  String get taskHelpersSignUp;

  /// No description provided for @helpTransport.
  ///
  /// In th, this message translates to:
  /// **'รับส่ง'**
  String get helpTransport;

  /// No description provided for @helpMeals.
  ///
  /// In th, this message translates to:
  /// **'อาหาร'**
  String get helpMeals;

  /// No description provided for @helpErrands.
  ///
  /// In th, this message translates to:
  /// **'ธุระ'**
  String get helpErrands;

  /// No description provided for @helpVisiting.
  ///
  /// In th, this message translates to:
  /// **'ไปเยี่ยม'**
  String get helpVisiting;

  /// No description provided for @helpPaperwork.
  ///
  /// In th, this message translates to:
  /// **'เอกสาร'**
  String get helpPaperwork;

  /// No description provided for @taskKind.
  ///
  /// In th, this message translates to:
  /// **'ต้องการความช่วยเหลือแบบไหน'**
  String get taskKind;

  /// No description provided for @taskPlaceLabel.
  ///
  /// In th, this message translates to:
  /// **'สถานที่ (ไม่บังคับ)'**
  String get taskPlaceLabel;

  /// No description provided for @taskPlaceHidden.
  ///
  /// In th, this message translates to:
  /// **'จะเห็นสถานที่เมื่อมีคนรับงานนี้'**
  String get taskPlaceHidden;

  /// No description provided for @taskWhoSees.
  ///
  /// In th, this message translates to:
  /// **'ทุกคนในวงนี้ที่ดูงานได้จะเห็นคำขอนี้ สถานที่จะเห็นเฉพาะคนที่รับงานและผู้ดูแลวง'**
  String get taskWhoSees;

  /// No description provided for @taskGiveBack.
  ///
  /// In th, this message translates to:
  /// **'คืนงาน'**
  String get taskGiveBack;

  /// No description provided for @taskGivenBack.
  ///
  /// In th, this message translates to:
  /// **'คืนงานแล้ว คนอื่นรับต่อได้'**
  String get taskGivenBack;

  /// No description provided for @checklistTitle.
  ///
  /// In th, this message translates to:
  /// **'รายการสิ่งที่ต้องทำหลังการจากไป'**
  String get checklistTitle;

  /// No description provided for @checklistBody.
  ///
  /// In th, this message translates to:
  /// **'แจ้งตาย ประกัน ธนาคาร และบัญชีต่าง ๆ เพิ่มให้เมื่อยืนยันการเสียชีวิตแล้ว'**
  String get checklistBody;

  /// No description provided for @checklistAdd.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มรายการ'**
  String get checklistAdd;

  /// No description provided for @checklistAdded.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มรายการแล้ว'**
  String get checklistAdded;

  /// No description provided for @activityTitle.
  ///
  /// In th, this message translates to:
  /// **'ความเคลื่อนไหว'**
  String get activityTitle;

  /// No description provided for @activityEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีความเคลื่อนไหว'**
  String get activityEmpty;

  /// No description provided for @actTaskAdded.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มงาน: {title}'**
  String actTaskAdded(String title);

  /// No description provided for @actTaskClaimed.
  ///
  /// In th, this message translates to:
  /// **'รับทำ: {title}'**
  String actTaskClaimed(String title);

  /// No description provided for @actTaskReleased.
  ///
  /// In th, this message translates to:
  /// **'คืนงาน: {title}'**
  String actTaskReleased(String title);

  /// No description provided for @actTaskCancelled.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิก: {title}'**
  String actTaskCancelled(String title);

  /// No description provided for @changedMeanwhile.
  ///
  /// In th, this message translates to:
  /// **'มีคนอื่นรับเรื่องนี้ไปก่อนแล้ว รายการอัปเดตแล้ว'**
  String get changedMeanwhile;

  /// No description provided for @actTaskDone.
  ///
  /// In th, this message translates to:
  /// **'ทำเสร็จ: {title}'**
  String actTaskDone(String title);

  /// No description provided for @actTaskReopened.
  ///
  /// In th, this message translates to:
  /// **'เปิดงานอีกครั้ง: {title}'**
  String actTaskReopened(String title);

  /// No description provided for @actTaskChanged.
  ///
  /// In th, this message translates to:
  /// **'เปลี่ยนเวลาหรือสถานที่: {title}'**
  String actTaskChanged(String title);

  /// No description provided for @actChecklist.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มรายการหลังการจากไป'**
  String get actChecklist;

  /// No description provided for @actInvited.
  ///
  /// In th, this message translates to:
  /// **'เชิญ {name}'**
  String actInvited(String name);

  /// No description provided for @actCoordinator.
  ///
  /// In th, this message translates to:
  /// **'ให้ {name} เป็นผู้ประสานงาน'**
  String actCoordinator(String name);

  /// No description provided for @actPassingReported.
  ///
  /// In th, this message translates to:
  /// **'แจ้งทีมมิตรว่าผู้ป่วยจากไป'**
  String get actPassingReported;

  /// No description provided for @actPassingVerified.
  ///
  /// In th, this message translates to:
  /// **'ทีมมิตรยืนยันการจากไปแล้ว'**
  String get actPassingVerified;

  /// No description provided for @actPassingCleared.
  ///
  /// In th, this message translates to:
  /// **'ทีมมิตรล้างการแจ้งแล้ว'**
  String get actPassingCleared;

  /// No description provided for @actFileAdded.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มเอกสาร: {name}'**
  String actFileAdded(String name);

  /// No description provided for @actVaultAdded.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มใน LifeVault: {title}'**
  String actVaultAdded(String title);

  /// No description provided for @actWishes.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยยืนยันความปรารถนา'**
  String get actWishes;

  /// No description provided for @actMemorial.
  ///
  /// In th, this message translates to:
  /// **'เผยแพร่หน้ารำลึกแล้ว'**
  String get actMemorial;

  /// No description provided for @actPartnerAccepted.
  ///
  /// In th, this message translates to:
  /// **'ร้านค้ารับงานแล้ว'**
  String get actPartnerAccepted;

  /// No description provided for @actPartnerDeclined.
  ///
  /// In th, this message translates to:
  /// **'ร้านค้าปฏิเสธงาน ทีมกำลังหาร้านใหม่'**
  String get actPartnerDeclined;

  /// No description provided for @actCaseStep.
  ///
  /// In th, this message translates to:
  /// **'ทีมมิตรอัปเดตความคืบหน้า'**
  String get actCaseStep;

  /// No description provided for @actRequest.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอถึงทีมมิตร'**
  String get actRequest;

  /// No description provided for @vaultTitle.
  ///
  /// In th, this message translates to:
  /// **'LifeVault'**
  String get vaultTitle;

  /// No description provided for @filesNotYet.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีอะไรเปิดให้คุณตอนนี้'**
  String get filesNotYet;

  /// No description provided for @fileShare.
  ///
  /// In th, this message translates to:
  /// **'ใครเปิดไฟล์นี้ได้'**
  String get fileShare;

  /// No description provided for @audiencePrivate.
  ///
  /// In th, this message translates to:
  /// **'เฉพาะฉัน'**
  String get audiencePrivate;

  /// No description provided for @audienceSelected.
  ///
  /// In th, this message translates to:
  /// **'คนที่ฉันเลือก'**
  String get audienceSelected;

  /// No description provided for @audienceCircle.
  ///
  /// In th, this message translates to:
  /// **'ทุกคนที่ได้สิทธิ์ดูเอกสาร'**
  String get audienceCircle;

  /// No description provided for @audienceCount.
  ///
  /// In th, this message translates to:
  /// **'แชร์กับ {count} คน'**
  String audienceCount(int count);

  /// No description provided for @fileShareImpactNone.
  ///
  /// In th, this message translates to:
  /// **'เปิดได้เฉพาะคุณ'**
  String get fileShareImpactNone;

  /// No description provided for @fileShareImpactPeople.
  ///
  /// In th, this message translates to:
  /// **'{names} จะเปิดไฟล์นี้ได้'**
  String fileShareImpactPeople(String names);

  /// No description provided for @fileShareImpactLater.
  ///
  /// In th, this message translates to:
  /// **'จะเปิดได้เมื่อยืนยันการเสียชีวิตแล้ว'**
  String get fileShareImpactLater;

  /// No description provided for @fileShareImpactLoses.
  ///
  /// In th, this message translates to:
  /// **'{names} จะเปิดไฟล์นี้ไม่ได้อีก'**
  String fileShareImpactLoses(String names);

  /// No description provided for @fileShareNoMembers.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีใครเข้าร่วมวงของคุณ'**
  String get fileShareNoMembers;

  /// No description provided for @fileStartsPrivate.
  ///
  /// In th, this message translates to:
  /// **'ไฟล์ใหม่เป็นส่วนตัว คุณเลือกได้ว่าใครเปิดไฟล์ไหนได้'**
  String get fileStartsPrivate;

  /// No description provided for @fileShared.
  ///
  /// In th, this message translates to:
  /// **'บันทึกแล้วว่าใครเปิด {name} ได้'**
  String fileShared(String name);

  /// No description provided for @fileCategory.
  ///
  /// In th, this message translates to:
  /// **'ประเภทเอกสาร'**
  String get fileCategory;

  /// No description provided for @download.
  ///
  /// In th, this message translates to:
  /// **'ดาวน์โหลด'**
  String get download;

  /// No description provided for @catIdentity.
  ///
  /// In th, this message translates to:
  /// **'บัตรและทะเบียน'**
  String get catIdentity;

  /// No description provided for @catInsurance.
  ///
  /// In th, this message translates to:
  /// **'ประกัน'**
  String get catInsurance;

  /// No description provided for @catProperty.
  ///
  /// In th, this message translates to:
  /// **'ทรัพย์สิน'**
  String get catProperty;

  /// No description provided for @catBank.
  ///
  /// In th, this message translates to:
  /// **'ธนาคาร'**
  String get catBank;

  /// No description provided for @catMedical.
  ///
  /// In th, this message translates to:
  /// **'การแพทย์'**
  String get catMedical;

  /// No description provided for @catOther.
  ///
  /// In th, this message translates to:
  /// **'อื่น ๆ'**
  String get catOther;

  /// No description provided for @kindVehicle.
  ///
  /// In th, this message translates to:
  /// **'รถ'**
  String get kindVehicle;

  /// No description provided for @kindInvestment.
  ///
  /// In th, this message translates to:
  /// **'การลงทุน'**
  String get kindInvestment;

  /// No description provided for @kindDigital.
  ///
  /// In th, this message translates to:
  /// **'บัญชีออนไลน์'**
  String get kindDigital;

  /// No description provided for @releaseLabel.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัวเปิดดูได้เมื่อ'**
  String get releaseLabel;

  /// No description provided for @releaseNow.
  ///
  /// In th, this message translates to:
  /// **'ตั้งแต่ตอนนี้'**
  String get releaseNow;

  /// No description provided for @releaseAfter.
  ///
  /// In th, this message translates to:
  /// **'หลังทีมยืนยันการจากไป'**
  String get releaseAfter;

  /// No description provided for @itemsTitle.
  ///
  /// In th, this message translates to:
  /// **'กรมธรรม์ บัญชี และทรัพย์สิน'**
  String get itemsTitle;

  /// No description provided for @itemsEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีรายการ'**
  String get itemsEmpty;

  /// No description provided for @itemNew.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มรายการ'**
  String get itemNew;

  /// No description provided for @itemEdit.
  ///
  /// In th, this message translates to:
  /// **'แก้ไขรายการ'**
  String get itemEdit;

  /// No description provided for @itemKind.
  ///
  /// In th, this message translates to:
  /// **'ประเภท'**
  String get itemKind;

  /// No description provided for @itemTitle.
  ///
  /// In th, this message translates to:
  /// **'ชื่อรายการ'**
  String get itemTitle;

  /// No description provided for @itemTitleHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น ประกันชีวิต, บัญชีออมทรัพย์'**
  String get itemTitleHint;

  /// No description provided for @itemProvider.
  ///
  /// In th, this message translates to:
  /// **'บริษัทหรือธนาคาร'**
  String get itemProvider;

  /// No description provided for @itemReference.
  ///
  /// In th, this message translates to:
  /// **'เลขกรมธรรม์หรือเลขบัญชี'**
  String get itemReference;

  /// No description provided for @itemReferenceHelp.
  ///
  /// In th, this message translates to:
  /// **'เก็บแบบเข้ารหัส ไม่ต้องใส่รหัสผ่านหรือ PIN'**
  String get itemReferenceHelp;

  /// No description provided for @itemInstructions.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัวควรทำอย่างไร'**
  String get itemInstructions;

  /// No description provided for @add.
  ///
  /// In th, this message translates to:
  /// **'เพิ่ม'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In th, this message translates to:
  /// **'แก้ไข'**
  String get edit;

  /// No description provided for @saved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกแล้ว'**
  String get saved;

  /// No description provided for @messageDeliverTo.
  ///
  /// In th, this message translates to:
  /// **'ส่งถึงใครในครอบครัว'**
  String get messageDeliverTo;

  /// No description provided for @messageNoFamily.
  ///
  /// In th, this message translates to:
  /// **'เชิญครอบครัวก่อน แล้วจึงเลือกผู้รับได้'**
  String get messageNoFamily;

  /// No description provided for @messageAfterPassing.
  ///
  /// In th, this message translates to:
  /// **'ส่งหลังทีมยืนยันการจากไป'**
  String get messageAfterPassing;

  /// No description provided for @messageOnADate.
  ///
  /// In th, this message translates to:
  /// **'ส่งในวันที่เลือก'**
  String get messageOnADate;

  /// No description provided for @messageOnDate.
  ///
  /// In th, this message translates to:
  /// **'ส่งวันที่ {date}'**
  String messageOnDate(String date);

  /// No description provided for @messageDateNote.
  ///
  /// In th, this message translates to:
  /// **'ไม่ก่อนทีมยืนยันการจากไป'**
  String get messageDateNote;

  /// No description provided for @messageNotDelivered.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้เลือกผู้รับในครอบครัว'**
  String get messageNotDelivered;

  /// No description provided for @wishesTitle.
  ///
  /// In th, this message translates to:
  /// **'ความปรารถนาของฉัน'**
  String get wishesTitle;

  /// No description provided for @wishesDraft.
  ///
  /// In th, this message translates to:
  /// **'ร่างจากบทสนทนา'**
  String get wishesDraft;

  /// No description provided for @wishesDrafting.
  ///
  /// In th, this message translates to:
  /// **'กำลังร่าง…'**
  String get wishesDrafting;

  /// No description provided for @wishesFromAi.
  ///
  /// In th, this message translates to:
  /// **'ร่างโดย AI จากคำพูดของคุณ ตรวจทานก่อนยืนยัน'**
  String get wishesFromAi;

  /// No description provided for @wishesFromPlan.
  ///
  /// In th, this message translates to:
  /// **'ร่างจากคำตอบในแผนของคุณ'**
  String get wishesFromPlan;

  /// No description provided for @wishesLineHint.
  ///
  /// In th, this message translates to:
  /// **'บรรทัดละหนึ่งข้อ'**
  String get wishesLineHint;

  /// No description provided for @wishesApprove.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันความปรารถนา'**
  String get wishesApprove;

  /// No description provided for @wishesApproved.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันแล้ว ครอบครัวที่มีสิทธิ์จะเห็น'**
  String get wishesApproved;

  /// No description provided for @wishesApprovedOn.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันเมื่อ {date}'**
  String wishesApprovedOn(String date);

  /// No description provided for @wishesNone.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยยังไม่ได้ยืนยันความปรารถนา'**
  String get wishesNone;

  /// No description provided for @wishCare.
  ///
  /// In th, this message translates to:
  /// **'การดูแลรักษา'**
  String get wishCare;

  /// No description provided for @wishFuneral.
  ///
  /// In th, this message translates to:
  /// **'งานศพ'**
  String get wishFuneral;

  /// No description provided for @wishPeople.
  ///
  /// In th, this message translates to:
  /// **'คนที่ฉันห่วง'**
  String get wishPeople;

  /// No description provided for @wishPractical.
  ///
  /// In th, this message translates to:
  /// **'เรื่องที่ต้องจัดการ'**
  String get wishPractical;

  /// No description provided for @wishMessages.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่อยากบอก'**
  String get wishMessages;

  /// No description provided for @memorialTitle.
  ///
  /// In th, this message translates to:
  /// **'หน้ารำลึก'**
  String get memorialTitle;

  /// No description provided for @memorialPage.
  ///
  /// In th, this message translates to:
  /// **'หน้ารำลึก'**
  String get memorialPage;

  /// No description provided for @memorialName.
  ///
  /// In th, this message translates to:
  /// **'ชื่อที่แสดง'**
  String get memorialName;

  /// No description provided for @memorialStory.
  ///
  /// In th, this message translates to:
  /// **'เรื่องราวของเขา'**
  String get memorialStory;

  /// No description provided for @memorialPublish.
  ///
  /// In th, this message translates to:
  /// **'เผยแพร่ด้วยลิงก์'**
  String get memorialPublish;

  /// No description provided for @memorialUnpublish.
  ///
  /// In th, this message translates to:
  /// **'หยุดเผยแพร่'**
  String get memorialUnpublish;

  /// No description provided for @memorialPublished.
  ///
  /// In th, this message translates to:
  /// **'เผยแพร่แล้ว'**
  String get memorialPublished;

  /// No description provided for @memorialPublic.
  ///
  /// In th, this message translates to:
  /// **'เผยแพร่อยู่'**
  String get memorialPublic;

  /// No description provided for @memorialPrivate.
  ///
  /// In th, this message translates to:
  /// **'ส่วนตัว'**
  String get memorialPrivate;

  /// No description provided for @memorialPublishLater.
  ///
  /// In th, this message translates to:
  /// **'เผยแพร่ได้หลังทีมยืนยันการจากไป'**
  String get memorialPublishLater;

  /// No description provided for @memoriesTitle.
  ///
  /// In th, this message translates to:
  /// **'ความทรงจำ'**
  String get memoriesTitle;

  /// No description provided for @memoriesEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีใครเขียน'**
  String get memoriesEmpty;

  /// No description provided for @memoryHint.
  ///
  /// In th, this message translates to:
  /// **'เล่าความทรงจำสักเรื่อง'**
  String get memoryHint;

  /// No description provided for @memoryAdd.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มความทรงจำ'**
  String get memoryAdd;

  /// No description provided for @forYouTitle.
  ///
  /// In th, this message translates to:
  /// **'ข้อความถึงคุณ'**
  String get forYouTitle;

  /// No description provided for @forYouEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีข้อความ'**
  String get forYouEmpty;

  /// No description provided for @forYouFrom.
  ///
  /// In th, this message translates to:
  /// **'ข้อความที่ฝากไว้'**
  String get forYouFrom;

  /// No description provided for @familyNoTasks.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีงานที่ค้างอยู่กับคุณ'**
  String get familyNoTasks;

  /// No description provided for @familyMyTasks.
  ///
  /// In th, this message translates to:
  /// **'มีงานรอคุณ {count} รายการ'**
  String familyMyTasks(String count);

  /// No description provided for @caseReportedTitle.
  ///
  /// In th, this message translates to:
  /// **'ทีมมิตรกำลังตรวจสอบ'**
  String get caseReportedTitle;

  /// No description provided for @caseReportedBody.
  ///
  /// In th, this message translates to:
  /// **'ทีมจะโทรหาผู้ประสานงานเพื่อยืนยันก่อน'**
  String get caseReportedBody;

  /// No description provided for @caseTitle.
  ///
  /// In th, this message translates to:
  /// **'การดูแลหลังการจากไป'**
  String get caseTitle;

  /// No description provided for @caseProgress.
  ///
  /// In th, this message translates to:
  /// **'เสร็จแล้ว {done} จาก {total} ขั้นตอน'**
  String caseProgress(String done, String total);

  /// No description provided for @stepVerified.
  ///
  /// In th, this message translates to:
  /// **'ทีมยืนยันการจากไป'**
  String get stepVerified;

  /// No description provided for @stepTransport.
  ///
  /// In th, this message translates to:
  /// **'รับร่างผู้เสียชีวิตแล้ว'**
  String get stepTransport;

  /// No description provided for @stepVenue.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันสถานที่และวันพิธี'**
  String get stepVenue;

  /// No description provided for @stepServices.
  ///
  /// In th, this message translates to:
  /// **'ร้านค้ายืนยันครบ'**
  String get stepServices;

  /// No description provided for @stepPaperwork.
  ///
  /// In th, this message translates to:
  /// **'แนะนำเรื่องเอกสารแล้ว'**
  String get stepPaperwork;

  /// No description provided for @stepClosed.
  ///
  /// In th, this message translates to:
  /// **'เสร็จสิ้น'**
  String get stepClosed;

  /// No description provided for @passingNote.
  ///
  /// In th, this message translates to:
  /// **'ข้อความถึงทีม (ไม่บังคับ)'**
  String get passingNote;

  /// No description provided for @passingUrgent.
  ///
  /// In th, this message translates to:
  /// **'ต้องการความช่วยเหลือด่วน'**
  String get passingUrgent;

  /// No description provided for @passingUrgentBody.
  ///
  /// In th, this message translates to:
  /// **'เช่น ต้องรับร่างภายในวันนี้'**
  String get passingUrgentBody;

  /// No description provided for @griefTitle.
  ///
  /// In th, this message translates to:
  /// **'อยากมีคนคุยด้วยไหม'**
  String get griefTitle;

  /// No description provided for @griefBody.
  ///
  /// In th, this message translates to:
  /// **'เราช่วยหานักบำบัดหรือกลุ่มช่วยเหลือได้'**
  String get griefBody;

  /// No description provided for @griefAsk.
  ///
  /// In th, this message translates to:
  /// **'ขอให้ทีมติดต่อกลับ'**
  String get griefAsk;

  /// No description provided for @griefSent.
  ///
  /// In th, this message translates to:
  /// **'ส่งแล้ว ทีมจะติดต่อกลับ'**
  String get griefSent;

  /// No description provided for @conciergeTitle.
  ///
  /// In th, this message translates to:
  /// **'ผู้ดูแลส่วนตัว'**
  String get conciergeTitle;

  /// No description provided for @coordinatorRole.
  ///
  /// In th, this message translates to:
  /// **'ผู้ประสานงาน'**
  String get coordinatorRole;

  /// No description provided for @coordinatorRoleBody.
  ///
  /// In th, this message translates to:
  /// **'เห็นทุกอย่างและรับสายจากทีม ครอบครัวละหนึ่งคน'**
  String get coordinatorRoleBody;

  /// No description provided for @accessEdit.
  ///
  /// In th, this message translates to:
  /// **'สิทธิ์การเข้าถึง'**
  String get accessEdit;

  /// No description provided for @accessTitle.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่ {name} เห็นได้'**
  String accessTitle(String name);

  /// No description provided for @accessPick.
  ///
  /// In th, this message translates to:
  /// **'เลือกสิ่งที่แบ่งปัน'**
  String get accessPick;

  /// No description provided for @accessEverything.
  ///
  /// In th, this message translates to:
  /// **'เห็นทุกอย่าง (ผู้ประสานงาน)'**
  String get accessEverything;

  /// No description provided for @accessNothing.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้แบ่งปันอะไร'**
  String get accessNothing;

  /// No description provided for @accessSome.
  ///
  /// In th, this message translates to:
  /// **'เห็น: {list}'**
  String accessSome(String list);

  /// No description provided for @sharePlan.
  ///
  /// In th, this message translates to:
  /// **'แผนและความปรารถนา'**
  String get sharePlan;

  /// No description provided for @shareDocuments.
  ///
  /// In th, this message translates to:
  /// **'เอกสาร'**
  String get shareDocuments;

  /// No description provided for @shareVault.
  ///
  /// In th, this message translates to:
  /// **'กรมธรรม์และบัญชี'**
  String get shareVault;

  /// No description provided for @shareFuneral.
  ///
  /// In th, this message translates to:
  /// **'งานศพ'**
  String get shareFuneral;

  /// No description provided for @shareTherapy.
  ///
  /// In th, this message translates to:
  /// **'การบำบัด'**
  String get shareTherapy;

  /// No description provided for @shareTasks.
  ///
  /// In th, this message translates to:
  /// **'งานของครอบครัว'**
  String get shareTasks;

  /// No description provided for @shareLegacy.
  ///
  /// In th, this message translates to:
  /// **'ข้อความและหน้ารำลึก'**
  String get shareLegacy;

  /// No description provided for @fieldOrgCode.
  ///
  /// In th, this message translates to:
  /// **'รหัสองค์กร (ไม่บังคับ)'**
  String get fieldOrgCode;

  /// No description provided for @fieldOrgCodeHelp.
  ///
  /// In th, this message translates to:
  /// **'ถ้าบริษัทประกัน โรงพยาบาล หรือนายจ้างให้รหัสมา'**
  String get fieldOrgCodeHelp;

  /// No description provided for @authWrongCode.
  ///
  /// In th, this message translates to:
  /// **'รหัสไม่ถูกต้อง'**
  String get authWrongCode;

  /// No description provided for @authCodeExpired.
  ///
  /// In th, this message translates to:
  /// **'รหัสหมดอายุหรือใช้ไปแล้ว ขอรหัสใหม่'**
  String get authCodeExpired;

  /// No description provided for @consentRequired.
  ///
  /// In th, this message translates to:
  /// **'กรุณายอมรับข้อตกลงและนโยบายความเป็นส่วนตัว'**
  String get consentRequired;

  /// No description provided for @consentTerms.
  ///
  /// In th, this message translates to:
  /// **'ฉันยอมรับข้อตกลงการใช้งานและนโยบายความเป็นส่วนตัว'**
  String get consentTerms;

  /// No description provided for @consentTermsBody.
  ///
  /// In th, this message translates to:
  /// **'มิตรเก็บข้อมูลเท่าที่จำเป็น เข้ารหัสไว้ และไม่ขายข้อมูลของคุณ'**
  String get consentTermsBody;

  /// No description provided for @consentMarketing.
  ///
  /// In th, this message translates to:
  /// **'รับข่าวสารจากมิตร (ไม่บังคับ)'**
  String get consentMarketing;

  /// No description provided for @errCode.
  ///
  /// In th, this message translates to:
  /// **'ใส่รหัส 6 หลัก'**
  String get errCode;

  /// No description provided for @fieldCode.
  ///
  /// In th, this message translates to:
  /// **'รหัสจากอีเมล'**
  String get fieldCode;

  /// No description provided for @forgotCodeIntro.
  ///
  /// In th, this message translates to:
  /// **'ถ้ามีบัญชีกับอีเมลนี้ เราส่งรหัส 6 หลักไปแล้ว ใช้ได้ 10 นาที'**
  String get forgotCodeIntro;

  /// No description provided for @sendCode.
  ///
  /// In th, this message translates to:
  /// **'ส่งรหัส'**
  String get sendCode;

  /// No description provided for @privacyTitle.
  ///
  /// In th, this message translates to:
  /// **'ความเป็นส่วนตัวและบัญชี'**
  String get privacyTitle;

  /// No description provided for @privacySubtitle.
  ///
  /// In th, this message translates to:
  /// **'ความยินยอม ข้อมูลของคุณ และอุปกรณ์ที่เข้าสู่ระบบ'**
  String get privacySubtitle;

  /// No description provided for @verifyPending.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้ยืนยันอีเมล'**
  String get verifyPending;

  /// No description provided for @consentsTitle.
  ///
  /// In th, this message translates to:
  /// **'ความยินยอม'**
  String get consentsTitle;

  /// No description provided for @consentRequiredNote.
  ///
  /// In th, this message translates to:
  /// **'จำเป็น'**
  String get consentRequiredNote;

  /// No description provided for @consentOptionalNote.
  ///
  /// In th, this message translates to:
  /// **'ไม่บังคับ'**
  String get consentOptionalNote;

  /// No description provided for @consentKindTerms.
  ///
  /// In th, this message translates to:
  /// **'ข้อตกลงการใช้งาน'**
  String get consentKindTerms;

  /// No description provided for @consentKindPrivacy.
  ///
  /// In th, this message translates to:
  /// **'นโยบายความเป็นส่วนตัว'**
  String get consentKindPrivacy;

  /// No description provided for @consentKindMarketing.
  ///
  /// In th, this message translates to:
  /// **'ข่าวสารจากมิตร'**
  String get consentKindMarketing;

  /// No description provided for @consentKindPartners.
  ///
  /// In th, this message translates to:
  /// **'แบ่งปันข้อมูลติดต่อกับพาร์ทเนอร์เมื่อฉันขอ'**
  String get consentKindPartners;

  /// No description provided for @yourDataTitle.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลของคุณ'**
  String get yourDataTitle;

  /// No description provided for @exportData.
  ///
  /// In th, this message translates to:
  /// **'ดาวน์โหลดข้อมูลของฉัน'**
  String get exportData;

  /// No description provided for @sessionsTitle.
  ///
  /// In th, this message translates to:
  /// **'อุปกรณ์ที่เข้าสู่ระบบ'**
  String get sessionsTitle;

  /// No description provided for @signOutEverywhere.
  ///
  /// In th, this message translates to:
  /// **'ออกจากระบบทุกเครื่อง'**
  String get signOutEverywhere;

  /// No description provided for @signOutEverywhereBody.
  ///
  /// In th, this message translates to:
  /// **'คุณจะต้องเข้าสู่ระบบใหม่ในทุกเครื่อง'**
  String get signOutEverywhereBody;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In th, this message translates to:
  /// **'ลบบัญชี'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In th, this message translates to:
  /// **'ลบทุกอย่างถาวร'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccount.
  ///
  /// In th, this message translates to:
  /// **'ลบบัญชีของฉัน'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In th, this message translates to:
  /// **'ย้อนกลับไม่ได้ ใส่รหัสผ่านเพื่อยืนยัน'**
  String get deleteAccountConfirm;

  /// No description provided for @verifyTitle.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันอีเมล'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In th, this message translates to:
  /// **'เราส่งรหัส 6 หลักไปที่ {email}'**
  String verifyBody(String email);

  /// No description provided for @verifySubmit.
  ///
  /// In th, this message translates to:
  /// **'ยืนยัน'**
  String get verifySubmit;

  /// No description provided for @verifyDone.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันอีเมลแล้ว'**
  String get verifyDone;

  /// No description provided for @resendCode.
  ///
  /// In th, this message translates to:
  /// **'ส่งรหัสใหม่'**
  String get resendCode;

  /// No description provided for @codeSent.
  ///
  /// In th, this message translates to:
  /// **'ส่งรหัสแล้ว'**
  String get codeSent;

  /// No description provided for @consentGateBody.
  ///
  /// In th, this message translates to:
  /// **'ก่อนใช้งานต่อ กรุณาอ่านและยอมรับข้อตกลงการใช้งานและนโยบายความเป็นส่วนตัวของมิตร'**
  String get consentGateBody;

  /// No description provided for @continueLabel.
  ///
  /// In th, this message translates to:
  /// **'ดำเนินการต่อ'**
  String get continueLabel;

  /// No description provided for @notificationsTitle.
  ///
  /// In th, this message translates to:
  /// **'การแจ้งเตือน'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In th, this message translates to:
  /// **'อ่านทั้งหมด'**
  String get markAllRead;

  /// No description provided for @notificationsEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีการแจ้งเตือน'**
  String get notificationsEmpty;

  /// No description provided for @navProfile.
  ///
  /// In th, this message translates to:
  /// **'โปรไฟล์'**
  String get navProfile;

  /// No description provided for @switchToIndividual.
  ///
  /// In th, this message translates to:
  /// **'มุมมองของฉัน'**
  String get switchToIndividual;

  /// No description provided for @switchToFamily.
  ///
  /// In th, this message translates to:
  /// **'มุมมองครอบครัว'**
  String get switchToFamily;

  /// No description provided for @navProtection.
  ///
  /// In th, this message translates to:
  /// **'การคุ้มครอง'**
  String get navProtection;

  /// No description provided for @navMarket.
  ///
  /// In th, this message translates to:
  /// **'ประกัน'**
  String get navMarket;

  /// No description provided for @navLifePlanning.
  ///
  /// In th, this message translates to:
  /// **'วางแผนชีวิต'**
  String get navLifePlanning;

  /// No description provided for @navSupport.
  ///
  /// In th, this message translates to:
  /// **'ช่วยเหลือ'**
  String get navSupport;

  /// No description provided for @navDashboard.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัว'**
  String get navDashboard;

  /// No description provided for @navMembers.
  ///
  /// In th, this message translates to:
  /// **'สมาชิก'**
  String get navMembers;

  /// No description provided for @navFamilyInsurance.
  ///
  /// In th, this message translates to:
  /// **'ประกัน'**
  String get navFamilyInsurance;

  /// No description provided for @navPlanning.
  ///
  /// In th, this message translates to:
  /// **'งานครอบครัว'**
  String get navPlanning;

  /// No description provided for @supportEmotional.
  ///
  /// In th, this message translates to:
  /// **'ดูแลใจ'**
  String get supportEmotional;

  /// No description provided for @supportAfterLoss.
  ///
  /// In th, this message translates to:
  /// **'ช่วยเหลือหลังการสูญเสีย'**
  String get supportAfterLoss;

  /// No description provided for @supportClaims.
  ///
  /// In th, this message translates to:
  /// **'เคลมประกัน'**
  String get supportClaims;

  /// No description provided for @supportPerson.
  ///
  /// In th, this message translates to:
  /// **'คุยกับทีมมิตร'**
  String get supportPerson;

  /// No description provided for @supportPersonBody.
  ///
  /// In th, this message translates to:
  /// **'มีคนจริงช่วยประสานงานให้'**
  String get supportPersonBody;

  /// No description provided for @supportAsk.
  ///
  /// In th, this message translates to:
  /// **'ขอให้ทีมติดต่อกลับ'**
  String get supportAsk;

  /// No description provided for @supportAsked.
  ///
  /// In th, this message translates to:
  /// **'ส่งแล้ว ทีมจะติดต่อกลับ'**
  String get supportAsked;

  /// No description provided for @crisisTitle.
  ///
  /// In th, this message translates to:
  /// **'ต้องการความช่วยเหลือเร่งด่วน'**
  String get crisisTitle;

  /// No description provided for @crisisMental.
  ///
  /// In th, this message translates to:
  /// **'สายด่วนสุขภาพจิต'**
  String get crisisMental;

  /// No description provided for @crisisEmergency.
  ///
  /// In th, this message translates to:
  /// **'เจ็บป่วยฉุกเฉิน'**
  String get crisisEmergency;

  /// No description provided for @familyMine.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัวของฉัน'**
  String get familyMine;

  /// No description provided for @goalTitle.
  ///
  /// In th, this message translates to:
  /// **'เริ่มต้น'**
  String get goalTitle;

  /// No description provided for @goalQuestion.
  ///
  /// In th, this message translates to:
  /// **'อยากเริ่มจากอะไร'**
  String get goalQuestion;

  /// No description provided for @goalMyself.
  ///
  /// In th, this message translates to:
  /// **'คุ้มครองตัวเอง'**
  String get goalMyself;

  /// No description provided for @goalMyselfBody.
  ///
  /// In th, this message translates to:
  /// **'บันทึกประกันที่มี ผู้รับประโยชน์ และวันต่ออายุ'**
  String get goalMyselfBody;

  /// No description provided for @goalLoved.
  ///
  /// In th, this message translates to:
  /// **'คุ้มครองคนที่รัก'**
  String get goalLoved;

  /// No description provided for @goalLovedBody.
  ///
  /// In th, this message translates to:
  /// **'ชวนครอบครัว แบ่งปันข้อมูลที่จำเป็น'**
  String get goalLovedBody;

  /// No description provided for @goalOrganise.
  ///
  /// In th, this message translates to:
  /// **'จัดระเบียบประกันที่มี'**
  String get goalOrganise;

  /// No description provided for @goalOrganiseBody.
  ///
  /// In th, this message translates to:
  /// **'รวมกรมธรรม์ไว้ที่เดียว พร้อมวันต่ออายุ'**
  String get goalOrganiseBody;

  /// No description provided for @goalFuture.
  ///
  /// In th, this message translates to:
  /// **'เตรียมอนาคต'**
  String get goalFuture;

  /// No description provided for @goalFutureBody.
  ///
  /// In th, this message translates to:
  /// **'Living Will ความปรารถนา เอกสารสำคัญ'**
  String get goalFutureBody;

  /// No description provided for @goalSupport.
  ///
  /// In th, this message translates to:
  /// **'ขอความช่วยเหลือให้ครอบครัว'**
  String get goalSupport;

  /// No description provided for @goalSupportBody.
  ///
  /// In th, this message translates to:
  /// **'ดูแลใจ ช่วยหลังการสูญเสีย และเคลมประกัน'**
  String get goalSupportBody;

  /// No description provided for @insLife.
  ///
  /// In th, this message translates to:
  /// **'ประกันชีวิต'**
  String get insLife;

  /// No description provided for @insHealth.
  ///
  /// In th, this message translates to:
  /// **'ประกันสุขภาพ'**
  String get insHealth;

  /// No description provided for @insCritical.
  ///
  /// In th, this message translates to:
  /// **'ประกันโรคร้ายแรง'**
  String get insCritical;

  /// No description provided for @insAccident.
  ///
  /// In th, this message translates to:
  /// **'ประกันอุบัติเหตุ'**
  String get insAccident;

  /// No description provided for @marketDisclaimer.
  ///
  /// In th, this message translates to:
  /// **'มิตรให้ข้อมูลและช่วยประสานงาน บริษัทประกันที่มีใบอนุญาตเป็นผู้พิจารณาอนุมัติและออกกรมธรรม์'**
  String get marketDisclaimer;

  /// No description provided for @policiesEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีกรมธรรม์'**
  String get policiesEmpty;

  /// No description provided for @welcomeIndividual.
  ///
  /// In th, this message translates to:
  /// **'สำหรับตัวฉันเอง'**
  String get welcomeIndividual;

  /// No description provided for @welcomeIndividualBody.
  ///
  /// In th, this message translates to:
  /// **'จัดการประกัน ผู้รับประโยชน์ และแผนอนาคตของคุณ'**
  String get welcomeIndividualBody;

  /// No description provided for @welcomeFamilyStart.
  ///
  /// In th, this message translates to:
  /// **'สำหรับครอบครัว'**
  String get welcomeFamilyStart;

  /// No description provided for @welcomeFamilyStartBody.
  ///
  /// In th, this message translates to:
  /// **'ดูแลการคุ้มครองของคนที่คุณรักร่วมกัน'**
  String get welcomeFamilyStartBody;

  /// No description provided for @welcomeHaveCode.
  ///
  /// In th, this message translates to:
  /// **'มีรหัสเชิญจากครอบครัว'**
  String get welcomeHaveCode;

  /// No description provided for @prepareFuture.
  ///
  /// In th, this message translates to:
  /// **'เตรียมอนาคตกับมิตร'**
  String get prepareFuture;

  /// No description provided for @lpTherapy.
  ///
  /// In th, this message translates to:
  /// **'ดูแลใจคนที่รัก'**
  String get lpTherapy;

  /// No description provided for @exploreTitle.
  ///
  /// In th, this message translates to:
  /// **'ดูก่อนสมัคร'**
  String get exploreTitle;

  /// No description provided for @exploreBody.
  ///
  /// In th, this message translates to:
  /// **'ประกันแต่ละแบบช่วยครอบครัวอย่างไร สมัครเมื่อพร้อม'**
  String get exploreBody;

  /// No description provided for @insOther.
  ///
  /// In th, this message translates to:
  /// **'ประกันอื่น ๆ'**
  String get insOther;

  /// No description provided for @freqMonthly.
  ///
  /// In th, this message translates to:
  /// **'รายเดือน'**
  String get freqMonthly;

  /// No description provided for @freqQuarterly.
  ///
  /// In th, this message translates to:
  /// **'ราย 3 เดือน'**
  String get freqQuarterly;

  /// No description provided for @freqYearly.
  ///
  /// In th, this message translates to:
  /// **'รายปี'**
  String get freqYearly;

  /// No description provided for @freqSingle.
  ///
  /// In th, this message translates to:
  /// **'จ่ายครั้งเดียว'**
  String get freqSingle;

  /// No description provided for @policiesEmptyOwn.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีกรมธรรม์ เพิ่มกรมธรรม์แรกเพื่อเห็นความคุ้มครองทั้งหมดในที่เดียว'**
  String get policiesEmptyOwn;

  /// No description provided for @protectionSummary.
  ///
  /// In th, this message translates to:
  /// **'ภาพรวมความคุ้มครอง'**
  String get protectionSummary;

  /// No description provided for @totalCoverage.
  ///
  /// In th, this message translates to:
  /// **'ทุนประกันรวม'**
  String get totalCoverage;

  /// No description provided for @yearlyPremium.
  ///
  /// In th, this message translates to:
  /// **'เบี้ยต่อปี'**
  String get yearlyPremium;

  /// No description provided for @nextRenewal.
  ///
  /// In th, this message translates to:
  /// **'ต่ออายุครั้งถัดไป'**
  String get nextRenewal;

  /// No description provided for @renewsOn.
  ///
  /// In th, this message translates to:
  /// **'ต่ออายุ {date}'**
  String renewsOn(String date);

  /// No description provided for @policyAdd.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มกรมธรรม์'**
  String get policyAdd;

  /// No description provided for @policyTitle.
  ///
  /// In th, this message translates to:
  /// **'กรมธรรม์'**
  String get policyTitle;

  /// No description provided for @policySaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกกรมธรรม์แล้ว'**
  String get policySaved;

  /// No description provided for @policyDelete.
  ///
  /// In th, this message translates to:
  /// **'ลบกรมธรรม์'**
  String get policyDelete;

  /// No description provided for @policyDeleteBody.
  ///
  /// In th, this message translates to:
  /// **'ลบข้อมูลกรมธรรม์นี้ออกจากมิตร กรมธรรม์จริงไม่ถูกยกเลิก'**
  String get policyDeleteBody;

  /// No description provided for @policyMissing.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบกรมธรรม์นี้'**
  String get policyMissing;

  /// No description provided for @policyKind.
  ///
  /// In th, this message translates to:
  /// **'ประเภท'**
  String get policyKind;

  /// No description provided for @policyInsurer.
  ///
  /// In th, this message translates to:
  /// **'บริษัทประกัน'**
  String get policyInsurer;

  /// No description provided for @policyInsurerOther.
  ///
  /// In th, this message translates to:
  /// **'บริษัทอื่น'**
  String get policyInsurerOther;

  /// No description provided for @policyInsurerName.
  ///
  /// In th, this message translates to:
  /// **'ชื่อบริษัทประกัน'**
  String get policyInsurerName;

  /// No description provided for @claimContact.
  ///
  /// In th, this message translates to:
  /// **'ติดต่อเคลม: {phone} · {email}'**
  String claimContact(String phone, String email);

  /// No description provided for @policyProduct.
  ///
  /// In th, this message translates to:
  /// **'ชื่อแผนประกัน'**
  String get policyProduct;

  /// No description provided for @policyNumber.
  ///
  /// In th, this message translates to:
  /// **'เลขกรมธรรม์'**
  String get policyNumber;

  /// No description provided for @policyInsured.
  ///
  /// In th, this message translates to:
  /// **'ผู้เอาประกัน'**
  String get policyInsured;

  /// No description provided for @policyCoverage.
  ///
  /// In th, this message translates to:
  /// **'ทุนประกัน (บาท)'**
  String get policyCoverage;

  /// No description provided for @policyPremium.
  ///
  /// In th, this message translates to:
  /// **'เบี้ยประกัน (บาท)'**
  String get policyPremium;

  /// No description provided for @policyFrequency.
  ///
  /// In th, this message translates to:
  /// **'จ่ายทุก'**
  String get policyFrequency;

  /// No description provided for @policyRenewsPick.
  ///
  /// In th, this message translates to:
  /// **'เลือกวันต่ออายุ'**
  String get policyRenewsPick;

  /// No description provided for @beneficiariesTitle.
  ///
  /// In th, this message translates to:
  /// **'ผู้รับประโยชน์'**
  String get beneficiariesTitle;

  /// No description provided for @beneficiaryAdd.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มผู้รับประโยชน์'**
  String get beneficiaryAdd;

  /// No description provided for @sharesOver100.
  ///
  /// In th, this message translates to:
  /// **'สัดส่วนรวมเกิน 100%'**
  String get sharesOver100;

  /// No description provided for @policyClaimInstructions.
  ///
  /// In th, this message translates to:
  /// **'วิธีเคลมสำหรับครอบครัว'**
  String get policyClaimInstructions;

  /// No description provided for @policyNotes.
  ///
  /// In th, this message translates to:
  /// **'บันทึก'**
  String get policyNotes;

  /// No description provided for @errNumber.
  ///
  /// In th, this message translates to:
  /// **'ใส่ตัวเลข'**
  String get errNumber;

  /// No description provided for @relationLabel.
  ///
  /// In th, this message translates to:
  /// **'ความสัมพันธ์'**
  String get relationLabel;

  /// No description provided for @lwMade.
  ///
  /// In th, this message translates to:
  /// **'ทำแล้ว'**
  String get lwMade;

  /// No description provided for @lwToDo.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้ทำ'**
  String get lwToDo;

  /// No description provided for @lwNotStarted.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่เริ่ม'**
  String get lwNotStarted;

  /// No description provided for @policiesRecorded.
  ///
  /// In th, this message translates to:
  /// **'กรมธรรม์ที่บันทึก'**
  String get policiesRecorded;

  /// No description provided for @lifeCover.
  ///
  /// In th, this message translates to:
  /// **'ทุนประกันชีวิต'**
  String get lifeCover;

  /// No description provided for @beneficiariesRecorded.
  ///
  /// In th, this message translates to:
  /// **'มีผู้รับประโยชน์'**
  String get beneficiariesRecorded;

  /// No description provided for @nextStepsTitle.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่ควรทำต่อ'**
  String get nextStepsTitle;

  /// No description provided for @sharePolicies.
  ///
  /// In th, this message translates to:
  /// **'กรมธรรม์ประกัน'**
  String get sharePolicies;

  /// No description provided for @sharesBackNothing.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้แบ่งปันอะไรกับคุณ'**
  String get sharesBackNothing;

  /// No description provided for @sharesBackSome.
  ///
  /// In th, this message translates to:
  /// **'แบ่งปันกับคุณ: {items}'**
  String sharesBackSome(String items);

  /// No description provided for @familyInsuranceEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีใครแบ่งปันกับคุณ'**
  String get familyInsuranceEmpty;

  /// No description provided for @policiesCount.
  ///
  /// In th, this message translates to:
  /// **'{count} กรมธรรม์'**
  String policiesCount(int count);

  /// No description provided for @noPolicyRecorded.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีกรมธรรม์ที่บันทึก'**
  String get noPolicyRecorded;

  /// No description provided for @policiesNotShared.
  ///
  /// In th, this message translates to:
  /// **'ไม่ได้แบ่งปัน'**
  String get policiesNotShared;

  /// No description provided for @reviewPolicies.
  ///
  /// In th, this message translates to:
  /// **'ดูกรมธรรม์'**
  String get reviewPolicies;

  /// No description provided for @qaProtect.
  ///
  /// In th, this message translates to:
  /// **'คุ้มครองคนที่รัก'**
  String get qaProtect;

  /// No description provided for @qaInvite.
  ///
  /// In th, this message translates to:
  /// **'ชวนสมาชิก'**
  String get qaInvite;

  /// No description provided for @qaPolicies.
  ///
  /// In th, this message translates to:
  /// **'ดูกรมธรรม์ที่แบ่งปัน'**
  String get qaPolicies;

  /// No description provided for @qaHelp.
  ///
  /// In th, this message translates to:
  /// **'ขอความช่วยเหลือ'**
  String get qaHelp;

  /// No description provided for @claimDeath.
  ///
  /// In th, this message translates to:
  /// **'เคลมมรณกรรม'**
  String get claimDeath;

  /// No description provided for @claimIllness.
  ///
  /// In th, this message translates to:
  /// **'เคลมโรคร้ายแรง'**
  String get claimIllness;

  /// No description provided for @claimAccident.
  ///
  /// In th, this message translates to:
  /// **'เคลมอุบัติเหตุ'**
  String get claimAccident;

  /// No description provided for @claimHospital.
  ///
  /// In th, this message translates to:
  /// **'เคลมค่ารักษาพยาบาล'**
  String get claimHospital;

  /// No description provided for @claimPreparing.
  ///
  /// In th, this message translates to:
  /// **'กำลังเตรียม'**
  String get claimPreparing;

  /// No description provided for @claimSubmitted.
  ///
  /// In th, this message translates to:
  /// **'ส่งแล้ว'**
  String get claimSubmitted;

  /// No description provided for @claimMoreDocs.
  ///
  /// In th, this message translates to:
  /// **'ขอเอกสารเพิ่ม'**
  String get claimMoreDocs;

  /// No description provided for @claimPaid.
  ///
  /// In th, this message translates to:
  /// **'ได้รับเงินแล้ว'**
  String get claimPaid;

  /// No description provided for @claimDeclined.
  ///
  /// In th, this message translates to:
  /// **'ถูกปฏิเสธ'**
  String get claimDeclined;

  /// No description provided for @claimClosed.
  ///
  /// In th, this message translates to:
  /// **'ปิดแล้ว'**
  String get claimClosed;

  /// No description provided for @claimsEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีการเคลม'**
  String get claimsEmpty;

  /// No description provided for @claimStart.
  ///
  /// In th, this message translates to:
  /// **'เริ่มเคลม'**
  String get claimStart;

  /// No description provided for @claimNeedsPolicy.
  ///
  /// In th, this message translates to:
  /// **'บันทึกกรมธรรม์ก่อนเริ่มเคลม'**
  String get claimNeedsPolicy;

  /// No description provided for @claimKind.
  ///
  /// In th, this message translates to:
  /// **'ประเภทการเคลม'**
  String get claimKind;

  /// No description provided for @claimStarted.
  ///
  /// In th, this message translates to:
  /// **'เริ่มเคลมแล้ว รายการเอกสารอยู่ในงานครอบครัว'**
  String get claimStarted;

  /// No description provided for @claimBy.
  ///
  /// In th, this message translates to:
  /// **'เริ่มโดย {name} · เอกสาร {done}/{total}'**
  String claimBy(String name, int done, int total);

  /// No description provided for @claimInsurerContact.
  ///
  /// In th, this message translates to:
  /// **'ติดต่อบริษัทประกัน'**
  String get claimInsurerContact;

  /// No description provided for @claimStatus.
  ///
  /// In th, this message translates to:
  /// **'สถานะ (บันทึกเอง)'**
  String get claimStatus;

  /// No description provided for @claimAskHelp.
  ///
  /// In th, this message translates to:
  /// **'ขอให้ทีมมิตรช่วย'**
  String get claimAskHelp;

  /// No description provided for @claimHelpAsked.
  ///
  /// In th, this message translates to:
  /// **'ทีมมิตรได้รับคำขอแล้ว'**
  String get claimHelpAsked;

  /// No description provided for @myInsuranceRequests.
  ///
  /// In th, this message translates to:
  /// **'คำขอประกันของฉัน'**
  String get myInsuranceRequests;

  /// No description provided for @myInsuranceRequestsBody.
  ///
  /// In th, this message translates to:
  /// **'ติดตามสถานะคำขอที่ส่งถึงบริษัทประกัน'**
  String get myInsuranceRequestsBody;

  /// No description provided for @consentsWaiting.
  ///
  /// In th, this message translates to:
  /// **'มี {count} คำขอรอความยินยอมจากคุณ'**
  String consentsWaiting(int count);

  /// No description provided for @premiumRange.
  ///
  /// In th, this message translates to:
  /// **'เบี้ยโดยประมาณ'**
  String get premiumRange;

  /// No description provided for @premiumRangeValue.
  ///
  /// In th, this message translates to:
  /// **'{min}–{max} ต่อปี'**
  String premiumRangeValue(String min, String max);

  /// No description provided for @illustrativeNote.
  ///
  /// In th, this message translates to:
  /// **'ตัวเลขเพื่อประกอบความเข้าใจเท่านั้น ไม่ใช่ใบเสนอราคา บริษัทประกันเป็นผู้พิจารณา'**
  String get illustrativeNote;

  /// No description provided for @benefitsTitle.
  ///
  /// In th, this message translates to:
  /// **'ความคุ้มครอง'**
  String get benefitsTitle;

  /// No description provided for @conditionsTitle.
  ///
  /// In th, this message translates to:
  /// **'เงื่อนไข'**
  String get conditionsTitle;

  /// No description provided for @exclusionsTitle.
  ///
  /// In th, this message translates to:
  /// **'ข้อยกเว้น'**
  String get exclusionsTitle;

  /// No description provided for @signUpToAsk.
  ///
  /// In th, this message translates to:
  /// **'สมัครสมาชิกเพื่อขอให้บริษัทประกันติดต่อ'**
  String get signUpToAsk;

  /// No description provided for @askInsurerTitle.
  ///
  /// In th, this message translates to:
  /// **'ขอให้บริษัทประกันติดต่อ'**
  String get askInsurerTitle;

  /// No description provided for @askFor.
  ///
  /// In th, this message translates to:
  /// **'สำหรับ'**
  String get askFor;

  /// No description provided for @askForMe.
  ///
  /// In th, this message translates to:
  /// **'ตัวฉันเอง'**
  String get askForMe;

  /// No description provided for @askConsultation.
  ///
  /// In th, this message translates to:
  /// **'ขอคำปรึกษา'**
  String get askConsultation;

  /// No description provided for @askQuote.
  ///
  /// In th, this message translates to:
  /// **'ขอใบเสนอราคา'**
  String get askQuote;

  /// No description provided for @askConsentMe.
  ///
  /// In th, this message translates to:
  /// **'ฉันยินยอมให้ส่งชื่อและอีเมลของฉันให้บริษัทประกันนี้'**
  String get askConsentMe;

  /// No description provided for @askConsentThem.
  ///
  /// In th, this message translates to:
  /// **'มิตรจะถาม{name}ก่อน ข้อมูลจะถึงบริษัทประกันเมื่อเขายินยอมเท่านั้น'**
  String askConsentThem(String name);

  /// No description provided for @askSend.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอ'**
  String get askSend;

  /// No description provided for @askSent.
  ///
  /// In th, this message translates to:
  /// **'ส่งถึงบริษัทประกันแล้ว'**
  String get askSent;

  /// No description provided for @askSentForConsent.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอความยินยอมแล้ว'**
  String get askSentForConsent;

  /// No description provided for @inquiriesEmpty.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีคำขอ'**
  String get inquiriesEmpty;

  /// No description provided for @inqForSomeone.
  ///
  /// In th, this message translates to:
  /// **'{requester} ขอให้ {subject}'**
  String inqForSomeone(String requester, String subject);

  /// No description provided for @inqAwaitingConsent.
  ///
  /// In th, this message translates to:
  /// **'รอความยินยอม'**
  String get inqAwaitingConsent;

  /// No description provided for @inqSent.
  ///
  /// In th, this message translates to:
  /// **'ส่งแล้ว'**
  String get inqSent;

  /// No description provided for @inqContacted.
  ///
  /// In th, this message translates to:
  /// **'บริษัทติดต่อแล้ว'**
  String get inqContacted;

  /// No description provided for @inqApplying.
  ///
  /// In th, this message translates to:
  /// **'กำลังสมัคร'**
  String get inqApplying;

  /// No description provided for @inqIssued.
  ///
  /// In th, this message translates to:
  /// **'ออกกรมธรรม์แล้ว'**
  String get inqIssued;

  /// No description provided for @inqDeclined.
  ///
  /// In th, this message translates to:
  /// **'ไม่รับประกัน'**
  String get inqDeclined;

  /// No description provided for @inqWithdrawn.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกแล้ว'**
  String get inqWithdrawn;

  /// No description provided for @insurerNote.
  ///
  /// In th, this message translates to:
  /// **'ข้อความจากบริษัทประกัน'**
  String get insurerNote;

  /// No description provided for @consentAsk.
  ///
  /// In th, this message translates to:
  /// **'{requester} อยากให้ {insurer} ติดต่อคุณเรื่องประกันนี้ ยินยอมให้ส่งชื่อและอีเมลของคุณหรือไม่'**
  String consentAsk(String requester, String insurer);

  /// No description provided for @consentAgree.
  ///
  /// In th, this message translates to:
  /// **'ยินยอม'**
  String get consentAgree;

  /// No description provided for @consentDecline.
  ///
  /// In th, this message translates to:
  /// **'ไม่ยินยอม'**
  String get consentDecline;

  /// No description provided for @continueWithInsurer.
  ///
  /// In th, this message translates to:
  /// **'ไปต่อกับบริษัทประกัน'**
  String get continueWithInsurer;

  /// No description provided for @reviewIssuedPolicy.
  ///
  /// In th, this message translates to:
  /// **'ตรวจกรมธรรม์ที่ออกให้'**
  String get reviewIssuedPolicy;

  /// No description provided for @withdraw.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกคำขอ'**
  String get withdraw;

  /// No description provided for @needsReview.
  ///
  /// In th, this message translates to:
  /// **'รอตรวจ'**
  String get needsReview;

  /// No description provided for @analysisReferral.
  ///
  /// In th, this message translates to:
  /// **'ขอคุยกับผู้เชี่ยวชาญที่มีใบอนุญาต'**
  String get analysisReferral;

  /// No description provided for @goalDebts.
  ///
  /// In th, this message translates to:
  /// **'หนี้ที่ไม่อยากทิ้งไว้ให้ครอบครัว'**
  String get goalDebts;

  /// No description provided for @goalIncome.
  ///
  /// In th, this message translates to:
  /// **'รายได้ที่ครอบครัวต้องใช้'**
  String get goalIncome;

  /// No description provided for @goalEducation.
  ///
  /// In th, this message translates to:
  /// **'ค่าการศึกษาของลูก'**
  String get goalEducation;

  /// No description provided for @goalFuneral.
  ///
  /// In th, this message translates to:
  /// **'ค่าใช้จ่ายงานศพ'**
  String get goalFuneral;

  /// No description provided for @goalMedical.
  ///
  /// In th, this message translates to:
  /// **'ค่ารักษาพยาบาล'**
  String get goalMedical;

  /// No description provided for @goalOther.
  ///
  /// In th, this message translates to:
  /// **'อื่น ๆ'**
  String get goalOther;

  /// No description provided for @goalsSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกเป้าหมายแล้ว'**
  String get goalsSaved;

  /// No description provided for @analysisTitle.
  ///
  /// In th, this message translates to:
  /// **'วิเคราะห์ความคุ้มครอง'**
  String get analysisTitle;

  /// No description provided for @analysisQuestion.
  ///
  /// In th, this message translates to:
  /// **'ถ้ามีเรื่องไม่คาดคิดเกิดขึ้น คุณอยากคุ้มครองอะไร'**
  String get analysisQuestion;

  /// No description provided for @goalsTitle.
  ///
  /// In th, this message translates to:
  /// **'เป้าหมายของฉัน'**
  String get goalsTitle;

  /// No description provided for @bahtSuffix.
  ///
  /// In th, this message translates to:
  /// **'บาท'**
  String get bahtSuffix;

  /// No description provided for @coverRecorded.
  ///
  /// In th, this message translates to:
  /// **'ความคุ้มครองที่บันทึกไว้'**
  String get coverRecorded;

  /// No description provided for @questionsTitle.
  ///
  /// In th, this message translates to:
  /// **'คำถามสำหรับผู้เชี่ยวชาญ'**
  String get questionsTitle;

  /// No description provided for @questionsNote.
  ///
  /// In th, this message translates to:
  /// **'มิตรไม่แนะนำผลิตภัณฑ์หรือจำนวนเงิน ลองนำคำถามเหล่านี้ไปถามผู้เชี่ยวชาญที่มีใบอนุญาต'**
  String get questionsNote;

  /// No description provided for @renewalCalendar.
  ///
  /// In th, this message translates to:
  /// **'ปฏิทินต่ออายุ 12 เดือน'**
  String get renewalCalendar;

  /// No description provided for @therapistConfirmed.
  ///
  /// In th, this message translates to:
  /// **'นัดแรกยืนยันแล้ว: {when}'**
  String therapistConfirmed(String when);

  /// No description provided for @therapistAccepted.
  ///
  /// In th, this message translates to:
  /// **'นักบำบัดรับนัดแล้ว รอยืนยันวันเวลา'**
  String get therapistAccepted;

  /// No description provided for @therapistDeclined.
  ///
  /// In th, this message translates to:
  /// **'นักบำบัดรับนัดไม่ได้ ทีมมิตรจะช่วยหาท่านอื่น'**
  String get therapistDeclined;

  /// No description provided for @therapistPending.
  ///
  /// In th, this message translates to:
  /// **'รอนักบำบัดตอบรับ'**
  String get therapistPending;

  /// No description provided for @optSelf.
  ///
  /// In th, this message translates to:
  /// **'ตัวฉันเอง'**
  String get optSelf;

  /// No description provided for @assistantTitle.
  ///
  /// In th, this message translates to:
  /// **'ถามมิตร'**
  String get assistantTitle;

  /// No description provided for @assistantNote.
  ///
  /// In th, this message translates to:
  /// **'มิตรตอบจากบทความที่ทีมตรวจแล้วเท่านั้น ไม่อ่านข้อมูลส่วนตัวของคุณ และไม่ให้คำแนะนำทางการเงิน กฎหมาย หรือการแพทย์'**
  String get assistantNote;

  /// No description provided for @assistantHint.
  ///
  /// In th, this message translates to:
  /// **'ถามเรื่องประกัน การเคลม Living Will หรือสิ่งที่ต้องทำหลังการสูญเสีย'**
  String get assistantHint;

  /// No description provided for @talkToPerson.
  ///
  /// In th, this message translates to:
  /// **'คุยกับคน'**
  String get talkToPerson;

  /// No description provided for @articleSource.
  ///
  /// In th, this message translates to:
  /// **'ที่มา: {source} · ตรวจเมื่อ {reviewed}'**
  String articleSource(String source, String reviewed);

  /// No description provided for @demoNote.
  ///
  /// In th, this message translates to:
  /// **'เดโมนี้ใช้ข้อมูลสมมติและไม่ต้องต่ออินเทอร์เน็ต สิ่งที่เปลี่ยนจะหายเมื่อปิดแอป'**
  String get demoNote;

  /// No description provided for @demoPick.
  ///
  /// In th, this message translates to:
  /// **'ลองใช้มิตรในฐานะ'**
  String get demoPick;

  /// No description provided for @demoAlex.
  ///
  /// In th, this message translates to:
  /// **'ดูแลการคุ้มครองของครอบครัว: กรมธรรม์ ผู้รับประโยชน์ การเคลม'**
  String get demoAlex;

  /// No description provided for @demoPloy.
  ///
  /// In th, this message translates to:
  /// **'คู่สมรสของอเล็กซ์ ผู้ประสานงานครอบครัว'**
  String get demoPloy;

  /// No description provided for @demoPrasert.
  ///
  /// In th, this message translates to:
  /// **'พ่อของอเล็กซ์ มีคำขอประกันรอความยินยอม'**
  String get demoPrasert;

  /// No description provided for @demoMali.
  ///
  /// In th, this message translates to:
  /// **'วางแผนล่วงหน้า: Living Will งานศพ และครอบครัว'**
  String get demoMali;

  /// No description provided for @demoFah.
  ///
  /// In th, this message translates to:
  /// **'ลูกสาวของคุณมะลิ ผู้ประสานงานครอบครัว'**
  String get demoFah;

  /// No description provided for @demoNamsai.
  ///
  /// In th, this message translates to:
  /// **'หลังการสูญเสียแม่ กำลังเคลมประกันชีวิต'**
  String get demoNamsai;

  /// No description provided for @demoReadOnly.
  ///
  /// In th, this message translates to:
  /// **'นี่คือเดโม ส่วนนี้ไม่ได้บันทึก ส่วนอื่นของเดโมใช้ได้ตามปกติ'**
  String get demoReadOnly;

  /// No description provided for @demoNoData.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีข้อมูลส่วนนี้ในเดโม'**
  String get demoNoData;

  /// No description provided for @demoOwnAccount.
  ///
  /// In th, this message translates to:
  /// **'สร้างบัญชีเดโมของฉันเอง'**
  String get demoOwnAccount;

  /// No description provided for @noteShow.
  ///
  /// In th, this message translates to:
  /// **'ดูหมายเหตุ'**
  String get noteShow;

  /// No description provided for @moreDetails.
  ///
  /// In th, this message translates to:
  /// **'รายละเอียดเพิ่ม'**
  String get moreDetails;

  /// No description provided for @rightsTitle.
  ///
  /// In th, this message translates to:
  /// **'สิทธิการรักษาพยาบาล'**
  String get rightsTitle;

  /// No description provided for @rightsCheckTitle.
  ///
  /// In th, this message translates to:
  /// **'ตรวจสิทธิของคุณ'**
  String get rightsCheckTitle;

  /// No description provided for @rightsCheckBody.
  ///
  /// In th, this message translates to:
  /// **'บัตรทอง ประกันสังคม หรือข้าราชการ เตรียมเลขบัตรประชาชนไว้'**
  String get rightsCheckBody;

  /// No description provided for @rightsNhso.
  ///
  /// In th, this message translates to:
  /// **'บัตรทอง'**
  String get rightsNhso;

  /// No description provided for @rightsSso.
  ///
  /// In th, this message translates to:
  /// **'ประกันสังคม'**
  String get rightsSso;

  /// No description provided for @rightsSocial.
  ///
  /// In th, this message translates to:
  /// **'ช่วยเหลือสังคม'**
  String get rightsSocial;

  /// No description provided for @rightsUcTitle.
  ///
  /// In th, this message translates to:
  /// **'บัตรทอง (30 บาท)'**
  String get rightsUcTitle;

  /// No description provided for @rightsUc1.
  ///
  /// In th, this message translates to:
  /// **'สำหรับคนไทยที่ไม่มีประกันสังคมหรือสิทธิข้าราชการ'**
  String get rightsUc1;

  /// No description provided for @rightsUc2.
  ///
  /// In th, this message translates to:
  /// **'ใช้บัตรประชาชน ไปหน่วยบริการที่ลงทะเบียนหรือที่ร่วม 30 บาทรักษาทุกที่'**
  String get rightsUc2;

  /// No description provided for @rightsUc3.
  ///
  /// In th, this message translates to:
  /// **'ฉุกเฉินวิกฤต เข้าโรงพยาบาลที่ใกล้ที่สุดได้'**
  String get rightsUc3;

  /// No description provided for @rightsPalliativeTitle.
  ///
  /// In th, this message translates to:
  /// **'ดูแลแบบประคับประคอง'**
  String get rightsPalliativeTitle;

  /// No description provided for @rightsPal1.
  ///
  /// In th, this message translates to:
  /// **'ใช้สิทธิได้ทั้งที่โรงพยาบาลและที่บ้าน'**
  String get rightsPal1;

  /// No description provided for @rightsPal2.
  ///
  /// In th, this message translates to:
  /// **'ยาบรรเทาปวดและทีมสุขภาพเยี่ยมบ้าน'**
  String get rightsPal2;

  /// No description provided for @rightsPal3.
  ///
  /// In th, this message translates to:
  /// **'บางแห่งให้ยืมอุปกรณ์ เช่น เครื่องผลิตออกซิเจน'**
  String get rightsPal3;

  /// No description provided for @rightsAllowanceTitle.
  ///
  /// In th, this message translates to:
  /// **'เบี้ยยังชีพผู้สูงอายุ'**
  String get rightsAllowanceTitle;

  /// No description provided for @rightsAge.
  ///
  /// In th, this message translates to:
  /// **'อายุ {ages} ปี'**
  String rightsAge(String ages);

  /// No description provided for @rightsPerMonth.
  ///
  /// In th, this message translates to:
  /// **'{baht} บาท/เดือน'**
  String rightsPerMonth(int baht);

  /// No description provided for @rightsAllowanceHow.
  ///
  /// In th, this message translates to:
  /// **'ลงทะเบียนที่ อบต. เทศบาล หรือสำนักงานเขต ตามทะเบียนบ้าน'**
  String get rightsAllowanceHow;

  /// No description provided for @rightsElderTitle.
  ///
  /// In th, this message translates to:
  /// **'สิทธิผู้สูงอายุ'**
  String get rightsElderTitle;

  /// No description provided for @rightsElder1.
  ///
  /// In th, this message translates to:
  /// **'ช่องทางพิเศษในโรงพยาบาลรัฐ'**
  String get rightsElder1;

  /// No description provided for @rightsElder2.
  ///
  /// In th, this message translates to:
  /// **'ส่วนลดขนส่งสาธารณะบางประเภท แสดงบัตรประชาชน'**
  String get rightsElder2;

  /// No description provided for @rightsElder3.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัวที่ยากจนขอเงินช่วยจัดการศพได้'**
  String get rightsElder3;

  /// No description provided for @rightsCheckNote.
  ///
  /// In th, this message translates to:
  /// **'หลักเกณฑ์และจำนวนเงินอาจเปลี่ยน ตรวจกับหน่วยงานอีกครั้ง'**
  String get rightsCheckNote;

  /// No description provided for @rightsAsk.
  ///
  /// In th, this message translates to:
  /// **'ถามมิตรเรื่องสิทธิ'**
  String get rightsAsk;

  /// No description provided for @back.
  ///
  /// In th, this message translates to:
  /// **'ย้อนกลับ'**
  String get back;

  /// No description provided for @next.
  ///
  /// In th, this message translates to:
  /// **'ถัดไป'**
  String get next;

  /// No description provided for @packageSkip.
  ///
  /// In th, this message translates to:
  /// **'เลือกเอง'**
  String get packageSkip;

  /// No description provided for @optionalStep.
  ///
  /// In th, this message translates to:
  /// **'ไม่บังคับ ข้ามได้'**
  String get optionalStep;

  /// No description provided for @therapyChangeSearch.
  ///
  /// In th, this message translates to:
  /// **'เปลี่ยนการค้นหา'**
  String get therapyChangeSearch;

  /// No description provided for @therapyAboutThem.
  ///
  /// In th, this message translates to:
  /// **'เขาชื่ออะไร อายุเท่าไร'**
  String get therapyAboutThem;

  /// No description provided for @planGroupAhead.
  ///
  /// In th, this message translates to:
  /// **'วางแผนล่วงหน้า'**
  String get planGroupAhead;

  /// No description provided for @planGroupAfter.
  ///
  /// In th, this message translates to:
  /// **'สำหรับวันข้างหน้า'**
  String get planGroupAfter;

  /// No description provided for @navWishes.
  ///
  /// In th, this message translates to:
  /// **'ความต้องการ'**
  String get navWishes;

  /// No description provided for @navFuneral.
  ///
  /// In th, this message translates to:
  /// **'งานศพ'**
  String get navFuneral;

  /// No description provided for @navFamily.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัว'**
  String get navFamily;

  /// No description provided for @backToStart.
  ///
  /// In th, this message translates to:
  /// **'กลับหน้าแรก'**
  String get backToStart;

  /// No description provided for @startTitle.
  ///
  /// In th, this message translates to:
  /// **'เริ่มที่นี่'**
  String get startTitle;

  /// No description provided for @startIntro.
  ///
  /// In th, this message translates to:
  /// **'ทำทีละขั้น ไม่ต้องรีบ'**
  String get startIntro;

  /// No description provided for @step1Title.
  ///
  /// In th, this message translates to:
  /// **'บอกความต้องการของคุณ'**
  String get step1Title;

  /// No description provided for @step1Body.
  ///
  /// In th, this message translates to:
  /// **'คุยกับมิตร แล้วทำหนังสือแสดงเจตนา'**
  String get step1Body;

  /// No description provided for @step2Title.
  ///
  /// In th, this message translates to:
  /// **'วางแผนงานศพ'**
  String get step2Title;

  /// No description provided for @step2Body.
  ///
  /// In th, this message translates to:
  /// **'เลือกสถานที่และบริการ เห็นราคาก่อนจ่าย'**
  String get step2Body;

  /// No description provided for @step3Title.
  ///
  /// In th, this message translates to:
  /// **'ชวนครอบครัว'**
  String get step3Title;

  /// No description provided for @step3Body.
  ///
  /// In th, this message translates to:
  /// **'เชิญครอบครัวและแบ่งปันสิ่งที่จำเป็น'**
  String get step3Body;

  /// No description provided for @stepStart.
  ///
  /// In th, this message translates to:
  /// **'เริ่ม'**
  String get stepStart;

  /// No description provided for @stepContinue.
  ///
  /// In th, this message translates to:
  /// **'ทำต่อ'**
  String get stepContinue;

  /// No description provided for @stepReview.
  ///
  /// In th, this message translates to:
  /// **'ดูอีกครั้ง'**
  String get stepReview;

  /// No description provided for @stepDoneLabel.
  ///
  /// In th, this message translates to:
  /// **'เสร็จแล้ว'**
  String get stepDoneLabel;

  /// No description provided for @guideOpen.
  ///
  /// In th, this message translates to:
  /// **'วิธีใช้มิตร'**
  String get guideOpen;

  /// No description provided for @guide1Title.
  ///
  /// In th, this message translates to:
  /// **'ความต้องการของคุณ'**
  String get guide1Title;

  /// No description provided for @guide1Body.
  ///
  /// In th, this message translates to:
  /// **'เล่าให้มิตรฟังว่าคุณกังวลเรื่องอะไร มิตรจะช่วยทำหนังสือแสดงเจตนา ให้หมอรู้ว่าคุณเลือกอะไร'**
  String get guide1Body;

  /// No description provided for @guide2Title.
  ///
  /// In th, this message translates to:
  /// **'งานศพ'**
  String get guide2Title;

  /// No description provided for @guide2Body.
  ///
  /// In th, this message translates to:
  /// **'เลือกวัด โลงศพ ดอกไม้ และอาหาร เห็นราคารวมก่อนจ่าย'**
  String get guide2Body;

  /// No description provided for @guide3Title.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัว'**
  String get guide3Title;

  /// No description provided for @guide3Body.
  ///
  /// In th, this message translates to:
  /// **'เชิญครอบครัว แบ่งปันเอกสาร และจัดคนดูแลใจให้คนที่คุณรัก'**
  String get guide3Body;

  /// No description provided for @guideDone.
  ///
  /// In th, this message translates to:
  /// **'เริ่มใช้งาน'**
  String get guideDone;

  /// No description provided for @guideSkip.
  ///
  /// In th, this message translates to:
  /// **'ข้าม'**
  String get guideSkip;

  /// No description provided for @wishesIntro.
  ///
  /// In th, this message translates to:
  /// **'เล่าให้มิตรฟังว่าอะไรสำคัญกับคุณ'**
  String get wishesIntro;

  /// No description provided for @wishesCare.
  ///
  /// In th, this message translates to:
  /// **'ความต้องการด้านการดูแล'**
  String get wishesCare;

  /// No description provided for @familyIntro.
  ///
  /// In th, this message translates to:
  /// **'ให้ครอบครัวรู้แผนของคุณ'**
  String get familyIntro;

  /// No description provided for @familyInviteButton.
  ///
  /// In th, this message translates to:
  /// **'เชิญครอบครัว'**
  String get familyInviteButton;

  /// No description provided for @familyNone.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้เชิญใคร'**
  String get familyNone;

  /// No description provided for @familySecWishes.
  ///
  /// In th, this message translates to:
  /// **'ความต้องการ'**
  String get familySecWishes;

  /// No description provided for @startProgress.
  ///
  /// In th, this message translates to:
  /// **'เสร็จแล้ว {done} จาก {total}'**
  String startProgress(String done, String total);

  /// No description provided for @guideStep.
  ///
  /// In th, this message translates to:
  /// **'ขั้นที่ {n}'**
  String guideStep(String n);

  /// No description provided for @passingReportTitle.
  ///
  /// In th, this message translates to:
  /// **'มีคนแจ้งว่าคุณจากไปแล้ว'**
  String get passingReportTitle;

  /// No description provided for @passingReportBody.
  ///
  /// In th, this message translates to:
  /// **'ทีมมิตรยังไม่ได้ยืนยัน และยังไม่มีการส่งสิ่งใดออกไป หากคุณกำลังอ่านข้อความนี้ แปลว่าแจ้งผิด บอกเราได้เลย แล้วครอบครัวจะทราบ'**
  String get passingReportBody;

  /// No description provided for @passingReportWithdraw.
  ///
  /// In th, this message translates to:
  /// **'ฉันยังอยู่ แจ้งผิด'**
  String get passingReportWithdraw;

  /// No description provided for @passingReportWithdrawn.
  ///
  /// In th, this message translates to:
  /// **'ขอบคุณค่ะ เราแจ้งครอบครัวแล้วว่าเป็นความผิดพลาด'**
  String get passingReportWithdrawn;

  /// No description provided for @caseUnderReviewTitle.
  ///
  /// In th, this message translates to:
  /// **'ทีมมิตรกำลังตรวจสอบอยู่ตอนนี้'**
  String get caseUnderReviewTitle;

  /// No description provided for @caseDisputedTitle.
  ///
  /// In th, this message translates to:
  /// **'มีคนแจ้งว่าการยืนยันไม่ถูกต้อง'**
  String get caseDisputedTitle;

  /// No description provided for @caseDisputedBody.
  ///
  /// In th, this message translates to:
  /// **'ทีมมิตรกำลังตรวจสอบอีกครั้ง ระหว่างนี้จะยังไม่เปิดเผยสิ่งที่รอการยืนยันเพิ่ม'**
  String get caseDisputedBody;

  /// No description provided for @passingDispute.
  ///
  /// In th, this message translates to:
  /// **'การยืนยันนี้ไม่ถูกต้อง'**
  String get passingDispute;

  /// No description provided for @passingDisputeTitle.
  ///
  /// In th, this message translates to:
  /// **'แจ้งทีมมิตรว่าไม่ถูกต้อง?'**
  String get passingDisputeTitle;

  /// No description provided for @passingDisputeBody.
  ///
  /// In th, this message translates to:
  /// **'ทีมจะตรวจสอบอีกครั้ง ระหว่างนี้เอกสารและข้อความที่รอการยืนยันจะถูกปิดอีกครั้ง สิ่งที่มีคนอ่านไปแล้วเรียกคืนไม่ได้'**
  String get passingDisputeBody;

  /// No description provided for @passingDisputeNote.
  ///
  /// In th, this message translates to:
  /// **'เกิดอะไรขึ้น (ไม่บังคับ)'**
  String get passingDisputeNote;

  /// No description provided for @passingDisputeSent.
  ///
  /// In th, this message translates to:
  /// **'ส่งแล้ว ทีมมิตรจะตรวจสอบอีกครั้งและแจ้งทุกคน'**
  String get passingDisputeSent;

  /// No description provided for @passingVerifiedSelfTitle.
  ///
  /// In th, this message translates to:
  /// **'ทีมมิตรยืนยันว่าคุณเสียชีวิตแล้ว'**
  String get passingVerifiedSelfTitle;

  /// No description provided for @passingVerifiedSelfBody.
  ///
  /// In th, this message translates to:
  /// **'ถ้าคุณกำลังอ่านข้อความนี้ แปลว่าเป็นความผิดพลาด แจ้งเราตอนนี้ แล้วเราจะหยุดเปิดเผยข้อมูลเพิ่ม'**
  String get passingVerifiedSelfBody;

  /// No description provided for @inviteRevoke.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกคำเชิญ'**
  String get inviteRevoke;

  /// No description provided for @inviteRevoked.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกคำเชิญแล้ว รหัสนี้ใช้ไม่ได้อีก'**
  String get inviteRevoked;

  /// No description provided for @reauthTitle.
  ///
  /// In th, this message translates to:
  /// **'ใส่รหัสผ่านอีกครั้ง'**
  String get reauthTitle;

  /// No description provided for @reauthBody.
  ///
  /// In th, this message translates to:
  /// **'เราขอยืนยันว่าเป็นคุณก่อนให้ผู้อื่นเห็นข้อมูลมากขึ้น หรือก่อนดาวน์โหลดข้อมูล'**
  String get reauthBody;

  /// No description provided for @reauthConfirm.
  ///
  /// In th, this message translates to:
  /// **'ดำเนินการต่อ'**
  String get reauthConfirm;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'th'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'th':
      return AppLocalizationsTh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
