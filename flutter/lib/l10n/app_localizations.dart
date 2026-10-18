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

  /// No description provided for @switchToMock.
  ///
  /// In th, this message translates to:
  /// **'สลับไปใช้ข้อมูล DEMO (mock)'**
  String get switchToMock;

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

  /// No description provided for @navPlan.
  ///
  /// In th, this message translates to:
  /// **'แผน'**
  String get navPlan;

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
  /// **'เตรียมสิ่งสำคัญไว้ล่วงหน้า ในแบบที่เป็นคุณ'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In th, this message translates to:
  /// **'มิตรช่วยวางแผนเรื่อง Living Will งานศพ ทรัพย์สิน และคำฝากถึงคนที่คุณรัก ทีละขั้น ไม่เร่งรีบ'**
  String get welcomeBody;

  /// No description provided for @welcomeWho.
  ///
  /// In th, this message translates to:
  /// **'คุณคือใคร'**
  String get welcomeWho;

  /// No description provided for @welcomePatient.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วย / ผู้ที่อยากวางแผนให้ตัวเอง'**
  String get welcomePatient;

  /// No description provided for @welcomePatientBody.
  ///
  /// In th, this message translates to:
  /// **'ตอบคำถามสั้น ๆ แล้วรับแผนเฉพาะคุณ'**
  String get welcomePatientBody;

  /// No description provided for @welcomeFamily.
  ///
  /// In th, this message translates to:
  /// **'สมาชิกครอบครัว'**
  String get welcomeFamily;

  /// No description provided for @welcomeFamilyBody.
  ///
  /// In th, this message translates to:
  /// **'ใช้รหัสเชิญจากผู้ป่วยเพื่อสมัครใช้งาน'**
  String get welcomeFamilyBody;

  /// No description provided for @haveAccount.
  ///
  /// In th, this message translates to:
  /// **'มีบัญชีแล้ว?'**
  String get haveAccount;

  /// No description provided for @haveAccountSignIn.
  ///
  /// In th, this message translates to:
  /// **'มีบัญชีแล้ว เข้าสู่ระบบ'**
  String get haveAccountSignIn;

  /// No description provided for @noAccount.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีบัญชี?'**
  String get noAccount;

  /// No description provided for @respectTitle.
  ///
  /// In th, this message translates to:
  /// **'เราเคารพทุกการตัดสินใจของคุณ'**
  String get respectTitle;

  /// No description provided for @respectBody.
  ///
  /// In th, this message translates to:
  /// **'การเตรียมตัวล่วงหน้าไม่ได้แปลว่าเวลาใกล้หมด หลายคนวางแผนตั้งแต่ยังแข็งแรง เพื่อให้คนที่รักไม่ต้องเดาว่าคุณต้องการอะไร'**
  String get respectBody;

  /// No description provided for @respectPoint1.
  ///
  /// In th, this message translates to:
  /// **'ตอบเท่าที่สบายใจ ข้ามได้ และกลับมาแก้ได้ทุกเมื่อ'**
  String get respectPoint1;

  /// No description provided for @respectPoint2.
  ///
  /// In th, this message translates to:
  /// **'คุณเป็นผู้ตัดสินใจว่าใครเห็นอะไร'**
  String get respectPoint2;

  /// No description provided for @respectPoint3.
  ///
  /// In th, this message translates to:
  /// **'แผนนี้เป็นของคุณ ไม่ใช่สัญญาผูกมัด'**
  String get respectPoint3;

  /// No description provided for @respectContinue.
  ///
  /// In th, this message translates to:
  /// **'เริ่มตอบคำถาม'**
  String get respectContinue;

  /// No description provided for @questionsSourceNote.
  ///
  /// In th, this message translates to:
  /// **'คำถามและแผนมาจากระบบของทีม (โหมด DEMO ใช้ชุดคำถามในเครื่อง) เป็นข้อมูลทั่วไป ไม่ใช่คำแนะนำทางกฎหมายหรือการแพทย์'**
  String get questionsSourceNote;

  /// No description provided for @keepPlan.
  ///
  /// In th, this message translates to:
  /// **'เก็บแผนนี้ไว้ สมัครใช้งาน'**
  String get keepPlan;

  /// No description provided for @startQuestions.
  ///
  /// In th, this message translates to:
  /// **'เริ่มตอบคำถาม'**
  String get startQuestions;

  /// No description provided for @qReadiness.
  ///
  /// In th, this message translates to:
  /// **'ตอนนี้คุณรู้สึกว่าเตรียมตัวไว้แค่ไหน'**
  String get qReadiness;

  /// No description provided for @qReadinessHelp.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีคำตอบที่ถูกหรือผิด'**
  String get qReadinessHelp;

  /// No description provided for @optNotStarted.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้เริ่มเลย'**
  String get optNotStarted;

  /// No description provided for @optThought.
  ///
  /// In th, this message translates to:
  /// **'เคยคิดไว้บ้าง'**
  String get optThought;

  /// No description provided for @optStarted.
  ///
  /// In th, this message translates to:
  /// **'เริ่มทำไปบางส่วน'**
  String get optStarted;

  /// No description provided for @optMostly.
  ///
  /// In th, this message translates to:
  /// **'เกือบพร้อมแล้ว'**
  String get optMostly;

  /// No description provided for @qTopics.
  ///
  /// In th, this message translates to:
  /// **'เรื่องไหนที่คุณอยากเตรียมไว้'**
  String get qTopics;

  /// No description provided for @qTopicsHelp.
  ///
  /// In th, this message translates to:
  /// **'เลือกได้หลายข้อ'**
  String get qTopicsHelp;

  /// No description provided for @optTopicLivingWill.
  ///
  /// In th, this message translates to:
  /// **'ทำ Living Will'**
  String get optTopicLivingWill;

  /// No description provided for @optTopicLovedOne.
  ///
  /// In th, this message translates to:
  /// **'มีคนที่ห่วงใยอยากให้รู้เรื่อง'**
  String get optTopicLovedOne;

  /// No description provided for @optTopicAssets.
  ///
  /// In th, this message translates to:
  /// **'จัดการทรัพย์สิน'**
  String get optTopicAssets;

  /// No description provided for @optTopicFuneral.
  ///
  /// In th, this message translates to:
  /// **'เตรียมงานศพ'**
  String get optTopicFuneral;

  /// No description provided for @optTopicLawyer.
  ///
  /// In th, this message translates to:
  /// **'ให้ทนายช่วยทำพินัยกรรม'**
  String get optTopicLawyer;

  /// No description provided for @optTopicHouse.
  ///
  /// In th, this message translates to:
  /// **'ทำความสะอาดบ้าน / ย้ายของที่ไม่ใช้'**
  String get optTopicHouse;

  /// No description provided for @optTopicMessage.
  ///
  /// In th, this message translates to:
  /// **'ฝากข้อความถึงคนที่รัก'**
  String get optTopicMessage;

  /// No description provided for @optTopicDigital.
  ///
  /// In th, this message translates to:
  /// **'บัญชีโซเชียลและออนไลน์ที่ต้องปิด'**
  String get optTopicDigital;

  /// No description provided for @optTopicUnsure.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่แน่ใจ ช่วยแนะนำ'**
  String get optTopicUnsure;

  /// No description provided for @qLivingWill.
  ///
  /// In th, this message translates to:
  /// **'คุณรู้จัก Living Will หรือยัง'**
  String get qLivingWill;

  /// No description provided for @qLivingWillHelp.
  ///
  /// In th, this message translates to:
  /// **'หนังสือแสดงเจตนาเรื่องการรักษาในวาระสุดท้าย ตามมาตรา 12 พ.ร.บ.สุขภาพแห่งชาติ'**
  String get qLivingWillHelp;

  /// No description provided for @optNeverHeard.
  ///
  /// In th, this message translates to:
  /// **'ไม่เคยได้ยิน'**
  String get optNeverHeard;

  /// No description provided for @optNotMade.
  ///
  /// In th, this message translates to:
  /// **'รู้จัก แต่ยังไม่ได้ทำ'**
  String get optNotMade;

  /// No description provided for @optMade.
  ///
  /// In th, this message translates to:
  /// **'ทำไว้แล้ว'**
  String get optMade;

  /// No description provided for @qReligion.
  ///
  /// In th, this message translates to:
  /// **'งานศพควรเป็นพิธีแบบใด'**
  String get qReligion;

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

  /// No description provided for @qLovedOne.
  ///
  /// In th, this message translates to:
  /// **'คนที่คุณห่วงใยที่สุดคือใคร'**
  String get qLovedOne;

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

  /// No description provided for @optFriend.
  ///
  /// In th, this message translates to:
  /// **'เพื่อน'**
  String get optFriend;

  /// No description provided for @qAssets.
  ///
  /// In th, this message translates to:
  /// **'มีทรัพย์สินประเภทใดบ้างที่ต้องจัดการ'**
  String get qAssets;

  /// No description provided for @qPickAny.
  ///
  /// In th, this message translates to:
  /// **'เลือกได้หลายข้อ'**
  String get qPickAny;

  /// No description provided for @optProperty.
  ///
  /// In th, this message translates to:
  /// **'บ้าน / ที่ดิน'**
  String get optProperty;

  /// No description provided for @optBank.
  ///
  /// In th, this message translates to:
  /// **'บัญชีธนาคาร'**
  String get optBank;

  /// No description provided for @optVehicle.
  ///
  /// In th, this message translates to:
  /// **'รถยนต์'**
  String get optVehicle;

  /// No description provided for @optInvestment.
  ///
  /// In th, this message translates to:
  /// **'หุ้น / กองทุน / ประกัน'**
  String get optInvestment;

  /// No description provided for @qWill.
  ///
  /// In th, this message translates to:
  /// **'ตอนนี้มีพินัยกรรมหรือยัง'**
  String get qWill;

  /// No description provided for @optHasWill.
  ///
  /// In th, this message translates to:
  /// **'มีแล้ว'**
  String get optHasWill;

  /// No description provided for @optNeedLawyer.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มี อยากให้ทนายช่วย'**
  String get optNeedLawyer;

  /// No description provided for @optUnsure.
  ///
  /// In th, this message translates to:
  /// **'ไม่แน่ใจ'**
  String get optUnsure;

  /// No description provided for @qHouse.
  ///
  /// In th, this message translates to:
  /// **'อยากให้ช่วยเรื่องบ้านแบบไหน'**
  String get qHouse;

  /// No description provided for @optCleaning.
  ///
  /// In th, this message translates to:
  /// **'ทำความสะอาดบ้าน'**
  String get optCleaning;

  /// No description provided for @optMoveItems.
  ///
  /// In th, this message translates to:
  /// **'ขนย้ายของที่ไม่ใช้'**
  String get optMoveItems;

  /// No description provided for @optDonateItems.
  ///
  /// In th, this message translates to:
  /// **'บริจาคของ'**
  String get optDonateItems;

  /// No description provided for @qDigital.
  ///
  /// In th, this message translates to:
  /// **'มีบัญชีออนไลน์แบบไหนบ้าง'**
  String get qDigital;

  /// No description provided for @optSocial.
  ///
  /// In th, this message translates to:
  /// **'โซเชียลมีเดีย'**
  String get optSocial;

  /// No description provided for @optEmail.
  ///
  /// In th, this message translates to:
  /// **'อีเมล'**
  String get optEmail;

  /// No description provided for @optBanking.
  ///
  /// In th, this message translates to:
  /// **'แอปธนาคาร / e-wallet'**
  String get optBanking;

  /// No description provided for @optSubscriptions.
  ///
  /// In th, this message translates to:
  /// **'บริการรายเดือน'**
  String get optSubscriptions;

  /// No description provided for @qMessage.
  ///
  /// In th, this message translates to:
  /// **'อยากฝากข้อความถึงใครบ้าง'**
  String get qMessage;

  /// No description provided for @qMessageHelp.
  ///
  /// In th, this message translates to:
  /// **'พิมพ์ชื่อไว้ก่อน เขียนข้อความเต็มได้ภายหลังในเอกสาร (ข้ามได้)'**
  String get qMessageHelp;

  /// No description provided for @summaryNotStarted.
  ///
  /// In th, this message translates to:
  /// **'เริ่มจากสองเรื่องแรกก่อน ที่เหลือค่อย ๆ ทำได้'**
  String get summaryNotStarted;

  /// No description provided for @summaryThought.
  ///
  /// In th, this message translates to:
  /// **'คุณคิดไว้แล้ว ถึงเวลาเขียนให้คนอื่นเข้าใจตรงกัน'**
  String get summaryThought;

  /// No description provided for @summaryStarted.
  ///
  /// In th, this message translates to:
  /// **'คุณเริ่มไปแล้ว นี่คือสิ่งที่เหลือ'**
  String get summaryStarted;

  /// No description provided for @summaryMostly.
  ///
  /// In th, this message translates to:
  /// **'ใกล้พร้อมแล้ว ตรวจสิ่งสุดท้ายเหล่านี้'**
  String get summaryMostly;

  /// No description provided for @itemLivingWill.
  ///
  /// In th, this message translates to:
  /// **'ทำ Living Will'**
  String get itemLivingWill;

  /// No description provided for @itemLivingWillDetail.
  ///
  /// In th, this message translates to:
  /// **'ทำออนไลน์ผ่านระบบ e-Living Will ของ สช. แล้วบอกคนที่รับผิดชอบ'**
  String get itemLivingWillDetail;

  /// No description provided for @itemShareLivingWill.
  ///
  /// In th, this message translates to:
  /// **'บอกครอบครัวว่า Living Will อยู่ที่ไหน'**
  String get itemShareLivingWill;

  /// No description provided for @itemShareLivingWillDetail.
  ///
  /// In th, this message translates to:
  /// **'ให้คนที่รับผิดชอบรู้วิธีเปิดดู และติดต่อทีมเราเมื่อถึงเวลา'**
  String get itemShareLivingWillDetail;

  /// No description provided for @itemFuneral.
  ///
  /// In th, this message translates to:
  /// **'เลือกสถานที่ โลงศพ ดอกไม้ และอาหาร'**
  String get itemFuneral;

  /// No description provided for @itemFuneralDetail.
  ///
  /// In th, this message translates to:
  /// **'เลือกจากร้านใกล้บ้าน ดูราคารวม และชำระล่วงหน้าได้'**
  String get itemFuneralDetail;

  /// No description provided for @itemFuneralChristianDetail.
  ///
  /// In th, this message translates to:
  /// **'เลือกโบสถ์และร้านใกล้บ้าน ดูราคารวม และชำระล่วงหน้าได้'**
  String get itemFuneralChristianDetail;

  /// No description provided for @itemFuneralMuslimDetail.
  ///
  /// In th, this message translates to:
  /// **'พิธีอิสลามจัดภายใน 24 ชั่วโมง เลือกมัสยิดและบริการไว้ล่วงหน้าช่วยครอบครัวได้มาก'**
  String get itemFuneralMuslimDetail;

  /// No description provided for @itemFamily.
  ///
  /// In th, this message translates to:
  /// **'เชิญคนที่คุณห่วงใยเข้ามาในแอป'**
  String get itemFamily;

  /// No description provided for @itemFamilyDetail.
  ///
  /// In th, this message translates to:
  /// **'เขาจะเห็นเฉพาะสถานที่จัดงานและบริษัทที่ดูแลร่าง'**
  String get itemFamilyDetail;

  /// No description provided for @itemAssets.
  ///
  /// In th, this message translates to:
  /// **'ทำรายการทรัพย์สินและอัปโหลดเอกสาร'**
  String get itemAssets;

  /// No description provided for @itemAssetsDetail.
  ///
  /// In th, this message translates to:
  /// **'โฉนด สมุดบัญชี เล่มทะเบียนรถ กรมธรรม์'**
  String get itemAssetsDetail;

  /// No description provided for @itemKeepWill.
  ///
  /// In th, this message translates to:
  /// **'เก็บสำเนาพินัยกรรมไว้ในเอกสาร'**
  String get itemKeepWill;

  /// No description provided for @itemKeepWillDetail.
  ///
  /// In th, this message translates to:
  /// **'บอกว่าต้นฉบับเก็บไว้ที่ใด และใครเป็นผู้จัดการมรดก'**
  String get itemKeepWillDetail;

  /// No description provided for @itemLawyer.
  ///
  /// In th, this message translates to:
  /// **'ให้ทีมหาทนายช่วยทำพินัยกรรม'**
  String get itemLawyer;

  /// No description provided for @itemLawyerDetail.
  ///
  /// In th, this message translates to:
  /// **'เราจะโทรกลับเพื่อนัดทนาย'**
  String get itemLawyerDetail;

  /// No description provided for @itemHouse.
  ///
  /// In th, this message translates to:
  /// **'นัดทำความสะอาดบ้านและจัดการของ'**
  String get itemHouse;

  /// No description provided for @itemHouseDetail.
  ///
  /// In th, this message translates to:
  /// **'ทำความสะอาด ขนย้าย หรือบริจาคของที่ไม่ใช้'**
  String get itemHouseDetail;

  /// No description provided for @itemDigital.
  ///
  /// In th, this message translates to:
  /// **'ทำรายการบัญชีออนไลน์ที่ต้องปิด'**
  String get itemDigital;

  /// No description provided for @itemDigitalDetail.
  ///
  /// In th, this message translates to:
  /// **'จดชื่อบัญชีและสิ่งที่อยากให้ทำ (ห้ามจดรหัสผ่าน)'**
  String get itemDigitalDetail;

  /// No description provided for @itemMessage.
  ///
  /// In th, this message translates to:
  /// **'เขียนข้อความถึงคนที่รัก'**
  String get itemMessage;

  /// No description provided for @itemMessageDetail.
  ///
  /// In th, this message translates to:
  /// **'ส่งถึงพวกเขาเมื่อถึงเวลา'**
  String get itemMessageDetail;

  /// No description provided for @itemIdDocs.
  ///
  /// In th, this message translates to:
  /// **'อัปโหลดสำเนาบัตรประชาชนและทะเบียนบ้าน'**
  String get itemIdDocs;

  /// No description provided for @itemIdDocsDetail.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัวต้องใช้เมื่อแจ้งเสียชีวิตและจัดงาน'**
  String get itemIdDocsDetail;

  /// No description provided for @planTitle.
  ///
  /// In th, this message translates to:
  /// **'แผนของคุณ'**
  String get planTitle;

  /// No description provided for @planIntro.
  ///
  /// In th, this message translates to:
  /// **'เรียงตามลำดับความสำคัญ'**
  String get planIntro;

  /// No description provided for @yourPlanBelow.
  ///
  /// In th, this message translates to:
  /// **'แผนที่คุณเพิ่งได้รับ'**
  String get yourPlanBelow;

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

  /// No description provided for @signUpNeedsPlanTitle.
  ///
  /// In th, this message translates to:
  /// **'ตอบคำถามก่อนสมัคร'**
  String get signUpNeedsPlanTitle;

  /// No description provided for @signUpNeedsPlanBody.
  ///
  /// In th, this message translates to:
  /// **'แผนของคุณสร้างจากคำตอบ ใช้เวลาประมาณ 3 นาที'**
  String get signUpNeedsPlanBody;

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

  /// No description provided for @fieldAnswer.
  ///
  /// In th, this message translates to:
  /// **'คำตอบ'**
  String get fieldAnswer;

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

  /// No description provided for @securityTitle.
  ///
  /// In th, this message translates to:
  /// **'คำถามกันลืมรหัสผ่าน'**
  String get securityTitle;

  /// No description provided for @securityHelp.
  ///
  /// In th, this message translates to:
  /// **'ใช้ร่วมกับอีเมลเมื่อลืมรหัสผ่าน'**
  String get securityHelp;

  /// No description provided for @secCareMost.
  ///
  /// In th, this message translates to:
  /// **'คุณห่วงใยใครมากที่สุด'**
  String get secCareMost;

  /// No description provided for @secBirthPlace.
  ///
  /// In th, this message translates to:
  /// **'คุณเกิดที่จังหวัดอะไร'**
  String get secBirthPlace;

  /// No description provided for @secFirstSchool.
  ///
  /// In th, this message translates to:
  /// **'โรงเรียนแรกของคุณชื่ออะไร'**
  String get secFirstSchool;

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

  /// No description provided for @authWrongAnswer.
  ///
  /// In th, this message translates to:
  /// **'คำตอบไม่ถูกต้อง'**
  String get authWrongAnswer;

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

  /// No description provided for @forgotAnswerIntro.
  ///
  /// In th, this message translates to:
  /// **'ตอบคำถามที่ตั้งไว้ แล้วตั้งรหัสผ่านใหม่'**
  String get forgotAnswerIntro;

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

  /// No description provided for @planUpdatedOnSignIn.
  ///
  /// In th, this message translates to:
  /// **'บันทึกแผนใหม่ที่เพิ่งทำแทนแผนเดิมแล้ว'**
  String get planUpdatedOnSignIn;

  /// No description provided for @demoLoginsTitle.
  ///
  /// In th, this message translates to:
  /// **'บัญชีทดลอง'**
  String get demoLoginsTitle;

  /// No description provided for @demoLoginsBody.
  ///
  /// In th, this message translates to:
  /// **'รหัสผ่านของทั้งสองบัญชีคือ {password}'**
  String demoLoginsBody(String password);

  /// No description provided for @demoFillPatient.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วย: คุณสมศรี'**
  String get demoFillPatient;

  /// No description provided for @demoFillFamily.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัว: คุณวิทยา'**
  String get demoFillFamily;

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
  /// **'ทีมของเราจะโทรกลับภายใน 1 วันทำการเพื่อคุยรายละเอียดและค่าใช้จ่าย (DEMO ไม่มีการโทรจริง)'**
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
  /// **'หนังสือแสดงเจตนาไม่ประสงค์จะรับบริการสาธารณสุขที่เป็นไปเพียงเพื่อยืดการตายในวาระสุดท้ายของชีวิต ตามมาตรา 12 พ.ร.บ.สุขภาพแห่งชาติ พ.ศ. 2550'**
  String get lwWhatBody;

  /// No description provided for @lwPoint1.
  ///
  /// In th, this message translates to:
  /// **'ทำได้เมื่ออายุ 18 ปีขึ้นไป และมีสติสัมปชัญญะสมบูรณ์'**
  String get lwPoint1;

  /// No description provided for @lwPoint2.
  ///
  /// In th, this message translates to:
  /// **'ระบุได้ว่าต้องการหรือไม่ต้องการการรักษาแบบใด เช่น การใส่ท่อช่วยหายใจ'**
  String get lwPoint2;

  /// No description provided for @lwPoint3.
  ///
  /// In th, this message translates to:
  /// **'ยังได้รับการดูแลเพื่อบรรเทาความทุกข์ทรมานตามปกติ'**
  String get lwPoint3;

  /// No description provided for @lwPoint4.
  ///
  /// In th, this message translates to:
  /// **'แก้ไขได้ตลอด ฉบับล่าสุดคือฉบับที่ใช้'**
  String get lwPoint4;

  /// No description provided for @lwNotLastWill.
  ///
  /// In th, this message translates to:
  /// **'Living Will เป็นเรื่องการรักษา ไม่ใช่พินัยกรรมแบ่งทรัพย์สิน'**
  String get lwNotLastWill;

  /// No description provided for @lwMakeTitle.
  ///
  /// In th, this message translates to:
  /// **'ทำ e-Living Will ออนไลน์'**
  String get lwMakeTitle;

  /// No description provided for @lwMakeBody.
  ///
  /// In th, this message translates to:
  /// **'ระบบทางการของสำนักงานคณะกรรมการสุขภาพแห่งชาติ (สช.) ยืนยันตัวตนด้วย ThaiID'**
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
  /// **'เมื่อถึงเวลา ให้เขาติดต่อทีมของเรา เราช่วยจัดการให้ได้'**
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

  /// No description provided for @payQrDemo.
  ///
  /// In th, this message translates to:
  /// **'QR ตัวอย่าง'**
  String get payQrDemo;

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

  /// No description provided for @payDemoNote.
  ///
  /// In th, this message translates to:
  /// **'โหมด DEMO: ไม่มีการตัดเงินจริง กดปุ่มด้านล่างเพื่อจำลองว่า 2C2P ยืนยันแล้ว'**
  String get payDemoNote;

  /// No description provided for @paySimulate.
  ///
  /// In th, this message translates to:
  /// **'จำลองการชำระสำเร็จ'**
  String get paySimulate;

  /// No description provided for @paySuccess.
  ///
  /// In th, this message translates to:
  /// **'ชำระเงินสำเร็จ'**
  String get paySuccess;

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

  /// No description provided for @documentsIntro.
  ///
  /// In th, this message translates to:
  /// **'เก็บไฟล์ที่ครอบครัวต้องใช้ และเขียนข้อความถึงคนที่คุณรัก'**
  String get documentsIntro;

  /// No description provided for @filesTitle.
  ///
  /// In th, this message translates to:
  /// **'ไฟล์'**
  String get filesTitle;

  /// No description provided for @filesHelp.
  ///
  /// In th, this message translates to:
  /// **'สำเนาบัตร ทะเบียนบ้าน โฉนด กรมธรรม์'**
  String get filesHelp;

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

  /// No description provided for @messagesHelp.
  ///
  /// In th, this message translates to:
  /// **'ส่งถึงผู้รับเมื่อถึงเวลา'**
  String get messagesHelp;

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

  /// No description provided for @documentsDemoNote.
  ///
  /// In th, this message translates to:
  /// **'โหมด DEMO เก็บเพียงชื่อและขนาดไฟล์ในเครื่องนี้ อย่าอัปโหลดเอกสารจริง'**
  String get documentsDemoNote;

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

  /// No description provided for @familiesSubtitle.
  ///
  /// In th, this message translates to:
  /// **'เชิญครอบครัวให้เห็นสถานที่จัดงานและบริษัทที่ดูแลร่าง'**
  String get familiesSubtitle;

  /// No description provided for @manageFamily.
  ///
  /// In th, this message translates to:
  /// **'จัดการครอบครัว'**
  String get manageFamily;

  /// No description provided for @demoTitle.
  ///
  /// In th, this message translates to:
  /// **'เครื่องมือสาธิต'**
  String get demoTitle;

  /// No description provided for @demoBody.
  ///
  /// In th, this message translates to:
  /// **'ใช้ระหว่างนำเสนอเท่านั้น'**
  String get demoBody;

  /// No description provided for @demoAgePlan.
  ///
  /// In th, this message translates to:
  /// **'จำลองว่าผ่านไป 5 ปี'**
  String get demoAgePlan;

  /// No description provided for @demoAgePlanDone.
  ///
  /// In th, this message translates to:
  /// **'ย้อนวันที่แผนไป 5 ปีแล้ว'**
  String get demoAgePlanDone;

  /// No description provided for @demoReset.
  ///
  /// In th, this message translates to:
  /// **'รีเซ็ตข้อมูลสาธิต'**
  String get demoReset;

  /// No description provided for @demoResetTitle.
  ///
  /// In th, this message translates to:
  /// **'รีเซ็ตข้อมูลสาธิต?'**
  String get demoResetTitle;

  /// No description provided for @demoResetBody.
  ///
  /// In th, this message translates to:
  /// **'ลบทุกอย่างที่เปลี่ยนในเครื่องนี้ กลับเป็นข้อมูลตัวอย่าง และออกจากระบบ'**
  String get demoResetBody;

  /// No description provided for @familyIntro.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัวที่เข้าร่วมจะเห็นเฉพาะสถานที่จัดงานและบริษัทที่ดูแลร่าง พร้อมปุ่มแจ้งทีมเมื่อคุณจากไป'**
  String get familyIntro;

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

  /// No description provided for @familyJoinedBody.
  ///
  /// In th, this message translates to:
  /// **'เห็นสถานที่จัดงานและบริษัทที่ดูแลร่าง'**
  String get familyJoinedBody;

  /// No description provided for @familyHomeTitle.
  ///
  /// In th, this message translates to:
  /// **'แผนของ {name}'**
  String familyHomeTitle(String name);

  /// No description provided for @familyHomeIntro.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลที่ผู้ป่วยเลือกให้ครอบครัวรู้'**
  String get familyHomeIntro;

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
  /// **'เราจะโทรกลับเพื่อเริ่มจัดงานตามที่ผู้ป่วยเลือกไว้'**
  String get passingBody;

  /// No description provided for @passingReported.
  ///
  /// In th, this message translates to:
  /// **'แจ้งแล้วเมื่อ {date} ทีมจะติดต่อกลับ'**
  String passingReported(String date);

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
  /// **'ทีมของเราจะโทรหาคุณเพื่อยืนยันและเริ่มดำเนินการ (DEMO ไม่มีการแจ้งหน่วยงานใด)'**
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

  /// No description provided for @brandTagline.
  ///
  /// In th, this message translates to:
  /// **'เพื่อนร่วมทางที่อบอุ่น'**
  String get brandTagline;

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

  /// No description provided for @titleDocuments.
  ///
  /// In th, this message translates to:
  /// **'เอกสาร'**
  String get titleDocuments;

  /// No description provided for @chatTitle.
  ///
  /// In th, this message translates to:
  /// **'มิตร'**
  String get chatTitle;

  /// No description provided for @chatGreeting.
  ///
  /// In th, this message translates to:
  /// **'สวัสดีค่ะ มิตรอยู่ตรงนี้เพื่อช่วยเตรียมสิ่งที่สำคัญ ในจังหวะของคุณเอง'**
  String get chatGreeting;

  /// No description provided for @chatAskWorry.
  ///
  /// In th, this message translates to:
  /// **'ตอนนี้มีเรื่องไหนที่กังวลใจที่สุดคะ พิมพ์เล่าได้เลย หรือเลือกจากด้านล่าง'**
  String get chatAskWorry;

  /// No description provided for @chatNotSure.
  ///
  /// In th, this message translates to:
  /// **'ไม่เป็นไรเลยค่ะ หลายคนไม่รู้จะเริ่มตรงไหน นี่คือเรื่องที่คนส่วนใหญ่เตรียมไว้ เลือกได้หลายข้อ'**
  String get chatNotSure;

  /// No description provided for @chatAnythingElse.
  ///
  /// In th, this message translates to:
  /// **'มีเรื่องอื่นที่อยากเตรียมอีกไหมคะ'**
  String get chatAnythingElse;

  /// No description provided for @chatLeadLivingWill.
  ///
  /// In th, this message translates to:
  /// **'ถ้ากังวลว่าอาการจะทรมานขึ้น หรือไม่อยากได้การรักษาบางอย่างในวาระสุดท้าย Living Will ช่วยให้คุณเลือกไว้ล่วงหน้าได้ค่ะ คุณรู้จัก Living Will ไหมคะ'**
  String get chatLeadLivingWill;

  /// No description provided for @chatLeadLovedOne.
  ///
  /// In th, this message translates to:
  /// **'คนที่คุณห่วงจะไม่ต้องเผชิญเรื่องนี้ลำพังค่ะ คนที่คุณห่วงที่สุดคือใครคะ'**
  String get chatLeadLovedOne;

  /// No description provided for @chatLeadFuneral.
  ///
  /// In th, this message translates to:
  /// **'เรามาวางแผนงานให้เป็นแบบที่คุณต้องการกันค่ะ อยากให้เป็นพิธีแบบใดคะ'**
  String get chatLeadFuneral;

  /// No description provided for @chatLeadAssets.
  ///
  /// In th, this message translates to:
  /// **'ทรัพย์สินที่ต้องจัดการมีแบบไหนบ้างคะ'**
  String get chatLeadAssets;

  /// No description provided for @chatLeadLawyer.
  ///
  /// In th, this message translates to:
  /// **'เรื่องพินัยกรรม ตอนนี้มีแล้วหรือยังคะ'**
  String get chatLeadLawyer;

  /// No description provided for @chatLeadHouse.
  ///
  /// In th, this message translates to:
  /// **'อยากให้ช่วยเรื่องบ้านและข้าวของแบบไหนคะ'**
  String get chatLeadHouse;

  /// No description provided for @chatLeadDigital.
  ///
  /// In th, this message translates to:
  /// **'มีบัญชีออนไลน์แบบไหนบ้างที่ต้องจัดการคะ'**
  String get chatLeadDigital;

  /// No description provided for @chatLeadMessage.
  ///
  /// In th, this message translates to:
  /// **'อยากฝากข้อความถึงใครบ้างคะ พิมพ์ชื่อไว้ก่อนได้ค่ะ'**
  String get chatLeadMessage;

  /// No description provided for @chatLwExplain.
  ///
  /// In th, this message translates to:
  /// **'Living Will คือหนังสือแสดงเจตนาว่าคุณไม่ต้องการการรักษาที่เพียงยื้อการตาย เช่น การใส่ท่อช่วยหายใจ คุณยังได้รับการดูแลให้สบายตามปกติ ทำออนไลน์ได้ที่ระบบทางการ เมื่อกลับมา มิตรจะถามต่อค่ะ'**
  String get chatLwExplain;

  /// No description provided for @chatAskLwDone.
  ///
  /// In th, this message translates to:
  /// **'กลับมาแล้ว ทำ e-Living Will เสร็จไหมคะ'**
  String get chatAskLwDone;

  /// No description provided for @optDoneYes.
  ///
  /// In th, this message translates to:
  /// **'เสร็จแล้ว'**
  String get optDoneYes;

  /// No description provided for @optDoneNotYet.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่เสร็จ'**
  String get optDoneNotYet;

  /// No description provided for @chatLwDoneYes.
  ///
  /// In th, this message translates to:
  /// **'ดีมากค่ะ ครอบครัวจะรู้ว่าคุณต้องการอะไร'**
  String get chatLwDoneYes;

  /// No description provided for @chatLwDoneNotYet.
  ///
  /// In th, this message translates to:
  /// **'ไม่เป็นไรค่ะ ทำต่อเมื่อพร้อม มิตรเก็บไว้ในแผนให้แล้ว'**
  String get chatLwDoneNotYet;

  /// No description provided for @chatTherapistLead.
  ///
  /// In th, this message translates to:
  /// **'มิตรหานักบำบัดที่มีใบอนุญาตให้ได้ค่ะ จองไว้ตอนนี้ หรือให้เริ่มหลังคุณจากไปก็ได้'**
  String get chatTherapistLead;

  /// No description provided for @chatTherapistCard.
  ///
  /// In th, this message translates to:
  /// **'หานักบำบัดให้{who}'**
  String chatTherapistCard(String who);

  /// No description provided for @chatTherapistBody.
  ///
  /// In th, this message translates to:
  /// **'เชี่ยวชาญตามวัย มีใบอนุญาต และอยู่ใกล้โรงพยาบาลของคุณ'**
  String get chatTherapistBody;

  /// No description provided for @chatFuneralLead.
  ///
  /// In th, this message translates to:
  /// **'มิตรช่วยจับคู่สถานที่ อาหาร ดอกไม้ และงบประมาณให้ตรงกับที่คุณต้องการค่ะ'**
  String get chatFuneralLead;

  /// No description provided for @chatFuneralCard.
  ///
  /// In th, this message translates to:
  /// **'วางแผนงานศพ'**
  String get chatFuneralCard;

  /// No description provided for @chatFuneralBody.
  ///
  /// In th, this message translates to:
  /// **'เลือกศาสนสถาน ธีม เพลง อาหาร ดอกไม้ และงบประมาณ มีแพ็กเกจประหยัด'**
  String get chatFuneralBody;

  /// No description provided for @chatDocsLead.
  ///
  /// In th, this message translates to:
  /// **'เก็บเอกสารไว้ที่เดียว ครอบครัวจะไม่ต้องตามหาค่ะ'**
  String get chatDocsLead;

  /// No description provided for @chatDocsCard.
  ///
  /// In th, this message translates to:
  /// **'เก็บเอกสารทรัพย์สิน'**
  String get chatDocsCard;

  /// No description provided for @chatDocsBody.
  ///
  /// In th, this message translates to:
  /// **'โฉนด สมุดบัญชี เล่มทะเบียนรถ กรมธรรม์'**
  String get chatDocsBody;

  /// No description provided for @chatAskReadiness.
  ///
  /// In th, this message translates to:
  /// **'คำถามสุดท้ายค่ะ ตอนนี้รู้สึกว่าเตรียมตัวไว้แค่ไหน'**
  String get chatAskReadiness;

  /// No description provided for @chatPlanReady.
  ///
  /// In th, this message translates to:
  /// **'นี่คือแผนของคุณค่ะ เรียงสิ่งที่สำคัญที่สุดไว้ก่อน'**
  String get chatPlanReady;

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

  /// No description provided for @homeTalkBody.
  ///
  /// In th, this message translates to:
  /// **'เล่าเรื่องที่กังวล แล้วมิตรจะช่วยปรับแผนให้'**
  String get homeTalkBody;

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

  /// No description provided for @therapyIntro.
  ///
  /// In th, this message translates to:
  /// **'นักบำบัดที่มีใบอนุญาต ช่วยคนที่คุณห่วงผ่านช่วงเวลาที่ยากที่สุด จองไว้ตอนนี้ หรือให้เริ่มหลังคุณจากไปก็ได้'**
  String get therapyIntro;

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
  /// **'ชำระไว้ก่อน เมื่อครอบครัวแจ้งทีม นักบำบัดจะติดต่อ{name}เพื่อนัดครั้งแรก'**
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
  /// **'ยังไม่ชำระ'**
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

  /// No description provided for @therapyNote.
  ///
  /// In th, this message translates to:
  /// **'โหมด DEMO: นักบำบัด ใบอนุญาต และรีวิวเป็นข้อมูลสมมติ'**
  String get therapyNote;

  /// No description provided for @itemTherapy.
  ///
  /// In th, this message translates to:
  /// **'จองนักบำบัดให้คนที่คุณห่วง'**
  String get itemTherapy;

  /// No description provided for @itemTherapyDetail.
  ///
  /// In th, this message translates to:
  /// **'จองไว้ตอนนี้ หรือให้เริ่มหลังคุณจากไป'**
  String get itemTherapyDetail;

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

  /// No description provided for @funeralPrefsIntro.
  ///
  /// In th, this message translates to:
  /// **'บอกมิตรว่าอยากให้งานเป็นแบบไหน แล้วมิตรจะจับคู่ร้านที่ตรงใจให้'**
  String get funeralPrefsIntro;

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

  /// No description provided for @chatAnswerLivingWill.
  ///
  /// In th, this message translates to:
  /// **'ทีมแพทย์ช่วยดูแลเรื่องความเจ็บปวดได้ค่ะ ส่วน Living Will จะบันทึกว่าคุณต้องการการรักษาแบบไหน มิตรช่วยคุณเตรียมได้ค่ะ'**
  String get chatAnswerLivingWill;

  /// No description provided for @chatAnswerTherapyShe.
  ///
  /// In th, this message translates to:
  /// **'ได้ค่ะ คุณจองการบำบัดกับนักบำบัดที่มีประสบการณ์ดูแลเด็กที่สูญเสียไว้ล่วงหน้าได้ เพื่อให้ลูกสาวมีคนดูแลใจเมื่อเธอพร้อม'**
  String get chatAnswerTherapyShe;

  /// No description provided for @chatAnswerTherapyHe.
  ///
  /// In th, this message translates to:
  /// **'ได้ค่ะ คุณจองการบำบัดกับนักบำบัดที่มีประสบการณ์ดูแลเด็กที่สูญเสียไว้ล่วงหน้าได้ เพื่อให้ลูกชายมีคนดูแลใจเมื่อเขาพร้อม'**
  String get chatAnswerTherapyHe;

  /// No description provided for @chatAnswerTherapyChild.
  ///
  /// In th, this message translates to:
  /// **'ได้ค่ะ คุณจองการบำบัดกับนักบำบัดที่มีประสบการณ์ดูแลเด็กที่สูญเสียไว้ล่วงหน้าได้ เพื่อให้ลูกมีคนดูแลใจเมื่อพร้อม'**
  String get chatAnswerTherapyChild;

  /// No description provided for @chatAnswerTherapyAdult.
  ///
  /// In th, this message translates to:
  /// **'ได้ค่ะ คุณจองการบำบัดกับนักบำบัดที่มีประสบการณ์เรื่องการสูญเสียไว้ล่วงหน้าได้ เพื่อให้เขามีคนดูแลใจเมื่อพร้อม'**
  String get chatAnswerTherapyAdult;

  /// No description provided for @chatTherapistCardChild.
  ///
  /// In th, this message translates to:
  /// **'หานักบำบัดเด็กที่ดูแลเรื่องการสูญเสีย'**
  String get chatTherapistCardChild;

  /// No description provided for @chatTherapistCardAdult.
  ///
  /// In th, this message translates to:
  /// **'หานักบำบัดเรื่องการสูญเสีย'**
  String get chatTherapistCardAdult;

  /// No description provided for @chatAnswerFuneral.
  ///
  /// In th, this message translates to:
  /// **'ได้เลยค่ะ มิตรจะช่วยหาผู้ให้บริการงานศพที่เหมาะกับคุณ'**
  String get chatAnswerFuneral;

  /// No description provided for @demoFillMali.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วย: คุณมะลิ (แม่เลี้ยงเดี่ยว)'**
  String get demoFillMali;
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
