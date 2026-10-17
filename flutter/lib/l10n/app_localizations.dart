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
  /// **'มิตร — Oncology Care & Wishes (DEMO)'**
  String get appTitle;

  /// No description provided for @rolePatient.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วย'**
  String get rolePatient;

  /// No description provided for @roleCaregiver.
  ///
  /// In th, this message translates to:
  /// **'ผู้ดูแล'**
  String get roleCaregiver;

  /// No description provided for @roleClinician.
  ///
  /// In th, this message translates to:
  /// **'พยาบาล/แพทย์'**
  String get roleClinician;

  /// No description provided for @roleOrganizer.
  ///
  /// In th, this message translates to:
  /// **'ผู้จัดงานศพ'**
  String get roleOrganizer;

  /// No description provided for @roleAdmin.
  ///
  /// In th, this message translates to:
  /// **'ผู้ดูแลระบบสาธิต'**
  String get roleAdmin;

  /// No description provided for @scopeCareWishes.
  ///
  /// In th, this message translates to:
  /// **'ความประสงค์การดูแล (What matters to me / Living Will)'**
  String get scopeCareWishes;

  /// No description provided for @scopeFuneralWishes.
  ///
  /// In th, this message translates to:
  /// **'ความประสงค์งานศพ'**
  String get scopeFuneralWishes;

  /// No description provided for @scopeTreatment.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลการรักษา'**
  String get scopeTreatment;

  /// No description provided for @scopeSymptoms.
  ///
  /// In th, this message translates to:
  /// **'อาการและการเช็กอิน'**
  String get scopeSymptoms;

  /// No description provided for @scopeDocuments.
  ///
  /// In th, this message translates to:
  /// **'เอกสารทั่วไป'**
  String get scopeDocuments;

  /// No description provided for @scopeInsurance.
  ///
  /// In th, this message translates to:
  /// **'ประกัน'**
  String get scopeInsurance;

  /// No description provided for @scopeLastWill.
  ///
  /// In th, this message translates to:
  /// **'พินัยกรรม / มรดก'**
  String get scopeLastWill;

  /// No description provided for @lwNotStarted.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่เริ่ม'**
  String get lwNotStarted;

  /// No description provided for @lwDraft.
  ///
  /// In th, this message translates to:
  /// **'ร่างความประสงค์ไว้แล้ว'**
  String get lwDraft;

  /// No description provided for @lwReadyToDiscuss.
  ///
  /// In th, this message translates to:
  /// **'พร้อมปรึกษาแพทย์/ครอบครัว'**
  String get lwReadyToDiscuss;

  /// No description provided for @lwFormalRecorded.
  ///
  /// In th, this message translates to:
  /// **'บันทึกข้อมูลเอกสารทางการแล้ว'**
  String get lwFormalRecorded;

  /// No description provided for @docTypeLivingWill.
  ///
  /// In th, this message translates to:
  /// **'Living Will / หนังสือแสดงเจตนา'**
  String get docTypeLivingWill;

  /// No description provided for @docTypeLastWill.
  ///
  /// In th, this message translates to:
  /// **'พินัยกรรม (Last Will)'**
  String get docTypeLastWill;

  /// No description provided for @docTypeInsurance.
  ///
  /// In th, this message translates to:
  /// **'เอกสารประกัน'**
  String get docTypeInsurance;

  /// No description provided for @docTypeIdentity.
  ///
  /// In th, this message translates to:
  /// **'รายการเอกสารประจำตัว'**
  String get docTypeIdentity;

  /// No description provided for @docTypeOther.
  ///
  /// In th, this message translates to:
  /// **'อื่น ๆ'**
  String get docTypeOther;

  /// No description provided for @symFever.
  ///
  /// In th, this message translates to:
  /// **'ไข้ / หนาวสั่น'**
  String get symFever;

  /// No description provided for @symPain.
  ///
  /// In th, this message translates to:
  /// **'ปวด'**
  String get symPain;

  /// No description provided for @symNausea.
  ///
  /// In th, this message translates to:
  /// **'คลื่นไส้ / อาเจียน'**
  String get symNausea;

  /// No description provided for @symFatigue.
  ///
  /// In th, this message translates to:
  /// **'อ่อนเพลีย'**
  String get symFatigue;

  /// No description provided for @symDiarrhea.
  ///
  /// In th, this message translates to:
  /// **'ท้องเสีย'**
  String get symDiarrhea;

  /// No description provided for @symDyspnea.
  ///
  /// In th, this message translates to:
  /// **'หายใจลำบาก / หอบเหนื่อย'**
  String get symDyspnea;

  /// No description provided for @symOther.
  ///
  /// In th, this message translates to:
  /// **'อื่น ๆ (เล่าเพิ่มเติม)'**
  String get symOther;

  /// No description provided for @promptMattersMostQ.
  ///
  /// In th, this message translates to:
  /// **'อะไรสำคัญที่สุดสำหรับคุณ? วันที่ดีของคุณเป็นอย่างไร?'**
  String get promptMattersMostQ;

  /// No description provided for @promptMattersMostHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น ได้อยู่บ้านกับหลาน ได้กินข้าวกับครอบครัว'**
  String get promptMattersMostHint;

  /// No description provided for @promptMattersMostLabel.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่สำคัญที่สุด'**
  String get promptMattersMostLabel;

  /// No description provided for @promptComfortQ.
  ///
  /// In th, this message translates to:
  /// **'ความสบาย ความสัมพันธ์ ความเชื่อ หรือสิ่งที่ให้ความสำคัญมีอะไรบ้าง?'**
  String get promptComfortQ;

  /// No description provided for @promptComfortHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น อยากให้พระมาเยี่ยม อยากฟังเพลงที่ชอบ ไม่อยากเจ็บปวด'**
  String get promptComfortHint;

  /// No description provided for @promptComfortLabel.
  ///
  /// In th, this message translates to:
  /// **'ความสบายและความเชื่อ'**
  String get promptComfortLabel;

  /// No description provided for @promptWhoQ.
  ///
  /// In th, this message translates to:
  /// **'อยากให้ทีมรักษาและครอบครัวติดต่อหรือปรึกษาใคร?'**
  String get promptWhoQ;

  /// No description provided for @promptWhoHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น ลูกชาย (คุณวิทยา) เป็นผู้ตัดสินใจแทนเมื่อฉันพูดไม่ได้'**
  String get promptWhoHint;

  /// No description provided for @promptWhoLabel.
  ///
  /// In th, this message translates to:
  /// **'บุคคลที่อยากให้ติดต่อ/ร่วมตัดสินใจ'**
  String get promptWhoLabel;

  /// No description provided for @promptDoctorQ.
  ///
  /// In th, this message translates to:
  /// **'มีคำถามหรือความกังวลที่อยากคุยกับแพทย์ไหม?'**
  String get promptDoctorQ;

  /// No description provided for @promptDoctorHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น การรักษาต่อไปจะเป็นอย่างไร ถ้าไม่รักษาต่อจะเกิดอะไรขึ้น'**
  String get promptDoctorHint;

  /// No description provided for @promptDoctorLabel.
  ///
  /// In th, this message translates to:
  /// **'คำถามที่อยากคุยกับแพทย์'**
  String get promptDoctorLabel;

  /// No description provided for @promptCannotCommunicateQ.
  ///
  /// In th, this message translates to:
  /// **'ถ้าวันหนึ่งคุณสื่อสารไม่ได้ อยากให้บันทึกความประสงค์อะไรไว้?'**
  String get promptCannotCommunicateQ;

  /// No description provided for @promptCannotCommunicateHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น ไม่ต้องการใส่ท่อช่วยหายใจ อยากเสียชีวิตอย่างสงบที่บ้าน'**
  String get promptCannotCommunicateHint;

  /// No description provided for @promptCannotCommunicateLabel.
  ///
  /// In th, this message translates to:
  /// **'ความประสงค์หากสื่อสารไม่ได้'**
  String get promptCannotCommunicateLabel;

  /// No description provided for @sevMild.
  ///
  /// In th, this message translates to:
  /// **'เล็กน้อย'**
  String get sevMild;

  /// No description provided for @sevModerate.
  ///
  /// In th, this message translates to:
  /// **'ปานกลาง'**
  String get sevModerate;

  /// No description provided for @sevSevere.
  ///
  /// In th, this message translates to:
  /// **'รุนแรง'**
  String get sevSevere;

  /// No description provided for @trendBetter.
  ///
  /// In th, this message translates to:
  /// **'ดีขึ้น'**
  String get trendBetter;

  /// No description provided for @trendSame.
  ///
  /// In th, this message translates to:
  /// **'เท่าเดิม'**
  String get trendSame;

  /// No description provided for @trendWorse.
  ///
  /// In th, this message translates to:
  /// **'แย่ลง'**
  String get trendWorse;

  /// No description provided for @srcPatientSelf.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยรายงานเอง'**
  String get srcPatientSelf;

  /// No description provided for @srcCaregiverObserved.
  ///
  /// In th, this message translates to:
  /// **'ผู้ดูแลสังเกตเห็น'**
  String get srcCaregiverObserved;

  /// No description provided for @srcCaregiverRelayed.
  ///
  /// In th, this message translates to:
  /// **'ผู้ดูแลรายงานแทนผู้ป่วย'**
  String get srcCaregiverRelayed;

  /// No description provided for @checkInComfortable.
  ///
  /// In th, this message translates to:
  /// **'สบายดี'**
  String get checkInComfortable;

  /// No description provided for @checkInSomeSymptoms.
  ///
  /// In th, this message translates to:
  /// **'มีอาการบ้าง'**
  String get checkInSomeSymptoms;

  /// No description provided for @checkInNeedHelp.
  ///
  /// In th, this message translates to:
  /// **'ต้องการความช่วยเหลือ'**
  String get checkInNeedHelp;

  /// No description provided for @txChemotherapy.
  ///
  /// In th, this message translates to:
  /// **'เคมีบำบัด'**
  String get txChemotherapy;

  /// No description provided for @txRadiotherapy.
  ///
  /// In th, this message translates to:
  /// **'รังสีรักษา'**
  String get txRadiotherapy;

  /// No description provided for @txTargeted.
  ///
  /// In th, this message translates to:
  /// **'ยามุ่งเป้า'**
  String get txTargeted;

  /// No description provided for @txSupportive.
  ///
  /// In th, this message translates to:
  /// **'ยาประคับประคอง'**
  String get txSupportive;

  /// No description provided for @txLab.
  ///
  /// In th, this message translates to:
  /// **'ผลแล็บ'**
  String get txLab;

  /// No description provided for @txAdr.
  ///
  /// In th, this message translates to:
  /// **'อาการไม่พึงประสงค์จากยา'**
  String get txAdr;

  /// No description provided for @txDelay.
  ///
  /// In th, this message translates to:
  /// **'เลื่อน/พักการรักษา'**
  String get txDelay;

  /// No description provided for @txDoseChange.
  ///
  /// In th, this message translates to:
  /// **'ปรับขนาดยา (ประวัติ)'**
  String get txDoseChange;

  /// No description provided for @txVisit.
  ///
  /// In th, this message translates to:
  /// **'มาโรงพยาบาล'**
  String get txVisit;

  /// No description provided for @txSymptom.
  ///
  /// In th, this message translates to:
  /// **'อาการที่รายงาน'**
  String get txSymptom;

  /// No description provided for @txStatusPlanned.
  ///
  /// In th, this message translates to:
  /// **'วางแผน'**
  String get txStatusPlanned;

  /// No description provided for @txStatusAdministered.
  ///
  /// In th, this message translates to:
  /// **'ให้แล้ว'**
  String get txStatusAdministered;

  /// No description provided for @txStatusDelayed.
  ///
  /// In th, this message translates to:
  /// **'เลื่อน'**
  String get txStatusDelayed;

  /// No description provided for @txStatusHeld.
  ///
  /// In th, this message translates to:
  /// **'พัก'**
  String get txStatusHeld;

  /// No description provided for @txStatusCompleted.
  ///
  /// In th, this message translates to:
  /// **'ครบแล้ว'**
  String get txStatusCompleted;

  /// No description provided for @txStatusNoted.
  ///
  /// In th, this message translates to:
  /// **'บันทึก'**
  String get txStatusNoted;

  /// No description provided for @alertStatusNew.
  ///
  /// In th, this message translates to:
  /// **'ใหม่'**
  String get alertStatusNew;

  /// No description provided for @alertStatusAcknowledged.
  ///
  /// In th, this message translates to:
  /// **'รับทราบแล้ว'**
  String get alertStatusAcknowledged;

  /// No description provided for @alertStatusReviewed.
  ///
  /// In th, this message translates to:
  /// **'ทบทวนแล้ว'**
  String get alertStatusReviewed;

  /// No description provided for @alertStatusClosed.
  ///
  /// In th, this message translates to:
  /// **'ปิดแล้ว'**
  String get alertStatusClosed;

  /// No description provided for @frRequested.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอแล้ว'**
  String get frRequested;

  /// No description provided for @frQuoted.
  ///
  /// In th, this message translates to:
  /// **'ได้รับใบเสนอราคา'**
  String get frQuoted;

  /// No description provided for @frInterested.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัวสนใจ'**
  String get frInterested;

  /// No description provided for @frDeclined.
  ///
  /// In th, this message translates to:
  /// **'ปฏิเสธ'**
  String get frDeclined;

  /// No description provided for @claimNotStarted.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่เริ่ม'**
  String get claimNotStarted;

  /// No description provided for @claimGathering.
  ///
  /// In th, this message translates to:
  /// **'กำลังรวบรวมเอกสาร'**
  String get claimGathering;

  /// No description provided for @claimReady.
  ///
  /// In th, this message translates to:
  /// **'พร้อมติดต่อบริษัทประกัน (นอกแอป)'**
  String get claimReady;

  /// No description provided for @dispCremation.
  ///
  /// In th, this message translates to:
  /// **'ฌาปนกิจ (เผา)'**
  String get dispCremation;

  /// No description provided for @dispBurial.
  ///
  /// In th, this message translates to:
  /// **'ฝัง'**
  String get dispBurial;

  /// No description provided for @dispOther.
  ///
  /// In th, this message translates to:
  /// **'อื่น ๆ'**
  String get dispOther;

  /// No description provided for @fileRefOnly.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลอ้างอิงเท่านั้น'**
  String get fileRefOnly;

  /// No description provided for @fileMockAttachment.
  ///
  /// In th, this message translates to:
  /// **'ไฟล์จำลอง (DEMO)'**
  String get fileMockAttachment;

  /// No description provided for @accessNotShared.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่แบ่งปัน'**
  String get accessNotShared;

  /// No description provided for @accessShared.
  ///
  /// In th, this message translates to:
  /// **'แบ่งปันแล้ว'**
  String get accessShared;

  /// No description provided for @accessRevoked.
  ///
  /// In th, this message translates to:
  /// **'ถอนสิทธิ์แล้ว'**
  String get accessRevoked;

  /// No description provided for @monitoringDisclaimer.
  ///
  /// In th, this message translates to:
  /// **'แอปนี้ไม่ได้มีเจ้าหน้าที่เฝ้าดูตลอด 24 ชั่วโมง หากฉุกเฉินให้โทร 1669 หรือไปห้องฉุกเฉินที่ใกล้ที่สุด'**
  String get monitoringDisclaimer;

  /// No description provided for @redFlagDyspnea.
  ///
  /// In th, this message translates to:
  /// **'หายใจลำบากรุนแรง: โทร 1669 หรือไปห้องฉุกเฉินทันที'**
  String get redFlagDyspnea;

  /// No description provided for @redFlagFever.
  ///
  /// In th, this message translates to:
  /// **'มีไข้ ≥ 38°C ระหว่างได้รับเคมีบำบัด: ติดต่อทีมรักษามะเร็งของคุณทันที'**
  String get redFlagFever;

  /// No description provided for @redFlagNeedHelp.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยเช็กอินว่า \"ต้องการความช่วยเหลือ\"'**
  String get redFlagNeedHelp;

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

  /// No description provided for @tplWishHeading.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่ฉันอยากให้คนสำคัญรู้'**
  String get tplWishHeading;

  /// No description provided for @tplVisitHeading.
  ///
  /// In th, this message translates to:
  /// **'ร่างสรุปก่อนพบแพทย์ (TEMPLATE — ไม่ใช่ AI, ต้องตรวจทาน) ช่วง {days} วัน'**
  String tplVisitHeading(String days);

  /// No description provided for @tplVisitNoReports.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีรายงานอาการในช่วงนี้'**
  String get tplVisitNoReports;

  /// No description provided for @tplVisitReports.
  ///
  /// In th, this message translates to:
  /// **'อาการที่รายงาน ({count} รายการ):'**
  String tplVisitReports(String count);

  /// No description provided for @tplVisitNoTreatment.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีข้อมูลการรักษาในช่วงนี้'**
  String get tplVisitNoTreatment;

  /// No description provided for @tplVisitTreatment.
  ///
  /// In th, this message translates to:
  /// **'การรักษา:'**
  String get tplVisitTreatment;

  /// No description provided for @tplPlannedGiven.
  ///
  /// In th, this message translates to:
  /// **'วางแผน {planned} / ให้จริง {given}'**
  String tplPlannedGiven(String planned, String given);

  /// No description provided for @tplVisitNoCheckIns.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีการเช็กอินรายวัน'**
  String get tplVisitNoCheckIns;

  /// No description provided for @tplVisitNoExam.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีผลตรวจร่างกาย — ระบบไม่สร้างผลตรวจขึ้นเอง'**
  String get tplVisitNoExam;

  /// No description provided for @tplNoReportsSelected.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้เลือกรายงานอาการ'**
  String get tplNoReportsSelected;

  /// No description provided for @guideFallback.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่พบเนื้อหาที่ตรงกับคำถามนี้ในคู่มือ กรุณาสอบถามทีมรักษาของคุณ'**
  String get guideFallback;

  /// No description provided for @noteSignedLocked.
  ///
  /// In th, this message translates to:
  /// **'บันทึกที่ลงนามแล้วแก้ไขไม่ได้ ให้เพิ่ม addendum แทน'**
  String get noteSignedLocked;

  /// No description provided for @taskNoteInterested.
  ///
  /// In th, this message translates to:
  /// **'สนใจใบเสนอราคาจาก {organizer}'**
  String taskNoteInterested(String organizer);

  /// No description provided for @taskNoteDeclined.
  ///
  /// In th, this message translates to:
  /// **'ปฏิเสธใบเสนอราคาจาก {organizer}'**
  String taskNoteDeclined(String organizer);

  /// No description provided for @fdFamily.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัว'**
  String get fdFamily;

  /// No description provided for @fdContact.
  ///
  /// In th, this message translates to:
  /// **'ผู้ติดต่อ'**
  String get fdContact;

  /// No description provided for @fdCeremony.
  ///
  /// In th, this message translates to:
  /// **'รูปแบบพิธี'**
  String get fdCeremony;

  /// No description provided for @fdDisposition.
  ///
  /// In th, this message translates to:
  /// **'การจัดการร่าง'**
  String get fdDisposition;

  /// No description provided for @fdReligion.
  ///
  /// In th, this message translates to:
  /// **'ศาสนา/วัฒนธรรม'**
  String get fdReligion;

  /// No description provided for @fdVenue.
  ///
  /// In th, this message translates to:
  /// **'สถานที่/พื้นที่'**
  String get fdVenue;

  /// No description provided for @fdBudget.
  ///
  /// In th, this message translates to:
  /// **'งบประมาณ'**
  String get fdBudget;

  /// No description provided for @fdFlowersMusic.
  ///
  /// In th, this message translates to:
  /// **'ดอกไม้/ดนตรี'**
  String get fdFlowersMusic;

  /// No description provided for @guideNotReady.
  ///
  /// In th, this message translates to:
  /// **'ระบบตอบคำถามยังไม่พร้อม กรุณาสอบถามทีมรักษาของคุณ'**
  String get guideNotReady;

  /// No description provided for @remoteNoUndoDeath.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มี endpoint สำหรับยกเลิกเหตุการณ์จำลองในโหมด remote'**
  String get remoteNoUndoDeath;

  /// No description provided for @modeBannerMock.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลสมมติทั้งหมด • mock (ออฟไลน์)'**
  String get modeBannerMock;

  /// No description provided for @modeBannerRemote.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลสมมติ • remote (FastAPI ของทีม)'**
  String get modeBannerRemote;

  /// No description provided for @chooseRole.
  ///
  /// In th, this message translates to:
  /// **'เลือกบทบาท'**
  String get chooseRole;

  /// No description provided for @switchRoleTitle.
  ///
  /// In th, this message translates to:
  /// **'สลับบทบาท'**
  String get switchRoleTitle;

  /// No description provided for @switchRoleDisclaimer.
  ///
  /// In th, this message translates to:
  /// **'สำหรับสาธิตเท่านั้น ไม่ใช่การยืนยันตัวตน และไม่ใช่สิทธิ์ของเซิร์ฟเวอร์'**
  String get switchRoleDisclaimer;

  /// No description provided for @personaPatient.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยมะเร็งลำไส้ใหญ่ อายุ 62 ปี — ข้อมูลสมมติ'**
  String get personaPatient;

  /// No description provided for @personaCaregiver.
  ///
  /// In th, this message translates to:
  /// **'บุตรชาย / ผู้ดูแลหลัก — ข้อมูลสมมติ'**
  String get personaCaregiver;

  /// No description provided for @personaClinician.
  ///
  /// In th, this message translates to:
  /// **'พยาบาลหน่วยมะเร็งวิทยา — ข้อมูลสมมติ'**
  String get personaClinician;

  /// No description provided for @personaOrganizer.
  ///
  /// In th, this message translates to:
  /// **'ผู้จัดงานศพตัวอย่าง — ไม่ใช่บริษัทจริง'**
  String get personaOrganizer;

  /// No description provided for @personaAdmin.
  ///
  /// In th, this message translates to:
  /// **'ควบคุมสถานการณ์จำลองเท่านั้น'**
  String get personaAdmin;

  /// No description provided for @permissionDeniedGeneric.
  ///
  /// In th, this message translates to:
  /// **'คุณไม่มีสิทธิ์ดูข้อมูลส่วนนี้'**
  String get permissionDeniedGeneric;

  /// No description provided for @permissionDeniedScope.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยยังไม่ได้แบ่งปัน \"{scope}\" กับคุณ'**
  String permissionDeniedScope(String scope);

  /// No description provided for @permissionNotInherited.
  ///
  /// In th, this message translates to:
  /// **'สิทธิ์ไม่ได้ถูกส่งต่อโดยอัตโนมัติ ผู้ป่วยต้องเลือกแบ่งปันเอง'**
  String get permissionNotInherited;

  /// No description provided for @loadFailed.
  ///
  /// In th, this message translates to:
  /// **'โหลดข้อมูลไม่สำเร็จ'**
  String get loadFailed;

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

  /// No description provided for @noPermission.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีสิทธิ์: {scope}'**
  String noPermission(String scope);

  /// No description provided for @thisRole.
  ///
  /// In th, this message translates to:
  /// **'บทบาทนี้'**
  String get thisRole;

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

  /// No description provided for @notConnectedBody.
  ///
  /// In th, this message translates to:
  /// **'{what} ยังไม่ได้เชื่อมต่อในต้นแบบนี้ ไม่มีการส่งข้อมูลไปที่ใด'**
  String notConnectedBody(String what);

  /// No description provided for @understood.
  ///
  /// In th, this message translates to:
  /// **'เข้าใจแล้ว'**
  String get understood;

  /// No description provided for @daysN.
  ///
  /// In th, this message translates to:
  /// **'{n} วัน'**
  String daysN(String n);

  /// No description provided for @loading.
  ///
  /// In th, this message translates to:
  /// **'กำลังโหลด'**
  String get loading;

  /// No description provided for @navHome.
  ///
  /// In th, this message translates to:
  /// **'หน้าหลัก'**
  String get navHome;

  /// No description provided for @navWishes.
  ///
  /// In th, this message translates to:
  /// **'ความประสงค์'**
  String get navWishes;

  /// No description provided for @navSymptoms.
  ///
  /// In th, this message translates to:
  /// **'อาการ'**
  String get navSymptoms;

  /// No description provided for @navTreatment.
  ///
  /// In th, this message translates to:
  /// **'การรักษา'**
  String get navTreatment;

  /// No description provided for @navMore.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มเติม'**
  String get navMore;

  /// No description provided for @navToday.
  ///
  /// In th, this message translates to:
  /// **'วันนี้'**
  String get navToday;

  /// No description provided for @navReport.
  ///
  /// In th, this message translates to:
  /// **'รายงาน'**
  String get navReport;

  /// No description provided for @navTasks.
  ///
  /// In th, this message translates to:
  /// **'งาน'**
  String get navTasks;

  /// No description provided for @navGuide.
  ///
  /// In th, this message translates to:
  /// **'คู่มือ'**
  String get navGuide;

  /// No description provided for @navPatients.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วย'**
  String get navPatients;

  /// No description provided for @navAlerts.
  ///
  /// In th, this message translates to:
  /// **'การแจ้งเตือน'**
  String get navAlerts;

  /// No description provided for @navNotes.
  ///
  /// In th, this message translates to:
  /// **'บันทึกพยาบาล'**
  String get navNotes;

  /// No description provided for @languageLabel.
  ///
  /// In th, this message translates to:
  /// **'ภาษา'**
  String get languageLabel;

  /// No description provided for @statusNotStarted.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่เริ่ม'**
  String get statusNotStarted;

  /// No description provided for @statusConfirmed.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันแล้ว'**
  String get statusConfirmed;

  /// No description provided for @statusDraft.
  ///
  /// In th, this message translates to:
  /// **'ฉบับร่าง'**
  String get statusDraft;

  /// No description provided for @sharedNCategories.
  ///
  /// In th, this message translates to:
  /// **'แบ่งปัน {count} หมวด'**
  String sharedNCategories(String count);

  /// No description provided for @stepFuneral.
  ///
  /// In th, this message translates to:
  /// **'งานศพ'**
  String get stepFuneral;

  /// No description provided for @stepSharing.
  ///
  /// In th, this message translates to:
  /// **'การแบ่งปัน'**
  String get stepSharing;

  /// No description provided for @wishesStartHere.
  ///
  /// In th, this message translates to:
  /// **'เริ่มที่นี่'**
  String get wishesStartHere;

  /// No description provided for @stepValues.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่สำคัญกับฉัน'**
  String get stepValues;

  /// No description provided for @wishesValuesBody.
  ///
  /// In th, this message translates to:
  /// **'ตอบคำถามสั้น ๆ 5 ข้อด้วยการพิมพ์ แล้วตรวจทานสรุปภาษาง่ายก่อนยืนยัน'**
  String get wishesValuesBody;

  /// No description provided for @wishesLivingWillBody.
  ///
  /// In th, this message translates to:
  /// **'ความรู้ สถานะ และลิงก์ e-Living Will ทางการ'**
  String get wishesLivingWillBody;

  /// No description provided for @wishesFuneralBody.
  ///
  /// In th, this message translates to:
  /// **'รูปแบบพิธี สถานที่ งบประมาณ ผู้ติดต่อ'**
  String get wishesFuneralBody;

  /// No description provided for @contactsTitleLong.
  ///
  /// In th, this message translates to:
  /// **'ผู้ติดต่อที่ไว้ใจและการแบ่งปัน'**
  String get contactsTitleLong;

  /// No description provided for @contactsSubtitle.
  ///
  /// In th, this message translates to:
  /// **'เลือกว่าใครเห็นหมวดไหน ถอนได้ทุกเมื่อ'**
  String get contactsSubtitle;

  /// No description provided for @documentsTitle.
  ///
  /// In th, this message translates to:
  /// **'คลังเอกสาร'**
  String get documentsTitle;

  /// No description provided for @documentsSubtitle.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลอ้างอิงเอกสาร ไม่ใช่การอัปโหลดจริง'**
  String get documentsSubtitle;

  /// No description provided for @insuranceSubtitle.
  ///
  /// In th, this message translates to:
  /// **'รายการกรมธรรม์และผู้ติดต่อ'**
  String get insuranceSubtitle;

  /// No description provided for @lastWillSubtitle.
  ///
  /// In th, this message translates to:
  /// **'แยกจาก Living Will — ที่เก็บและที่ปรึกษากฎหมาย'**
  String get lastWillSubtitle;

  /// No description provided for @myWishesTitle.
  ///
  /// In th, this message translates to:
  /// **'ความประสงค์ของฉัน'**
  String get myWishesTitle;

  /// No description provided for @promise.
  ///
  /// In th, this message translates to:
  /// **'แม้วันที่พูดไม่ได้ ความประสงค์ของคุณจะไม่หายไป'**
  String get promise;

  /// No description provided for @wishesHubBody.
  ///
  /// In th, this message translates to:
  /// **'ทุกส่วนเป็นทางเลือก ทำทีละน้อยได้ การบันทึกนี้คือการเก็บความต้องการ ไม่ได้หมายความว่าคุณกำลังจะจากไป'**
  String get wishesHubBody;

  /// No description provided for @familyRecordsEyebrow.
  ///
  /// In th, this message translates to:
  /// **'เอกสารสำหรับครอบครัว'**
  String get familyRecordsEyebrow;

  /// No description provided for @wishSummaryRequired.
  ///
  /// In th, this message translates to:
  /// **'กรุณาสร้างหรือเขียนสรุปก่อนยืนยัน'**
  String get wishSummaryRequired;

  /// No description provided for @wishConfirmTitle.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันสรุปนี้?'**
  String get wishConfirmTitle;

  /// No description provided for @wishConfirmBody.
  ///
  /// In th, this message translates to:
  /// **'สรุปนี้จะถูกบันทึกเป็นฉบับยืนยัน คุณยังแก้ไขได้ภายหลัง (จะเกิดฉบับใหม่) นี่ไม่ใช่เอกสาร Living Will ทางกฎหมาย'**
  String get wishConfirmBody;

  /// No description provided for @wishConfirmedVersion.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันแล้ว — ฉบับที่ {version}'**
  String wishConfirmedVersion(String version);

  /// No description provided for @wishCurrentVersion.
  ///
  /// In th, this message translates to:
  /// **'ฉบับปัจจุบัน: ฉบับที่ {version}'**
  String wishCurrentVersion(String version);

  /// No description provided for @updatedAt.
  ///
  /// In th, this message translates to:
  /// **'อัปเดต {date}'**
  String updatedAt(String date);

  /// No description provided for @versionN.
  ///
  /// In th, this message translates to:
  /// **'ฉบับที่ {version}'**
  String versionN(String version);

  /// No description provided for @questionNofM.
  ///
  /// In th, this message translates to:
  /// **'คำถามที่ {n} จาก {total}'**
  String questionNofM(String n, String total);

  /// No description provided for @summaryFromAi.
  ///
  /// In th, this message translates to:
  /// **'ร่างจาก AI (FastAPI) — ต้องตรวจทาน'**
  String get summaryFromAi;

  /// No description provided for @summaryFromTemplate.
  ///
  /// In th, this message translates to:
  /// **'สรุปจากแม่แบบ — ไม่ใช่ AI'**
  String get summaryFromTemplate;

  /// No description provided for @draftSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกฉบับร่างแล้ว'**
  String get draftSaved;

  /// No description provided for @versionHistory.
  ///
  /// In th, this message translates to:
  /// **'ประวัติฉบับ'**
  String get versionHistory;

  /// No description provided for @back.
  ///
  /// In th, this message translates to:
  /// **'ย้อนกลับ'**
  String get back;

  /// No description provided for @skipQuestion.
  ///
  /// In th, this message translates to:
  /// **'ข้ามข้อนี้'**
  String get skipQuestion;

  /// No description provided for @next.
  ///
  /// In th, this message translates to:
  /// **'ถัดไป'**
  String get next;

  /// No description provided for @originalAnswers.
  ///
  /// In th, this message translates to:
  /// **'คำตอบเดิมของคุณ (เก็บไว้ตามที่พิมพ์)'**
  String get originalAnswers;

  /// No description provided for @skipped.
  ///
  /// In th, this message translates to:
  /// **'(ข้าม)'**
  String get skipped;

  /// No description provided for @editAnswers.
  ///
  /// In th, this message translates to:
  /// **'แก้ไขคำตอบ'**
  String get editAnswers;

  /// No description provided for @plainSummaryEditable.
  ///
  /// In th, this message translates to:
  /// **'สรุปภาษาง่าย (แก้ไขได้)'**
  String get plainSummaryEditable;

  /// No description provided for @generateSummary.
  ///
  /// In th, this message translates to:
  /// **'สร้างสรุปจากคำตอบ'**
  String get generateSummary;

  /// No description provided for @summary.
  ///
  /// In th, this message translates to:
  /// **'สรุป'**
  String get summary;

  /// No description provided for @summaryHint.
  ///
  /// In th, this message translates to:
  /// **'กด \"สร้างสรุป\" หรือพิมพ์เอง'**
  String get summaryHint;

  /// No description provided for @summaryDraftNotice.
  ///
  /// In th, this message translates to:
  /// **'สรุปเป็นเพียงฉบับร่างจนกว่าคุณจะยืนยัน และไม่ใช่เอกสารทางกฎหมาย'**
  String get summaryDraftNotice;

  /// No description provided for @saveDraft.
  ///
  /// In th, this message translates to:
  /// **'บันทึกฉบับร่าง'**
  String get saveDraft;

  /// No description provided for @approveSummary.
  ///
  /// In th, this message translates to:
  /// **'ฉันอนุมัติสรุปนี้'**
  String get approveSummary;

  /// No description provided for @openLinkFailed.
  ///
  /// In th, this message translates to:
  /// **'เปิดลิงก์ไม่สำเร็จ: {url}'**
  String openLinkFailed(String url);

  /// No description provided for @lwDocTitleRequired.
  ///
  /// In th, this message translates to:
  /// **'กรุณากรอกชื่อเอกสารทางการก่อนเลือกสถานะ \"บันทึกข้อมูลเอกสารทางการแล้ว\"'**
  String get lwDocTitleRequired;

  /// No description provided for @lwDefaultDocType.
  ///
  /// In th, this message translates to:
  /// **'หนังสือแสดงเจตนา'**
  String get lwDefaultDocType;

  /// No description provided for @lwSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกสถานะ Living Will แล้ว'**
  String get lwSaved;

  /// No description provided for @lwExplainer.
  ///
  /// In th, this message translates to:
  /// **'• ความประสงค์ล่วงหน้า (advance care preferences): สิ่งที่คุณบันทึกในแอปนี้ ช่วยให้ครอบครัวและทีมรักษาเข้าใจคุณ แต่ยังไม่มีผลทางกฎหมาย\n• Living Will / หนังสือแสดงเจตนาฯ: เอกสารตามกฎหมายที่ทำผ่านช่องทางทางการ แอปนี้ไม่ได้เชื่อมต่อกับระบบนั้น\n• พินัยกรรม (Last Will): เรื่องทรัพย์สินและมรดก เป็นเอกสารคนละประเภท'**
  String get lwExplainer;

  /// No description provided for @lwOpensInBrowser.
  ///
  /// In th, this message translates to:
  /// **'(เปิดในเบราว์เซอร์ — ไม่มีการเชื่อมต่อข้อมูล)'**
  String get lwOpensInBrowser;

  /// No description provided for @lastUpdated.
  ///
  /// In th, this message translates to:
  /// **'อัปเดตล่าสุด {date}'**
  String lastUpdated(String date);

  /// No description provided for @pickDocDate.
  ///
  /// In th, this message translates to:
  /// **'เลือกวันที่ทำเอกสาร'**
  String get pickDocDate;

  /// No description provided for @dateValue.
  ///
  /// In th, this message translates to:
  /// **'วันที่: {date}'**
  String dateValue(String date);

  /// No description provided for @lwDifferenceTitle.
  ///
  /// In th, this message translates to:
  /// **'ความประสงค์ล่วงหน้า กับ Living Will ทางกฎหมาย ต่างกันอย่างไร'**
  String get lwDifferenceTitle;

  /// No description provided for @lwOpenOfficial.
  ///
  /// In th, this message translates to:
  /// **'เปิดเว็บไซต์ e-Living Will ทางการ'**
  String get lwOpenOfficial;

  /// No description provided for @myStatus.
  ///
  /// In th, this message translates to:
  /// **'สถานะของฉัน'**
  String get myStatus;

  /// No description provided for @lwFormalRefTitle.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลอ้างอิงเอกสารทางการ (ถ้ามี)'**
  String get lwFormalRefTitle;

  /// No description provided for @lwFormalRefSubtitle.
  ///
  /// In th, this message translates to:
  /// **'บันทึกเฉพาะข้อมูลอ้างอิง — ไม่มีการอัปโหลดไฟล์ในต้นแบบนี้'**
  String get lwFormalRefSubtitle;

  /// No description provided for @docTitle.
  ///
  /// In th, this message translates to:
  /// **'ชื่อเอกสาร'**
  String get docTitle;

  /// No description provided for @docType.
  ///
  /// In th, this message translates to:
  /// **'ประเภทเอกสาร'**
  String get docType;

  /// No description provided for @docTypeHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น หนังสือแสดงเจตนาฯ มาตรา 12'**
  String get docTypeHint;

  /// No description provided for @docReference.
  ///
  /// In th, this message translates to:
  /// **'เลขอ้างอิง / ที่เก็บเอกสาร'**
  String get docReference;

  /// No description provided for @docReferenceHint.
  ///
  /// In th, this message translates to:
  /// **'mock://... หรือ \"เก็บที่บ้าน\"'**
  String get docReferenceHint;

  /// No description provided for @save.
  ///
  /// In th, this message translates to:
  /// **'บันทึก'**
  String get save;

  /// No description provided for @funeralConfirmed.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันความประสงค์งานศพแล้ว'**
  String get funeralConfirmed;

  /// No description provided for @funeralCeremonyHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น สวดอภิธรรม 3 คืน / พิธีเรียบง่าย'**
  String get funeralCeremonyHint;

  /// No description provided for @funeralBudget.
  ///
  /// In th, this message translates to:
  /// **'ช่วงงบประมาณ'**
  String get funeralBudget;

  /// No description provided for @funeralBudgetHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น 100,000–200,000 บาท'**
  String get funeralBudgetHint;

  /// No description provided for @notSpecified.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ระบุ'**
  String get notSpecified;

  /// No description provided for @sharedSince.
  ///
  /// In th, this message translates to:
  /// **'{name} (ตั้งแต่ {date})'**
  String sharedSince(String name, String date);

  /// No description provided for @funeralNotContract.
  ///
  /// In th, this message translates to:
  /// **'นี่คือความต้องการของคุณ ไม่ใช่สัญญาหรือการจองงานศพ ทุกข้อไม่บังคับ'**
  String get funeralNotContract;

  /// No description provided for @funeralReligion.
  ///
  /// In th, this message translates to:
  /// **'ศาสนา / วัฒนธรรม (ไม่บังคับ)'**
  String get funeralReligion;

  /// No description provided for @funeralVenue.
  ///
  /// In th, this message translates to:
  /// **'สถานที่ / พื้นที่'**
  String get funeralVenue;

  /// No description provided for @funeralFlowersMusic.
  ///
  /// In th, this message translates to:
  /// **'ดอกไม้ / ดนตรี'**
  String get funeralFlowersMusic;

  /// No description provided for @funeralNotes.
  ///
  /// In th, this message translates to:
  /// **'ความประสงค์ส่วนตัวอื่น ๆ'**
  String get funeralNotes;

  /// No description provided for @funeralContactPerson.
  ///
  /// In th, this message translates to:
  /// **'ผู้ที่อยากให้เป็นผู้ติดต่อหลัก'**
  String get funeralContactPerson;

  /// No description provided for @funeralPreferredOrganizer.
  ///
  /// In th, this message translates to:
  /// **'ผู้จัดงานที่สนใจ (ไม่บังคับ, DEMO)'**
  String get funeralPreferredOrganizer;

  /// No description provided for @whoCanSee.
  ///
  /// In th, this message translates to:
  /// **'ใครเห็นข้อมูลนี้'**
  String get whoCanSee;

  /// No description provided for @manageSharing.
  ///
  /// In th, this message translates to:
  /// **'จัดการการแบ่งปัน'**
  String get manageSharing;

  /// No description provided for @sharedWithNobody.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้แบ่งปันกับใคร — มีเพียงคุณที่เห็น'**
  String get sharedWithNobody;

  /// No description provided for @confirmWishes.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันความประสงค์'**
  String get confirmWishes;

  /// No description provided for @contactAdded.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มผู้ติดต่อแล้ว — ยังไม่ได้แบ่งปันข้อมูลใด ๆ'**
  String get contactAdded;

  /// No description provided for @contactsBanner.
  ///
  /// In th, this message translates to:
  /// **'เลือกแบ่งปันทีละหมวด และถอนได้ทุกเมื่อ ผู้ดูแลไม่ได้รับสิทธิ์โดยอัตโนมัติ ในโหมด DEMO การเปลี่ยนแปลงมีผลทันที (ในระบบจริง เซิร์ฟเวอร์ต้องบังคับใช้สิทธิ์เดียวกัน)'**
  String get contactsBanner;

  /// No description provided for @hasAppAccount.
  ///
  /// In th, this message translates to:
  /// **'มีบัญชีในแอป (DEMO)'**
  String get hasAppAccount;

  /// No description provided for @noAppAccount.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีบัญชีในแอป — แบ่งปันได้แต่ยังเข้าดูไม่ได้'**
  String get noAppAccount;

  /// No description provided for @careTeamNote.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลอาการและการรักษาเป็นส่วนหนึ่งของเวชระเบียน ทีมรักษาเห็นอยู่แล้ว'**
  String get careTeamNote;

  /// No description provided for @scopeShared.
  ///
  /// In th, this message translates to:
  /// **'แบ่งปัน \"{scope}\" แล้ว'**
  String scopeShared(String scope);

  /// No description provided for @scopeRevoked.
  ///
  /// In th, this message translates to:
  /// **'ถอนสิทธิ์ \"{scope}\" แล้ว'**
  String scopeRevoked(String scope);

  /// No description provided for @allRevoked.
  ///
  /// In th, this message translates to:
  /// **'ถอนสิทธิ์ทั้งหมดของ {name} แล้ว'**
  String allRevoked(String name);

  /// No description provided for @addTrustedContact.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มผู้ติดต่อที่ไว้ใจ (DEMO)'**
  String get addTrustedContact;

  /// No description provided for @nameFictional.
  ///
  /// In th, this message translates to:
  /// **'ชื่อ (สมมติ)'**
  String get nameFictional;

  /// No description provided for @relationship.
  ///
  /// In th, this message translates to:
  /// **'ความสัมพันธ์'**
  String get relationship;

  /// No description provided for @phoneFictional.
  ///
  /// In th, this message translates to:
  /// **'เบอร์ติดต่อ (สมมติ)'**
  String get phoneFictional;

  /// No description provided for @add.
  ///
  /// In th, this message translates to:
  /// **'เพิ่ม'**
  String get add;

  /// No description provided for @contactsTitle.
  ///
  /// In th, this message translates to:
  /// **'ผู้ติดต่อและการแบ่งปัน'**
  String get contactsTitle;

  /// No description provided for @addContact.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มผู้ติดต่อ'**
  String get addContact;

  /// No description provided for @noContacts.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีผู้ติดต่อ'**
  String get noContacts;

  /// No description provided for @revokeAll.
  ///
  /// In th, this message translates to:
  /// **'ถอนทั้งหมด'**
  String get revokeAll;

  /// No description provided for @confirmedByPatient.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันโดยผู้ป่วยแล้ว'**
  String get confirmedByPatient;

  /// No description provided for @aiDraft.
  ///
  /// In th, this message translates to:
  /// **'ร่างจาก AI'**
  String get aiDraft;

  /// No description provided for @templateSummary.
  ///
  /// In th, this message translates to:
  /// **'สรุปจากแม่แบบ'**
  String get templateSummary;

  /// No description provided for @whatMattersTitle.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่สำคัญกับฉัน (What matters to me)'**
  String get whatMattersTitle;

  /// No description provided for @noConfirmedSummary.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีสรุปที่ยืนยันแล้ว'**
  String get noConfirmedSummary;

  /// No description provided for @patientYouCareFor.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยที่คุณดูแล: {name}'**
  String patientYouCareFor(String name);

  /// No description provided for @deathBannerSubtitle.
  ///
  /// In th, this message translates to:
  /// **'{date} — ดูรายการสิ่งที่ต้องทำสำหรับครอบครัว'**
  String deathBannerSubtitle(String date);

  /// No description provided for @byRole.
  ///
  /// In th, this message translates to:
  /// **'โดย{role}'**
  String byRole(String role);

  /// No description provided for @doneNofM.
  ///
  /// In th, this message translates to:
  /// **'เสร็จแล้ว {done} จาก {total} รายการ'**
  String doneNofM(String done, String total);

  /// No description provided for @plannedOn.
  ///
  /// In th, this message translates to:
  /// **'วางแผน {date} ({relative})'**
  String plannedOn(String date, String relative);

  /// No description provided for @deathBannerTitle.
  ///
  /// In th, this message translates to:
  /// **'ได้รับการยืนยันการเสียชีวิต (SIMULATED)'**
  String get deathBannerTitle;

  /// No description provided for @latestCheckIns.
  ///
  /// In th, this message translates to:
  /// **'การเช็กอินล่าสุด'**
  String get latestCheckIns;

  /// No description provided for @noCheckIns.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีการเช็กอิน'**
  String get noCheckIns;

  /// No description provided for @symptomWarnings.
  ///
  /// In th, this message translates to:
  /// **'คำเตือนจากอาการ (DEMO)'**
  String get symptomWarnings;

  /// No description provided for @noWarnings7d.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีอาการที่เข้าเงื่อนไขเตือนใน 7 วันที่ผ่านมา'**
  String get noWarnings7d;

  /// No description provided for @homeCareToday.
  ///
  /// In th, this message translates to:
  /// **'งานดูแลที่บ้านวันนี้'**
  String get homeCareToday;

  /// No description provided for @openList.
  ///
  /// In th, this message translates to:
  /// **'เปิดรายการ'**
  String get openList;

  /// No description provided for @upcomingTreatment.
  ///
  /// In th, this message translates to:
  /// **'การรักษาที่จะถึง'**
  String get upcomingTreatment;

  /// No description provided for @noPlannedVisits.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีนัดที่วางแผนไว้'**
  String get noPlannedVisits;

  /// No description provided for @symptomTimeline7d.
  ///
  /// In th, this message translates to:
  /// **'ไทม์ไลน์อาการ 7 วัน'**
  String get symptomTimeline7d;

  /// No description provided for @caregiverReportTitle.
  ///
  /// In th, this message translates to:
  /// **'รายงานจากผู้ดูแล'**
  String get caregiverReportTitle;

  /// No description provided for @caregiverReportBanner.
  ///
  /// In th, this message translates to:
  /// **'รายงานของคุณจะถูกบันทึกแยกจากของผู้ป่วย และแสดงชื่อคุณเป็นผู้รายงาน'**
  String get caregiverReportBanner;

  /// No description provided for @caregiverReportSection.
  ///
  /// In th, this message translates to:
  /// **'รายงานอาการ / สิ่งที่สังเกตเห็น'**
  String get caregiverReportSection;

  /// No description provided for @familyChecklistTitle.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่ครอบครัวต้องทำ'**
  String get familyChecklistTitle;

  /// No description provided for @simulatedAt.
  ///
  /// In th, this message translates to:
  /// **'เหตุการณ์จำลองเมื่อ {date}'**
  String simulatedAt(String date);

  /// No description provided for @afterDeathDisclaimer.
  ///
  /// In th, this message translates to:
  /// **'รายการช่วยจำเท่านั้น แอปไม่ได้แจ้งหน่วยงานราชการ ไม่กำหนดเส้นตาย และไม่ได้ให้คำแนะนำทางกฎหมาย'**
  String get afterDeathDisclaimer;

  /// No description provided for @noAfterDeathTasks.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีรายการหลังการเสียชีวิต\n(แสดงเมื่อผู้ดูแลระบบสาธิตจำลองเหตุการณ์ และคุณเป็นผู้ได้รับมอบหมาย)'**
  String get noAfterDeathTasks;

  /// No description provided for @noteValue.
  ///
  /// In th, this message translates to:
  /// **'โน้ต: {note}'**
  String noteValue(String note);

  /// No description provided for @noteSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกโน้ตแล้ว'**
  String get noteSaved;

  /// No description provided for @afterDeathTitle.
  ///
  /// In th, this message translates to:
  /// **'หลังการเสียชีวิต (SIMULATED)'**
  String get afterDeathTitle;

  /// No description provided for @sharedWishesTitle.
  ///
  /// In th, this message translates to:
  /// **'ความประสงค์ที่ได้รับแบ่งปัน'**
  String get sharedWishesTitle;

  /// No description provided for @documentsShort.
  ///
  /// In th, this message translates to:
  /// **'เอกสาร'**
  String get documentsShort;

  /// No description provided for @dailyCare.
  ///
  /// In th, this message translates to:
  /// **'งานดูแลประจำวัน'**
  String get dailyCare;

  /// No description provided for @noTasks.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีงาน'**
  String get noTasks;

  /// No description provided for @addNote.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มโน้ต'**
  String get addNote;

  /// No description provided for @chooseOrganizerAndQuote.
  ///
  /// In th, this message translates to:
  /// **'เลือกผู้จัดงานและขอใบเสนอราคา'**
  String get chooseOrganizerAndQuote;

  /// No description provided for @sendQuoteRequestTitle.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอใบเสนอราคา?'**
  String get sendQuoteRequestTitle;

  /// No description provided for @sendQuoteRequestBody.
  ///
  /// In th, this message translates to:
  /// **'ผู้จัดงาน \"{organizer}\" จะเห็นเฉพาะ: ชื่อครอบครัว ผู้ติดต่อ (คุณ) และความประสงค์งานศพที่ผู้ป่วยแบ่งปัน\nจะไม่เห็นการวินิจฉัย อาการ ยา ประกัน หรือเอกสารส่วนตัว\n\nนี่เป็นการสอบถามราคา ไม่ใช่การจองหรือชำระเงิน (DEMO)'**
  String sendQuoteRequestBody(String organizer);

  /// No description provided for @sendRequest.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอ'**
  String get sendRequest;

  /// No description provided for @requestSentTo.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอถึง {organizer} แล้ว'**
  String requestSentTo(String organizer);

  /// No description provided for @markedInterested.
  ///
  /// In th, this message translates to:
  /// **'แจ้งว่าสนใจแล้ว'**
  String get markedInterested;

  /// No description provided for @quoteDeclined.
  ///
  /// In th, this message translates to:
  /// **'ปฏิเสธใบเสนอราคาแล้ว'**
  String get quoteDeclined;

  /// No description provided for @sentAt.
  ///
  /// In th, this message translates to:
  /// **'ส่งเมื่อ {date}'**
  String sentAt(String date);

  /// No description provided for @sampleQuote.
  ///
  /// In th, this message translates to:
  /// **'ใบเสนอราคาตัวอย่าง: {amount}'**
  String sampleQuote(String amount);

  /// No description provided for @remarkValue.
  ///
  /// In th, this message translates to:
  /// **'หมายเหตุ: {note}'**
  String remarkValue(String note);

  /// No description provided for @receivedAt.
  ///
  /// In th, this message translates to:
  /// **'ได้รับเมื่อ {date}'**
  String receivedAt(String date);

  /// No description provided for @funeralOrganizersTitle.
  ///
  /// In th, this message translates to:
  /// **'ผู้จัดงานศพ (DEMO)'**
  String get funeralOrganizersTitle;

  /// No description provided for @organizersFictional.
  ///
  /// In th, this message translates to:
  /// **'รายชื่อผู้จัดงานเป็นข้อมูลสมมติ ไม่มีการจองหรือชำระเงินจริง'**
  String get organizersFictional;

  /// No description provided for @yourRequests.
  ///
  /// In th, this message translates to:
  /// **'คำขอของคุณ'**
  String get yourRequests;

  /// No description provided for @noRequests.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีคำขอ'**
  String get noRequests;

  /// No description provided for @chooseOrganizer.
  ///
  /// In th, this message translates to:
  /// **'เลือกผู้จัดงาน'**
  String get chooseOrganizer;

  /// No description provided for @requestQuote.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอใบเสนอราคา'**
  String get requestQuote;

  /// No description provided for @waitingForQuote.
  ///
  /// In th, this message translates to:
  /// **'รอผู้จัดงานส่งใบเสนอราคา'**
  String get waitingForQuote;

  /// No description provided for @interested.
  ///
  /// In th, this message translates to:
  /// **'สนใจ'**
  String get interested;

  /// No description provided for @decline.
  ///
  /// In th, this message translates to:
  /// **'ปฏิเสธ'**
  String get decline;

  /// No description provided for @updatedByPatient.
  ///
  /// In th, this message translates to:
  /// **'อัปเดตโดยผู้ป่วย {date}'**
  String updatedByPatient(String date);

  /// No description provided for @status.
  ///
  /// In th, this message translates to:
  /// **'สถานะ'**
  String get status;

  /// No description provided for @yourAccess.
  ///
  /// In th, this message translates to:
  /// **'สิทธิ์ที่คุณได้รับ'**
  String get yourAccess;

  /// No description provided for @nothingShared.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยยังไม่ได้แบ่งปันข้อมูลใดกับคุณ'**
  String get nothingShared;

  /// No description provided for @reference.
  ///
  /// In th, this message translates to:
  /// **'อ้างอิง'**
  String get reference;

  /// No description provided for @sharedDocuments.
  ///
  /// In th, this message translates to:
  /// **'เอกสารที่แบ่งปัน'**
  String get sharedDocuments;

  /// No description provided for @noFuneralWishes.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยยังไม่ได้บันทึกความประสงค์งานศพ'**
  String get noFuneralWishes;

  /// No description provided for @venue.
  ///
  /// In th, this message translates to:
  /// **'สถานที่'**
  String get venue;

  /// No description provided for @otherWishes.
  ///
  /// In th, this message translates to:
  /// **'ความประสงค์อื่น'**
  String get otherWishes;

  /// No description provided for @mainContact.
  ///
  /// In th, this message translates to:
  /// **'ผู้ติดต่อหลัก'**
  String get mainContact;

  /// No description provided for @patientPreferenceNotContract.
  ///
  /// In th, this message translates to:
  /// **'เป็นความต้องการของผู้ป่วย ไม่ใช่สัญญาหรือการจอง'**
  String get patientPreferenceNotContract;

  /// No description provided for @requestOrganizerQuote.
  ///
  /// In th, this message translates to:
  /// **'ขอใบเสนอราคาจากผู้จัดงาน'**
  String get requestOrganizerQuote;

  /// No description provided for @alertsCount.
  ///
  /// In th, this message translates to:
  /// **'การแจ้งเตือน {count}'**
  String alertsCount(String count);

  /// No description provided for @itemsCount.
  ///
  /// In th, this message translates to:
  /// **'{count} รายการ'**
  String itemsCount(String count);

  /// No description provided for @rosterTitle.
  ///
  /// In th, this message translates to:
  /// **'รายชื่อผู้ป่วย (DEMO)'**
  String get rosterTitle;

  /// No description provided for @noPatients.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีผู้ป่วย'**
  String get noPatients;

  /// No description provided for @lastCheckIn.
  ///
  /// In th, this message translates to:
  /// **'เช็กอินล่าสุด'**
  String get lastCheckIn;

  /// No description provided for @symptomReports7d.
  ///
  /// In th, this message translates to:
  /// **'รายงานอาการ 7 วัน'**
  String get symptomReports7d;

  /// No description provided for @lastTreatment.
  ///
  /// In th, this message translates to:
  /// **'การรักษาล่าสุด'**
  String get lastTreatment;

  /// No description provided for @nextVisit.
  ///
  /// In th, this message translates to:
  /// **'นัดครั้งถัดไป'**
  String get nextVisit;

  /// No description provided for @ageYears.
  ///
  /// In th, this message translates to:
  /// **'อายุ {age} ปี'**
  String ageYears(String age);

  /// No description provided for @clinicWishesNote.
  ///
  /// In th, this message translates to:
  /// **'แสดงเฉพาะความประสงค์การดูแลที่ผู้ป่วยอนุญาตให้ทีมรักษา ความประสงค์งานศพ ประกัน และเอกสารมรดกถูกซ่อน'**
  String get clinicWishesNote;

  /// No description provided for @pendingReview.
  ///
  /// In th, this message translates to:
  /// **'รอทบทวน'**
  String get pendingReview;

  /// No description provided for @nextFollowUp.
  ///
  /// In th, this message translates to:
  /// **'ติดตามครั้งถัดไป: {title} {date}'**
  String nextFollowUp(String title, String date);

  /// No description provided for @localTemplateDraft.
  ///
  /// In th, this message translates to:
  /// **'ร่างจากแม่แบบในเครื่อง — ไม่ใช่ AI'**
  String get localTemplateDraft;

  /// No description provided for @missingData.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลที่ขาด: {items}'**
  String missingData(String items);

  /// No description provided for @sources.
  ///
  /// In th, this message translates to:
  /// **'แหล่งข้อมูล: {ids}'**
  String sources(String ids);

  /// No description provided for @symptomTimelineWithTx.
  ///
  /// In th, this message translates to:
  /// **'ไทม์ไลน์อาการ {days} วัน + การรักษา'**
  String symptomTimelineWithTx(String days);

  /// No description provided for @hideFullTimeline.
  ///
  /// In th, this message translates to:
  /// **'ซ่อนไทม์ไลน์การรักษาเต็ม'**
  String get hideFullTimeline;

  /// No description provided for @showFullTimeline.
  ///
  /// In th, this message translates to:
  /// **'แสดงไทม์ไลน์การรักษาเต็ม (วางแผน vs ให้จริง)'**
  String get showFullTimeline;

  /// No description provided for @patientDetail.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลผู้ป่วย'**
  String get patientDetail;

  /// No description provided for @exportSummary.
  ///
  /// In th, this message translates to:
  /// **'ส่งออกสรุป'**
  String get exportSummary;

  /// No description provided for @diagnosis.
  ///
  /// In th, this message translates to:
  /// **'การวินิจฉัย'**
  String get diagnosis;

  /// No description provided for @regimen.
  ///
  /// In th, this message translates to:
  /// **'สูตรการรักษา'**
  String get regimen;

  /// No description provided for @patientAlerts.
  ///
  /// In th, this message translates to:
  /// **'การแจ้งเตือนของผู้ป่วยนี้'**
  String get patientAlerts;

  /// No description provided for @alertInbox.
  ///
  /// In th, this message translates to:
  /// **'กล่องแจ้งเตือน'**
  String get alertInbox;

  /// No description provided for @noOpenAlerts.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีการแจ้งเตือนที่เปิดอยู่'**
  String get noOpenAlerts;

  /// No description provided for @medLabMonitoring.
  ///
  /// In th, this message translates to:
  /// **'ติดตามยาและผลแล็บ'**
  String get medLabMonitoring;

  /// No description provided for @medLabMonitoringSubtitle.
  ///
  /// In th, this message translates to:
  /// **'รายการที่ถูกทำเครื่องหมายในอดีต — อ่านอย่างเดียว ไม่สั่งยา'**
  String get medLabMonitoringSubtitle;

  /// No description provided for @visitSummary.
  ///
  /// In th, this message translates to:
  /// **'สรุปก่อนพบแพทย์'**
  String get visitSummary;

  /// No description provided for @draftNursingNote.
  ///
  /// In th, this message translates to:
  /// **'ร่างบันทึกพยาบาล'**
  String get draftNursingNote;

  /// No description provided for @alertsDisclaimer.
  ///
  /// In th, this message translates to:
  /// **'การแจ้งเตือนเป็นกฎสาธิตอย่างง่าย ไม่ใช่ระบบคัดกรองทางคลินิกที่ผ่านการรับรอง'**
  String get alertsDisclaimer;

  /// No description provided for @filterOpen.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ปิด'**
  String get filterOpen;

  /// No description provided for @filterAll.
  ///
  /// In th, this message translates to:
  /// **'ทั้งหมด'**
  String get filterAll;

  /// No description provided for @statusChangedTo.
  ///
  /// In th, this message translates to:
  /// **'เปลี่ยนสถานะเป็น \"{status}\" แล้ว'**
  String statusChangedTo(String status);

  /// No description provided for @createdAtRule.
  ///
  /// In th, this message translates to:
  /// **'สร้าง {date} • กฎ {rule}'**
  String createdAtRule(String date, String rule);

  /// No description provided for @reportId.
  ///
  /// In th, this message translates to:
  /// **'รายงาน {id}'**
  String reportId(String id);

  /// No description provided for @ownerId.
  ///
  /// In th, this message translates to:
  /// **'ผู้รับผิดชอบ {id}'**
  String ownerId(String id);

  /// No description provided for @followUpValue.
  ///
  /// In th, this message translates to:
  /// **'การติดตาม: {note}'**
  String followUpValue(String note);

  /// No description provided for @noAlerts.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีการแจ้งเตือน'**
  String get noAlerts;

  /// No description provided for @followUp.
  ///
  /// In th, this message translates to:
  /// **'บันทึกการติดตาม'**
  String get followUp;

  /// No description provided for @followUpHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น โทรสอบถามผู้ป่วยแล้ว นัดมาตรวจเลือดพรุ่งนี้'**
  String get followUpHint;

  /// No description provided for @followUpSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกการติดตามแล้ว'**
  String get followUpSaved;

  /// No description provided for @acknowledge.
  ///
  /// In th, this message translates to:
  /// **'รับทราบ'**
  String get acknowledge;

  /// No description provided for @close.
  ///
  /// In th, this message translates to:
  /// **'ปิด'**
  String get close;

  /// No description provided for @assignedToYou.
  ///
  /// In th, this message translates to:
  /// **'มอบหมายให้คุณแล้ว'**
  String get assignedToYou;

  /// No description provided for @takeOwnership.
  ///
  /// In th, this message translates to:
  /// **'รับเป็นผู้รับผิดชอบ'**
  String get takeOwnership;

  /// No description provided for @viewPatient.
  ///
  /// In th, this message translates to:
  /// **'ดูผู้ป่วย'**
  String get viewPatient;

  /// No description provided for @draftFromNReports.
  ///
  /// In th, this message translates to:
  /// **'ร่างบันทึกจาก {count} รายงาน'**
  String draftFromNReports(String count);

  /// No description provided for @signConfirmTitle.
  ///
  /// In th, this message translates to:
  /// **'ลงนามจำลอง (SIMULATED)?'**
  String get signConfirmTitle;

  /// No description provided for @signConfirmBody.
  ///
  /// In th, this message translates to:
  /// **'การลงนามนี้เป็นการจำลองเท่านั้น ไม่ใช่การรับรองใน EHR และไม่ส่งข้อมูลไป HIS\nหลังลงนามจะแก้ไขไม่ได้ ต้องเพิ่ม addendum แทน'**
  String get signConfirmBody;

  /// No description provided for @signSimulated.
  ///
  /// In th, this message translates to:
  /// **'ลงนามจำลอง'**
  String get signSimulated;

  /// No description provided for @noteTitle.
  ///
  /// In th, this message translates to:
  /// **'บันทึก {id}'**
  String noteTitle(String id);

  /// No description provided for @signedAt.
  ///
  /// In th, this message translates to:
  /// **'ลงนามจำลองแล้ว {date}'**
  String signedAt(String date);

  /// No description provided for @noteDraftNotice.
  ///
  /// In th, this message translates to:
  /// **'ร่างนี้ดึงเฉพาะข้อความที่ผู้ป่วย/ผู้ดูแลรายงาน ระบบไม่สร้างผลตรวจร่างกายหรือการให้ยา กรุณาตรวจทานและกรอกเอง'**
  String get noteDraftNotice;

  /// No description provided for @selectReportsForNote.
  ///
  /// In th, this message translates to:
  /// **'เลือกรายงานอาการเพื่อร่างบันทึก (30 วัน)'**
  String get selectReportsForNote;

  /// No description provided for @noSymptomReports.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีรายงานอาการ'**
  String get noSymptomReports;

  /// No description provided for @noteDraftCreated.
  ///
  /// In th, this message translates to:
  /// **'สร้างร่างบันทึกแล้ว'**
  String get noteDraftCreated;

  /// No description provided for @noNotesForPatient.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีบันทึกพยาบาลสำหรับผู้ป่วยนี้'**
  String get noNotesForPatient;

  /// No description provided for @signedDone.
  ///
  /// In th, this message translates to:
  /// **'ลงนามจำลองแล้ว'**
  String get signedDone;

  /// No description provided for @objectiveHint.
  ///
  /// In th, this message translates to:
  /// **'กรอกโดยพยาบาล — ระบบไม่สร้างผลตรวจ'**
  String get objectiveHint;

  /// No description provided for @draftSaved2.
  ///
  /// In th, this message translates to:
  /// **'บันทึกร่างแล้ว'**
  String get draftSaved2;

  /// No description provided for @saveDraftShort.
  ///
  /// In th, this message translates to:
  /// **'บันทึกร่าง'**
  String get saveDraftShort;

  /// No description provided for @signSimulatedButton.
  ///
  /// In th, this message translates to:
  /// **'ลงนาม (จำลอง)'**
  String get signSimulatedButton;

  /// No description provided for @addAddendum.
  ///
  /// In th, this message translates to:
  /// **'เพิ่ม addendum'**
  String get addAddendum;

  /// No description provided for @addendumAdded.
  ///
  /// In th, this message translates to:
  /// **'เพิ่ม addendum แล้ว'**
  String get addendumAdded;

  /// No description provided for @saveAddendum.
  ///
  /// In th, this message translates to:
  /// **'บันทึก addendum'**
  String get saveAddendum;

  /// No description provided for @insProviderFictional.
  ///
  /// In th, this message translates to:
  /// **'บริษัทประกัน (สมมติ)'**
  String get insProviderFictional;

  /// No description provided for @insNickname.
  ///
  /// In th, this message translates to:
  /// **'ชื่อเรียกกรมธรรม์'**
  String get insNickname;

  /// No description provided for @insNumberFictional.
  ///
  /// In th, this message translates to:
  /// **'เลขกรมธรรม์ (สมมติ)'**
  String get insNumberFictional;

  /// No description provided for @insAgentContact.
  ///
  /// In th, this message translates to:
  /// **'ตัวแทน / ผู้ติดต่อ'**
  String get insAgentContact;

  /// No description provided for @insuranceBanner.
  ///
  /// In th, this message translates to:
  /// **'รายการนี้ช่วยให้ครอบครัวรู้ว่ามีกรมธรรม์อะไรบ้าง แอปไม่ได้เชื่อมต่อบริษัทประกัน ไม่คำนวณสินไหม และไม่ยื่นเคลมแทน'**
  String get insuranceBanner;

  /// No description provided for @addPolicyDemo.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มกรมธรรม์ (DEMO)'**
  String get addPolicyDemo;

  /// No description provided for @policyAdded.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มกรมธรรม์แล้ว'**
  String get policyAdded;

  /// No description provided for @addPolicy.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มกรมธรรม์'**
  String get addPolicy;

  /// No description provided for @noPolicies.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีกรมธรรม์'**
  String get noPolicies;

  /// No description provided for @company.
  ///
  /// In th, this message translates to:
  /// **'บริษัท'**
  String get company;

  /// No description provided for @policyNumber.
  ///
  /// In th, this message translates to:
  /// **'เลขกรมธรรม์'**
  String get policyNumber;

  /// No description provided for @insBeneficiary.
  ///
  /// In th, this message translates to:
  /// **'ผู้รับผลประโยชน์'**
  String get insBeneficiary;

  /// No description provided for @claimStatusField.
  ///
  /// In th, this message translates to:
  /// **'สถานะเอกสารเคลม (ติดตามเอง)'**
  String get claimStatusField;

  /// No description provided for @statusUpdated.
  ///
  /// In th, this message translates to:
  /// **'อัปเดตสถานะแล้ว'**
  String get statusUpdated;

  /// No description provided for @documentsPatientBanner.
  ///
  /// In th, this message translates to:
  /// **'บันทึกเฉพาะข้อมูลอ้างอิง (metadata) การอัปโหลดไฟล์จริงต้องรอระบบหลังบ้าน กรุณาอย่าใส่เอกสารจริงในต้นแบบนี้'**
  String get documentsPatientBanner;

  /// No description provided for @documentsSharedBanner.
  ///
  /// In th, this message translates to:
  /// **'แสดงเฉพาะเอกสารในหมวดที่ผู้ป่วยแบ่งปันกับคุณ'**
  String get documentsSharedBanner;

  /// No description provided for @fileStatusValue.
  ///
  /// In th, this message translates to:
  /// **'สถานะไฟล์: {status}'**
  String fileStatusValue(String status);

  /// No description provided for @accessCategoryValue.
  ///
  /// In th, this message translates to:
  /// **'หมวดสิทธิ์: {scope}'**
  String accessCategoryValue(String scope);

  /// No description provided for @referenceValue.
  ///
  /// In th, this message translates to:
  /// **'อ้างอิง: {ref}'**
  String referenceValue(String ref);

  /// No description provided for @contactValue.
  ///
  /// In th, this message translates to:
  /// **'ผู้ติดต่อ: {contact}'**
  String contactValue(String contact);

  /// No description provided for @whoCanSeeCategory.
  ///
  /// In th, this message translates to:
  /// **'ผู้ที่เห็นได้: ผู้ที่คุณแบ่งปันหมวด \"{scope}\"'**
  String whoCanSeeCategory(String scope);

  /// No description provided for @addDocument.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มข้อมูลเอกสาร'**
  String get addDocument;

  /// No description provided for @noAccessibleDocuments.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีเอกสารที่คุณเข้าถึงได้'**
  String get noAccessibleDocuments;

  /// No description provided for @addDocumentDemo.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มข้อมูลเอกสาร (DEMO)'**
  String get addDocumentDemo;

  /// No description provided for @type.
  ///
  /// In th, this message translates to:
  /// **'ประเภท'**
  String get type;

  /// No description provided for @referenceLocation.
  ///
  /// In th, this message translates to:
  /// **'อ้างอิง / ที่เก็บ'**
  String get referenceLocation;

  /// No description provided for @referenceLocationHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น เก็บที่สำนักงานทนาย (DEMO)'**
  String get referenceLocationHint;

  /// No description provided for @relatedContactOptional.
  ///
  /// In th, this message translates to:
  /// **'ผู้ติดต่อที่เกี่ยวข้อง (ไม่บังคับ)'**
  String get relatedContactOptional;

  /// No description provided for @remark.
  ///
  /// In th, this message translates to:
  /// **'หมายเหตุ'**
  String get remark;

  /// No description provided for @saveReference.
  ///
  /// In th, this message translates to:
  /// **'บันทึกข้อมูลอ้างอิง'**
  String get saveReference;

  /// No description provided for @referenceSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกข้อมูลอ้างอิงแล้ว (ไม่มีการอัปโหลดไฟล์)'**
  String get referenceSaved;

  /// No description provided for @lastWillBanner.
  ///
  /// In th, this message translates to:
  /// **'พินัยกรรม (Last Will) เกี่ยวกับทรัพย์สินและมรดก แยกจาก Living Will ซึ่งเกี่ยวกับการรักษาพยาบาล\nแอปนี้บันทึกเฉพาะ \"มีพินัยกรรมหรือไม่ เก็บที่ไหน และติดต่อใคร\" ไม่ร่างพินัยกรรมให้ และไม่ใช่คำแนะนำทางกฎหมาย'**
  String get lastWillBanner;

  /// No description provided for @addReference.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มข้อมูลอ้างอิง'**
  String get addReference;

  /// No description provided for @noLastWill.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีข้อมูลพินัยกรรม\nกด \"เพิ่มข้อมูลอ้างอิง\" เพื่อบันทึกที่เก็บและที่ปรึกษากฎหมาย'**
  String get noLastWill;

  /// No description provided for @storedAtReference.
  ///
  /// In th, this message translates to:
  /// **'ที่เก็บ / อ้างอิง'**
  String get storedAtReference;

  /// No description provided for @legalAdvisor.
  ///
  /// In th, this message translates to:
  /// **'ที่ปรึกษากฎหมาย'**
  String get legalAdvisor;

  /// No description provided for @updated.
  ///
  /// In th, this message translates to:
  /// **'อัปเดต'**
  String get updated;

  /// No description provided for @requestWithheld.
  ///
  /// In th, this message translates to:
  /// **'คำขอ {id} (รายละเอียดถูกถอนสิทธิ์)'**
  String requestWithheld(String id);

  /// No description provided for @quoteRequests.
  ///
  /// In th, this message translates to:
  /// **'คำขอใบเสนอราคา'**
  String get quoteRequests;

  /// No description provided for @organizerBanner.
  ///
  /// In th, this message translates to:
  /// **'คุณเห็นเฉพาะรายละเอียดงานศพขั้นต่ำที่ครอบครัวอนุญาต ไม่มีข้อมูลทางการแพทย์ ประกัน หรือเอกสารส่วนตัว'**
  String get organizerBanner;

  /// No description provided for @partnerFeeNote.
  ///
  /// In th, this message translates to:
  /// **'Partner referral fee (future): สมมติฐานทางธุรกิจในอนาคตเท่านั้น ไม่มีการเรียกเก็บเงินในต้นแบบนี้'**
  String get partnerFeeNote;

  /// No description provided for @sendSampleQuote.
  ///
  /// In th, this message translates to:
  /// **'ส่งใบเสนอราคาตัวอย่าง'**
  String get sendSampleQuote;

  /// No description provided for @editQuote.
  ///
  /// In th, this message translates to:
  /// **'แก้ไขใบเสนอราคา'**
  String get editQuote;

  /// No description provided for @lastSent.
  ///
  /// In th, this message translates to:
  /// **'ส่งล่าสุด {date}'**
  String lastSent(String date);

  /// No description provided for @sendQuote.
  ///
  /// In th, this message translates to:
  /// **'ส่งใบเสนอราคา'**
  String get sendQuote;

  /// No description provided for @updateQuote.
  ///
  /// In th, this message translates to:
  /// **'อัปเดตใบเสนอราคา'**
  String get updateQuote;

  /// No description provided for @sampleQuoteSent.
  ///
  /// In th, this message translates to:
  /// **'ส่งใบเสนอราคาตัวอย่างแล้ว'**
  String get sampleQuoteSent;

  /// No description provided for @requestDetail.
  ///
  /// In th, this message translates to:
  /// **'รายละเอียดคำขอ'**
  String get requestDetail;

  /// No description provided for @requestNotFound.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบคำขอนี้'**
  String get requestNotFound;

  /// No description provided for @familySharedMinimal.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลที่ครอบครัวแบ่งปัน (ขั้นต่ำ)'**
  String get familySharedMinimal;

  /// No description provided for @detailsWithdrawn.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วย/ครอบครัวถอนสิทธิ์การแบ่งปันความประสงค์งานศพแล้ว รายละเอียดจึงถูกซ่อน'**
  String get detailsWithdrawn;

  /// No description provided for @estimatedTotal.
  ///
  /// In th, this message translates to:
  /// **'ราคารวมโดยประมาณ (บาท)'**
  String get estimatedTotal;

  /// No description provided for @enterAmount.
  ///
  /// In th, this message translates to:
  /// **'กรุณากรอกจำนวนเงิน'**
  String get enterAmount;

  /// No description provided for @items.
  ///
  /// In th, this message translates to:
  /// **'รายการ'**
  String get items;

  /// No description provided for @itemsHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น สวดอภิธรรม 3 คืน, ดอกไม้, รถ'**
  String get itemsHint;

  /// No description provided for @enterItems.
  ///
  /// In th, this message translates to:
  /// **'กรุณากรอกรายการ'**
  String get enterItems;

  /// No description provided for @quoteNotContract.
  ///
  /// In th, this message translates to:
  /// **'ใบเสนอราคาเป็นตัวอย่าง ไม่ใช่สัญญา ไม่มีการชำระเงิน'**
  String get quoteNotContract;

  /// No description provided for @requestDeclined.
  ///
  /// In th, this message translates to:
  /// **'ปฏิเสธคำขอแล้ว'**
  String get requestDeclined;

  /// No description provided for @cannotTakeJob.
  ///
  /// In th, this message translates to:
  /// **'ไม่สามารถรับงานได้'**
  String get cannotTakeJob;

  /// No description provided for @adminBanner.
  ///
  /// In th, this message translates to:
  /// **'หน้านี้ใช้ควบคุมสถานการณ์จำลองระหว่างการนำเสนอเท่านั้น ไม่ใช่ฟีเจอร์ทางคลินิก ไม่มีการแจ้งหน่วยงานราชการ หรือยืนยันทางการแพทย์จริง'**
  String get adminBanner;

  /// No description provided for @adminPatientNominee.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วย: {patient} • ผู้ได้รับมอบหมาย: {nominee}'**
  String adminPatientNominee(String patient, String nominee);

  /// No description provided for @adminNoEvent.
  ///
  /// In th, this message translates to:
  /// **'สถานะ: ยังไม่มีเหตุการณ์'**
  String get adminNoEvent;

  /// No description provided for @adminSimulatedAt.
  ///
  /// In th, this message translates to:
  /// **'สถานะ: จำลองเมื่อ {date}'**
  String adminSimulatedAt(String date);

  /// No description provided for @simulateDeathBody.
  ///
  /// In th, this message translates to:
  /// **'จำลองว่าระบบได้รับการยืนยันการเสียชีวิตของผู้ป่วยสมมติ\n• ไม่ใช่การแจ้งจากผู้ดูแล ไม่ใช่การส่งข้อมูลถึงรัฐ ไม่ใช่การยืนยันทางการแพทย์\n• ผู้ดูแลที่ได้รับมอบหมายจะเห็นรายการสิ่งที่ต้องทำ\nเวลา: {time}'**
  String simulateDeathBody(String time);

  /// No description provided for @simulateEvent.
  ///
  /// In th, this message translates to:
  /// **'จำลองเหตุการณ์'**
  String get simulateEvent;

  /// No description provided for @eventSimulated.
  ///
  /// In th, this message translates to:
  /// **'จำลองเหตุการณ์แล้ว — สลับไปบทบาทผู้ดูแลเพื่อดูรายการ'**
  String get eventSimulated;

  /// No description provided for @notSet.
  ///
  /// In th, this message translates to:
  /// **'ไม่ได้ตั้ง'**
  String get notSet;

  /// No description provided for @isSet.
  ///
  /// In th, this message translates to:
  /// **'ตั้งแล้ว'**
  String get isSet;

  /// No description provided for @resetBody.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลสมมติทั้งหมดจะกลับเป็นค่าเริ่มต้น (การแก้ไขทั้งหมดจะหายไป)'**
  String get resetBody;

  /// No description provided for @reset.
  ///
  /// In th, this message translates to:
  /// **'รีเซ็ต'**
  String get reset;

  /// No description provided for @adminTitle.
  ///
  /// In th, this message translates to:
  /// **'Demo Admin (สาธิตเท่านั้น)'**
  String get adminTitle;

  /// No description provided for @deathEventTitle.
  ///
  /// In th, this message translates to:
  /// **'เหตุการณ์ยืนยันการเสียชีวิต (SIMULATED)'**
  String get deathEventTitle;

  /// No description provided for @eventCleared.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกเหตุการณ์จำลองแล้ว'**
  String get eventCleared;

  /// No description provided for @clearEvent.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกเหตุการณ์จำลอง'**
  String get clearEvent;

  /// No description provided for @apiConnection.
  ///
  /// In th, this message translates to:
  /// **'การเชื่อมต่อ API'**
  String get apiConnection;

  /// No description provided for @mode.
  ///
  /// In th, this message translates to:
  /// **'โหมด'**
  String get mode;

  /// No description provided for @modesNotMixed.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลจากสองโหมดไม่ถูกผสมกัน การสลับจะโหลดข้อมูลใหม่ทั้งหมด'**
  String get modesNotMixed;

  /// No description provided for @resetDemo.
  ///
  /// In th, this message translates to:
  /// **'รีเซ็ตข้อมูลสาธิต'**
  String get resetDemo;

  /// No description provided for @resetDemoQ.
  ///
  /// In th, this message translates to:
  /// **'รีเซ็ตข้อมูลสาธิต?'**
  String get resetDemoQ;

  /// No description provided for @demoReset.
  ///
  /// In th, this message translates to:
  /// **'รีเซ็ตข้อมูลแล้ว'**
  String get demoReset;

  /// No description provided for @needHelpBody.
  ///
  /// In th, this message translates to:
  /// **'ระบบสร้างการแจ้งเตือนสาธิต (DEMO) ให้ทีมพยาบาลเห็นในแอปแล้ว แต่ยังไม่มีใครตรวจดูจนกว่าพยาบาลจะกดรับทราบ'**
  String get needHelpBody;

  /// No description provided for @saving.
  ///
  /// In th, this message translates to:
  /// **'กำลังบันทึก…'**
  String get saving;

  /// No description provided for @saveCheckIn.
  ///
  /// In th, this message translates to:
  /// **'บันทึกเช็กอิน'**
  String get saveCheckIn;

  /// No description provided for @checkInSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกการเช็กอินแล้ว'**
  String get checkInSaved;

  /// No description provided for @checkInToday.
  ///
  /// In th, this message translates to:
  /// **'เช็กอินวันนี้'**
  String get checkInToday;

  /// No description provided for @extraNoteOptional.
  ///
  /// In th, this message translates to:
  /// **'บันทึกเพิ่มเติม (ไม่บังคับ)'**
  String get extraNoteOptional;

  /// No description provided for @chooseSymptom.
  ///
  /// In th, this message translates to:
  /// **'กรุณาเลือกอาการ'**
  String get chooseSymptom;

  /// No description provided for @redFlagAlertCreated.
  ///
  /// In th, this message translates to:
  /// **'ระบบสร้างการแจ้งเตือนสาธิตในแอปแล้ว ยังไม่มีพยาบาลตรวจดูจนกว่าจะกดรับทราบ และไม่มีการโทรแจ้งฉุกเฉินใด ๆ'**
  String get redFlagAlertCreated;

  /// No description provided for @reporterValue.
  ///
  /// In th, this message translates to:
  /// **'ผู้รายงาน: {name}'**
  String reporterValue(String name);

  /// No description provided for @occurredAt.
  ///
  /// In th, this message translates to:
  /// **'เกิดอาการเมื่อ: {date}'**
  String occurredAt(String date);

  /// No description provided for @submitSymptom.
  ///
  /// In th, this message translates to:
  /// **'ส่งรายงานอาการ'**
  String get submitSymptom;

  /// No description provided for @symptomSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกรายงานอาการแล้ว'**
  String get symptomSaved;

  /// No description provided for @urgentAdvice.
  ///
  /// In th, this message translates to:
  /// **'คำแนะนำเร่งด่วน (DEMO)'**
  String get urgentAdvice;

  /// No description provided for @iObserved.
  ///
  /// In th, this message translates to:
  /// **'ฉันสังเกตเห็นเอง'**
  String get iObserved;

  /// No description provided for @patientToldMe.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วยเล่าให้ฟัง'**
  String get patientToldMe;

  /// No description provided for @measuredTemp.
  ///
  /// In th, this message translates to:
  /// **'อุณหภูมิที่วัดได้ (°C)'**
  String get measuredTemp;

  /// No description provided for @tempRange.
  ///
  /// In th, this message translates to:
  /// **'กรุณากรอกตัวเลข 30–45'**
  String get tempRange;

  /// No description provided for @describeSymptom.
  ///
  /// In th, this message translates to:
  /// **'เล่าอาการด้วยคำของคุณ'**
  String get describeSymptom;

  /// No description provided for @otherSymptomHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น แผลในปาก กลืนลำบาก ผื่น ชาปลายมือ เลือดออก ปัสสาวะ อารมณ์ ความจำ'**
  String get otherSymptomHint;

  /// No description provided for @symptomHint.
  ///
  /// In th, this message translates to:
  /// **'เกิดอะไรขึ้น เป็นมากแค่ไหน'**
  String get symptomHint;

  /// No description provided for @describeShort.
  ///
  /// In th, this message translates to:
  /// **'กรุณาเล่าอาการสั้น ๆ'**
  String get describeShort;

  /// No description provided for @severity.
  ///
  /// In th, this message translates to:
  /// **'ความรุนแรง'**
  String get severity;

  /// No description provided for @trend.
  ///
  /// In th, this message translates to:
  /// **'แนวโน้ม'**
  String get trend;

  /// No description provided for @moreDetailsOptional.
  ///
  /// In th, this message translates to:
  /// **'รายละเอียดเพิ่มเติม (ไม่บังคับ)'**
  String get moreDetailsOptional;

  /// No description provided for @frequency.
  ///
  /// In th, this message translates to:
  /// **'ความถี่'**
  String get frequency;

  /// No description provided for @frequencyHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น วันละ 3 ครั้ง'**
  String get frequencyHint;

  /// No description provided for @dailyImpact.
  ///
  /// In th, this message translates to:
  /// **'ผลต่อกิจวัตรประจำวัน'**
  String get dailyImpact;

  /// No description provided for @actionsTaken.
  ///
  /// In th, this message translates to:
  /// **'ทำอะไรไปแล้วบ้าง'**
  String get actionsTaken;

  /// No description provided for @actionsHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น กินยาแก้ปวด'**
  String get actionsHint;

  /// No description provided for @outcome.
  ///
  /// In th, this message translates to:
  /// **'ผลหลังทำ'**
  String get outcome;

  /// No description provided for @wantCallback.
  ///
  /// In th, this message translates to:
  /// **'ต้องการให้ทีมรักษาติดต่อกลับ'**
  String get wantCallback;

  /// No description provided for @givenOn.
  ///
  /// In th, this message translates to:
  /// **'ให้จริง {date}'**
  String givenOn(String date);

  /// No description provided for @plannedDate.
  ///
  /// In th, this message translates to:
  /// **'วางแผน {date}'**
  String plannedDate(String date);

  /// No description provided for @severityValue.
  ///
  /// In th, this message translates to:
  /// **'ความรุนแรง: {value}'**
  String severityValue(String value);

  /// No description provided for @trendValue.
  ///
  /// In th, this message translates to:
  /// **'แนวโน้ม: {value}'**
  String trendValue(String value);

  /// No description provided for @temperatureValue.
  ///
  /// In th, this message translates to:
  /// **'อุณหภูมิ {temp}°C'**
  String temperatureValue(String temp);

  /// No description provided for @nothingInRange.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีรายการในช่วงเวลานี้'**
  String get nothingInRange;

  /// No description provided for @symptomTimelineCount.
  ///
  /// In th, this message translates to:
  /// **'ไทม์ไลน์อาการ ({count} รายการ)'**
  String symptomTimelineCount(String count);

  /// No description provided for @mySymptoms.
  ///
  /// In th, this message translates to:
  /// **'อาการของฉัน'**
  String get mySymptoms;

  /// No description provided for @reportSymptom.
  ///
  /// In th, this message translates to:
  /// **'รายงานอาการ'**
  String get reportSymptom;

  /// No description provided for @chemoDatesShown.
  ///
  /// In th, this message translates to:
  /// **'วันที่ให้ยาเคมีบำบัดแสดงไว้เพื่อเทียบ'**
  String get chemoDatesShown;

  /// No description provided for @reportSymptomText.
  ///
  /// In th, this message translates to:
  /// **'รายงานอาการ (พิมพ์ข้อความ)'**
  String get reportSymptomText;

  /// No description provided for @labs.
  ///
  /// In th, this message translates to:
  /// **'ผลแล็บ'**
  String get labs;

  /// No description provided for @referenceRange.
  ///
  /// In th, this message translates to:
  /// **'ช่วงอ้างอิง {range}'**
  String referenceRange(String range);

  /// No description provided for @low.
  ///
  /// In th, this message translates to:
  /// **'ต่ำ'**
  String get low;

  /// No description provided for @high.
  ///
  /// In th, this message translates to:
  /// **'สูง'**
  String get high;

  /// No description provided for @symptomValue.
  ///
  /// In th, this message translates to:
  /// **'อาการ: {symptom}'**
  String symptomValue(String symptom);

  /// No description provided for @diffFromPlan.
  ///
  /// In th, this message translates to:
  /// **'ต่างจากแผน'**
  String get diffFromPlan;

  /// No description provided for @stage.
  ///
  /// In th, this message translates to:
  /// **'ระยะ'**
  String get stage;

  /// No description provided for @unknown.
  ///
  /// In th, this message translates to:
  /// **'ไม่ทราบ'**
  String get unknown;

  /// No description provided for @treatmentType.
  ///
  /// In th, this message translates to:
  /// **'ประเภทการรักษา'**
  String get treatmentType;

  /// No description provided for @exportHeading.
  ///
  /// In th, this message translates to:
  /// **'สรุปการรักษาและอาการ — ข้อมูลสมมติ (DEMO) ห้ามใช้ทางการแพทย์'**
  String get exportHeading;

  /// No description provided for @generatedAt.
  ///
  /// In th, this message translates to:
  /// **'สร้างเมื่อ {date}'**
  String generatedAt(String date);

  /// No description provided for @exportPatient.
  ///
  /// In th, this message translates to:
  /// **'ผู้ป่วย: {name} ({hn})'**
  String exportPatient(String name, String hn);

  /// No description provided for @exportDiagnosis.
  ///
  /// In th, this message translates to:
  /// **'การวินิจฉัย: {value}'**
  String exportDiagnosis(String value);

  /// No description provided for @exportRegimen.
  ///
  /// In th, this message translates to:
  /// **'สูตรการรักษา: {value}'**
  String exportRegimen(String value);

  /// No description provided for @exportTimeline.
  ///
  /// In th, this message translates to:
  /// **'ไทม์ไลน์การรักษา:'**
  String get exportTimeline;

  /// No description provided for @exportSymptoms90.
  ///
  /// In th, this message translates to:
  /// **'อาการ 90 วันล่าสุด:'**
  String get exportSymptoms90;

  /// No description provided for @nothingForFilter.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีรายการในตัวกรองนี้'**
  String get nothingForFilter;

  /// No description provided for @cycle.
  ///
  /// In th, this message translates to:
  /// **'รอบที่'**
  String get cycle;

  /// No description provided for @plannedDateLabel.
  ///
  /// In th, this message translates to:
  /// **'วันที่วางแผน'**
  String get plannedDateLabel;

  /// No description provided for @givenDateLabel.
  ///
  /// In th, this message translates to:
  /// **'วันที่ให้จริง'**
  String get givenDateLabel;

  /// No description provided for @dose.
  ///
  /// In th, this message translates to:
  /// **'ขนาดยา'**
  String get dose;

  /// No description provided for @details.
  ///
  /// In th, this message translates to:
  /// **'รายละเอียด'**
  String get details;

  /// No description provided for @nearbyLabs.
  ///
  /// In th, this message translates to:
  /// **'ผลแล็บใกล้เคียง (±7 วัน)'**
  String get nearbyLabs;

  /// No description provided for @nearbySymptoms.
  ///
  /// In th, this message translates to:
  /// **'อาการที่รายงานใกล้เคียง (±7 วัน)'**
  String get nearbySymptoms;

  /// No description provided for @readOnlyNoDose.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลอ่านอย่างเดียว แอปไม่คำนวณขนาดยาหรืออนุมัติการรักษา'**
  String get readOnlyNoDose;

  /// No description provided for @treatmentOverview.
  ///
  /// In th, this message translates to:
  /// **'ภาพรวมการรักษา'**
  String get treatmentOverview;

  /// No description provided for @regimenCycle.
  ///
  /// In th, this message translates to:
  /// **'สูตร / รอบปัจจุบัน'**
  String get regimenCycle;

  /// No description provided for @lastGiven.
  ///
  /// In th, this message translates to:
  /// **'ให้ล่าสุด'**
  String get lastGiven;

  /// No description provided for @nextPlanned.
  ///
  /// In th, this message translates to:
  /// **'ครั้งถัดไป (วางแผน)'**
  String get nextPlanned;

  /// No description provided for @ancTrend.
  ///
  /// In th, this message translates to:
  /// **'แนวโน้ม ANC (Mock FHIR)'**
  String get ancTrend;

  /// No description provided for @exportTitle.
  ///
  /// In th, this message translates to:
  /// **'ส่งออกสรุป (ข้อความ)'**
  String get exportTitle;

  /// No description provided for @copiedSummary.
  ///
  /// In th, this message translates to:
  /// **'คัดลอกสรุปแล้ว — นำไปวางเพื่อแชร์ได้'**
  String get copiedSummary;

  /// No description provided for @copyToShare.
  ///
  /// In th, this message translates to:
  /// **'คัดลอกเพื่อแชร์'**
  String get copyToShare;

  /// No description provided for @myTreatment.
  ///
  /// In th, this message translates to:
  /// **'การรักษาของฉัน'**
  String get myTreatment;

  /// No description provided for @exportShare.
  ///
  /// In th, this message translates to:
  /// **'ส่งออก / แชร์'**
  String get exportShare;

  /// No description provided for @treatmentBanner.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลการรักษาแสดงแบบอ่านอย่างเดียว ป้าย \"Mock FHIR\" หมายถึงข้อมูลจำลองจากระบบโรงพยาบาล'**
  String get treatmentBanner;

  /// No description provided for @onb1Eyebrow.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่แอปช่วยได้'**
  String get onb1Eyebrow;

  /// No description provided for @onb1Title.
  ///
  /// In th, this message translates to:
  /// **'แม้วันที่พูดไม่ได้\nความประสงค์ของคุณจะไม่หายไป'**
  String get onb1Title;

  /// No description provided for @onb1Body.
  ///
  /// In th, this message translates to:
  /// **'บันทึกสิ่งที่สำคัญกับคุณ ให้ครอบครัวและทีมรักษาเข้าใจ — ทำเมื่อพร้อม แก้ไขได้เสมอ'**
  String get onb1Body;

  /// No description provided for @onb1Point1.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่สำคัญกับฉัน และ Living Will'**
  String get onb1Point1;

  /// No description provided for @onb1Point2.
  ///
  /// In th, this message translates to:
  /// **'ความประสงค์งานศพ'**
  String get onb1Point2;

  /// No description provided for @onb1Point3.
  ///
  /// In th, this message translates to:
  /// **'รายงานอาการ และไทม์ไลน์การรักษา'**
  String get onb1Point3;

  /// No description provided for @onb2Eyebrow.
  ///
  /// In th, this message translates to:
  /// **'คำแนะนำ ไม่ใช่ห้องฉุกเฉิน'**
  String get onb2Eyebrow;

  /// No description provided for @onb2Title.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลในแอปคือความรู้\nไม่ใช่การวินิจฉัย'**
  String get onb2Title;

  /// No description provided for @onb2Point1.
  ///
  /// In th, this message translates to:
  /// **'ฉุกเฉินโทร 1669'**
  String get onb2Point1;

  /// No description provided for @onb2Point2.
  ///
  /// In th, this message translates to:
  /// **'ไข้ ≥ 38°C ระหว่างเคมีบำบัด: ติดต่อทีมรักษาทันที'**
  String get onb2Point2;

  /// No description provided for @onb3Eyebrow.
  ///
  /// In th, this message translates to:
  /// **'ความเป็นส่วนตัว'**
  String get onb3Eyebrow;

  /// No description provided for @onb3Title.
  ///
  /// In th, this message translates to:
  /// **'คุณเลือกเองว่า\nใครเห็นอะไร'**
  String get onb3Title;

  /// No description provided for @onb3Body.
  ///
  /// In th, this message translates to:
  /// **'แบ่งปันทีละหมวด ถอนสิทธิ์ได้ทุกเมื่อ ผู้ดูแลไม่ได้รับสิทธิ์โดยอัตโนมัติ'**
  String get onb3Body;

  /// No description provided for @onb3Point1.
  ///
  /// In th, this message translates to:
  /// **'ต้นแบบนี้ใช้ข้อมูลสมมติ (DEMO) เท่านั้น'**
  String get onb3Point1;

  /// No description provided for @onb3Point2.
  ///
  /// In th, this message translates to:
  /// **'กรุณาอย่ากรอกข้อมูลสุขภาพหรือเอกสารจริง'**
  String get onb3Point2;

  /// No description provided for @getStarted.
  ///
  /// In th, this message translates to:
  /// **'เริ่มใช้งาน'**
  String get getStarted;

  /// No description provided for @previewReady.
  ///
  /// In th, this message translates to:
  /// **'พร้อมปรึกษาแพทย์'**
  String get previewReady;

  /// No description provided for @previewSharedWithSon.
  ///
  /// In th, this message translates to:
  /// **'แบ่งปันกับลูกชาย'**
  String get previewSharedWithSon;

  /// No description provided for @previewTwoCategories.
  ///
  /// In th, this message translates to:
  /// **'2 หมวด'**
  String get previewTwoCategories;

  /// No description provided for @skip.
  ///
  /// In th, this message translates to:
  /// **'ข้าม'**
  String get skip;

  /// No description provided for @previewEyebrow.
  ///
  /// In th, this message translates to:
  /// **'ตัวอย่าง (DEMO)'**
  String get previewEyebrow;

  /// No description provided for @demoOnly.
  ///
  /// In th, this message translates to:
  /// **'สาธิตเท่านั้น'**
  String get demoOnly;

  /// No description provided for @chooseDemoRole.
  ///
  /// In th, this message translates to:
  /// **'เลือกบทบาทสาธิต (DEMO)'**
  String get chooseDemoRole;

  /// No description provided for @roleSelectBody.
  ///
  /// In th, this message translates to:
  /// **'ทุกคนในรายการเป็นบุคคลสมมติ การเลือกบทบาทไม่ใช่การยืนยันตัวตน'**
  String get roleSelectBody;

  /// No description provided for @greeting.
  ///
  /// In th, this message translates to:
  /// **'สวัสดีค่ะ {name}'**
  String greeting(String name);

  /// No description provided for @latestStatus.
  ///
  /// In th, this message translates to:
  /// **'สถานะล่าสุด'**
  String get latestStatus;

  /// No description provided for @nextAppointments.
  ///
  /// In th, this message translates to:
  /// **'นัดและการรักษาครั้งถัดไป'**
  String get nextAppointments;

  /// No description provided for @seeAll.
  ///
  /// In th, this message translates to:
  /// **'ดูทั้งหมด'**
  String get seeAll;

  /// No description provided for @careGuideTitle.
  ///
  /// In th, this message translates to:
  /// **'คู่มือดูแลตัวเอง'**
  String get careGuideTitle;

  /// No description provided for @heroEyebrow.
  ///
  /// In th, this message translates to:
  /// **'My Wishes · ความประสงค์ของฉัน'**
  String get heroEyebrow;

  /// No description provided for @heroBody.
  ///
  /// In th, this message translates to:
  /// **'บันทึกเมื่อพร้อม ไม่บังคับ แก้ไขได้เสมอ'**
  String get heroBody;

  /// No description provided for @openMyWishes.
  ///
  /// In th, this message translates to:
  /// **'เปิดความประสงค์ของฉัน'**
  String get openMyWishes;

  /// No description provided for @consentPrivacy.
  ///
  /// In th, this message translates to:
  /// **'ความยินยอมและความเป็นส่วนตัว'**
  String get consentPrivacy;

  /// No description provided for @consentBody.
  ///
  /// In th, this message translates to:
  /// **'• ข้อมูลทั้งหมดในต้นแบบนี้เป็นข้อมูลสมมติ\n• คุณเลือกแบ่งปันทีละหมวดได้ในหน้า \"ผู้ติดต่อและการแบ่งปัน\"\n• ข้อมูลในโหมด DEMO เก็บในเครื่องนี้ (ไม่เข้ารหัส) ห้ามใส่ข้อมูลจริง'**
  String get consentBody;

  /// No description provided for @languageBody.
  ///
  /// In th, this message translates to:
  /// **'เลือกภาษาที่ใช้แสดงในแอป ชื่อบุคคลจะแสดงเป็นภาษาไทยเสมอ'**
  String get languageBody;

  /// No description provided for @careGuideSubtitle.
  ///
  /// In th, this message translates to:
  /// **'บทความ ค้นหา และถามคำถาม'**
  String get careGuideSubtitle;

  /// No description provided for @questionsForTeam.
  ///
  /// In th, this message translates to:
  /// **'คำถามที่อยากถามทีมรักษา'**
  String get questionsForTeam;

  /// No description provided for @questionsHowTo.
  ///
  /// In th, this message translates to:
  /// **'พิมพ์คำถามลงในบันทึกการเช็กอิน (ลงท้ายด้วย ?) แล้วจะแสดงที่นี่เพื่อนำไปถามในวันนัด'**
  String get questionsHowTo;

  /// No description provided for @profileDemo.
  ///
  /// In th, this message translates to:
  /// **'โปรไฟล์ (DEMO)'**
  String get profileDemo;

  /// No description provided for @name.
  ///
  /// In th, this message translates to:
  /// **'ชื่อ'**
  String get name;

  /// No description provided for @age.
  ///
  /// In th, this message translates to:
  /// **'อายุ'**
  String get age;

  /// No description provided for @replayOnboarding.
  ///
  /// In th, this message translates to:
  /// **'ดูคำแนะนำการใช้งานอีกครั้ง'**
  String get replayOnboarding;

  /// No description provided for @educationNotice.
  ///
  /// In th, this message translates to:
  /// **'เนื้อหาเพื่อการศึกษา ไม่ใช่คำแนะนำทางการแพทย์เฉพาะบุคคล'**
  String get educationNotice;

  /// No description provided for @searching.
  ///
  /// In th, this message translates to:
  /// **'กำลังค้นหา…'**
  String get searching;

  /// No description provided for @ask.
  ///
  /// In th, this message translates to:
  /// **'ถาม'**
  String get ask;

  /// No description provided for @noMatchingSource.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีแหล่งอ้างอิงที่ตรงกัน'**
  String get noMatchingSource;

  /// No description provided for @sourceArticle.
  ///
  /// In th, this message translates to:
  /// **'แหล่งที่มา: บทความ \"{title}\" ในคู่มือนี้'**
  String sourceArticle(String title);

  /// No description provided for @sourceValue.
  ///
  /// In th, this message translates to:
  /// **'แหล่งที่มา: {source}'**
  String sourceValue(String source);

  /// No description provided for @askTyped.
  ///
  /// In th, this message translates to:
  /// **'ถามคำถาม (พิมพ์)'**
  String get askTyped;

  /// No description provided for @askHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น มีไข้ต้องทำอย่างไร'**
  String get askHint;

  /// No description provided for @searchArticles.
  ///
  /// In th, this message translates to:
  /// **'ค้นหาบทความ'**
  String get searchArticles;

  /// No description provided for @noArticles.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบบทความ'**
  String get noArticles;

  /// No description provided for @familyContacts.
  ///
  /// In th, this message translates to:
  /// **'ผู้ติดต่อในครอบครัว'**
  String get familyContacts;

  /// No description provided for @guideSource.
  ///
  /// In th, this message translates to:
  /// **'เนื้อหาตัวอย่างเพื่อการสาธิต (DEMO) — ยังไม่ผ่านการตรวจทานโดยทีมแพทย์ ห้ามใช้แทนคำแนะนำเฉพาะบุคคล'**
  String get guideSource;

  /// No description provided for @guideAfterChemoTitle.
  ///
  /// In th, this message translates to:
  /// **'การดูแลตัวเองหลังได้รับเคมีบำบัด'**
  String get guideAfterChemoTitle;

  /// No description provided for @guideAfterChemoCategory.
  ///
  /// In th, this message translates to:
  /// **'หลังการรักษา'**
  String get guideAfterChemoCategory;

  /// No description provided for @guideAfterChemoBody.
  ///
  /// In th, this message translates to:
  /// **'พักผ่อนให้เพียงพอ ล้างมือบ่อย ๆ หลีกเลี่ยงคนที่ป่วยเป็นหวัด จดบันทึกอาการทุกวัน และนำบันทึกไปคุยกับทีมรักษาในวันนัด'**
  String get guideAfterChemoBody;

  /// No description provided for @guideAfterChemoKeywords.
  ///
  /// In th, this message translates to:
  /// **'เคมี, หลังให้ยา, คีโม, ดูแลตัวเอง, chemo'**
  String get guideAfterChemoKeywords;

  /// No description provided for @guideHydrationTitle.
  ///
  /// In th, this message translates to:
  /// **'การดื่มน้ำให้เพียงพอ'**
  String get guideHydrationTitle;

  /// No description provided for @guideHydrationCategory.
  ///
  /// In th, this message translates to:
  /// **'การกินอยู่'**
  String get guideHydrationCategory;

  /// No description provided for @guideHydrationBody.
  ///
  /// In th, this message translates to:
  /// **'จิบน้ำบ่อย ๆ ตลอดวัน สังเกตสีปัสสาวะ หากท้องเสียหรืออาเจียนมากจนดื่มน้ำไม่ได้ ให้ติดต่อทีมรักษา'**
  String get guideHydrationBody;

  /// No description provided for @guideHydrationKeywords.
  ///
  /// In th, this message translates to:
  /// **'น้ำ, ดื่มน้ำ, ขาดน้ำ, ท้องเสีย, ปัสสาวะ'**
  String get guideHydrationKeywords;

  /// No description provided for @guideMouthTitle.
  ///
  /// In th, this message translates to:
  /// **'การดูแลช่องปาก'**
  String get guideMouthTitle;

  /// No description provided for @guideMouthCategory.
  ///
  /// In th, this message translates to:
  /// **'การดูแลร่างกาย'**
  String get guideMouthCategory;

  /// No description provided for @guideMouthBody.
  ///
  /// In th, this message translates to:
  /// **'ใช้แปรงขนนุ่ม บ้วนปากด้วยน้ำเกลืออ่อน ๆ หลังอาหาร หลีกเลี่ยงอาหารเผ็ดจัดหรือร้อนจัด หากเจ็บจนกินไม่ได้ให้แจ้งทีมรักษา'**
  String get guideMouthBody;

  /// No description provided for @guideMouthKeywords.
  ///
  /// In th, this message translates to:
  /// **'ปาก, แผลในปาก, ช่องปาก, กลืน, ฟัน'**
  String get guideMouthKeywords;

  /// No description provided for @guideFatigueTitle.
  ///
  /// In th, this message translates to:
  /// **'รับมือกับความอ่อนเพลีย'**
  String get guideFatigueTitle;

  /// No description provided for @guideFatigueCategory.
  ///
  /// In th, this message translates to:
  /// **'อาการ'**
  String get guideFatigueCategory;

  /// No description provided for @guideFatigueBody.
  ///
  /// In th, this message translates to:
  /// **'แบ่งกิจกรรมเป็นช่วงสั้น ๆ พักระหว่างวัน ขยับร่างกายเบา ๆ ตามที่ทำได้ และให้ครอบครัวช่วยงานบ้านที่หนัก'**
  String get guideFatigueBody;

  /// No description provided for @guideFatigueKeywords.
  ///
  /// In th, this message translates to:
  /// **'เพลีย, เหนื่อย, อ่อนเพลีย, ไม่มีแรง, นอน'**
  String get guideFatigueKeywords;

  /// No description provided for @guideFeverTitle.
  ///
  /// In th, this message translates to:
  /// **'ไข้และอาการที่ต้องรีบติดต่อทีมรักษา'**
  String get guideFeverTitle;

  /// No description provided for @guideFeverCategory.
  ///
  /// In th, this message translates to:
  /// **'อาการเร่งด่วน'**
  String get guideFeverCategory;

  /// No description provided for @guideFeverBody.
  ///
  /// In th, this message translates to:
  /// **'หากมีไข้ตั้งแต่ 38°C ขึ้นไประหว่างได้รับเคมีบำบัด ให้ติดต่อทีมรักษาทันที หากหายใจลำบากรุนแรง เจ็บหน้าอก หรือหมดสติ ให้โทร 1669'**
  String get guideFeverBody;

  /// No description provided for @guideFeverKeywords.
  ///
  /// In th, this message translates to:
  /// **'ไข้, หนาวสั่น, ตัวร้อน, ฉุกเฉิน, หายใจ, เลือดออก'**
  String get guideFeverKeywords;

  /// No description provided for @guideCaregiverTitle.
  ///
  /// In th, this message translates to:
  /// **'ดูแลผู้ดูแล: อย่าลืมดูแลใจตัวเอง'**
  String get guideCaregiverTitle;

  /// No description provided for @guideCaregiverCategory.
  ///
  /// In th, this message translates to:
  /// **'สำหรับผู้ดูแล'**
  String get guideCaregiverCategory;

  /// No description provided for @guideCaregiverBody.
  ///
  /// In th, this message translates to:
  /// **'แบ่งหน้าที่กับคนในครอบครัว พักผ่อนเป็นระยะ และขอความช่วยเหลือจากทีมประคับประคองได้'**
  String get guideCaregiverBody;

  /// No description provided for @guideCaregiverKeywords.
  ///
  /// In th, this message translates to:
  /// **'ผู้ดูแล, เครียด, เหนื่อยใจ, ครอบครัว'**
  String get guideCaregiverKeywords;

  /// No description provided for @guidePalliativeTitle.
  ///
  /// In th, this message translates to:
  /// **'การดูแลแบบประคับประคองคืออะไร'**
  String get guidePalliativeTitle;

  /// No description provided for @guidePalliativeCategory.
  ///
  /// In th, this message translates to:
  /// **'การดูแลประคับประคอง'**
  String get guidePalliativeCategory;

  /// No description provided for @guidePalliativeBody.
  ///
  /// In th, this message translates to:
  /// **'เป็นการดูแลที่มุ่งให้ผู้ป่วยสุขสบาย ลดความทุกข์ทรมาน และเคารพความประสงค์ ทำควบคู่กับการรักษามะเร็งได้ ไม่จำเป็นต้องเป็นระยะสุดท้ายเท่านั้น'**
  String get guidePalliativeBody;

  /// No description provided for @guidePalliativeKeywords.
  ///
  /// In th, this message translates to:
  /// **'ประคับประคอง, palliative, ระยะท้าย, คุณภาพชีวิต'**
  String get guidePalliativeKeywords;

  /// No description provided for @guideLivingWillTitle.
  ///
  /// In th, this message translates to:
  /// **'Living Will กับ พินัยกรรม ต่างกันอย่างไร'**
  String get guideLivingWillTitle;

  /// No description provided for @guideLivingWillCategory.
  ///
  /// In th, this message translates to:
  /// **'ความประสงค์'**
  String get guideLivingWillCategory;

  /// No description provided for @guideLivingWillBody.
  ///
  /// In th, this message translates to:
  /// **'Living Will (หนังสือแสดงเจตนาไม่ประสงค์จะรับบริการสาธารณสุข) เกี่ยวกับการรักษาพยาบาล ส่วนพินัยกรรม (Last Will) เกี่ยวกับทรัพย์สินและมรดก เป็นเอกสารคนละประเภท บันทึกความประสงค์ในแอปนี้ยังไม่ใช่เอกสารทางกฎหมาย'**
  String get guideLivingWillBody;

  /// No description provided for @guideLivingWillKeywords.
  ///
  /// In th, this message translates to:
  /// **'living will, พินัยกรรม, หนังสือแสดงเจตนา, มรดก, มาตรา 12'**
  String get guideLivingWillKeywords;

  /// No description provided for @guideInsuranceFuneralTitle.
  ///
  /// In th, this message translates to:
  /// **'พื้นฐานเรื่องประกันและการเตรียมงานศพ'**
  String get guideInsuranceFuneralTitle;

  /// No description provided for @guideInsuranceFuneralCategory.
  ///
  /// In th, this message translates to:
  /// **'ครอบครัว'**
  String get guideInsuranceFuneralCategory;

  /// No description provided for @guideInsuranceFuneralBody.
  ///
  /// In th, this message translates to:
  /// **'รวบรวมรายชื่อกรมธรรม์และผู้ติดต่อไว้ล่วงหน้า สอบถามเอกสารที่ต้องใช้จากบริษัทประกันโดยตรง ความประสงค์งานศพในแอปเป็นเพียงความต้องการ ไม่ใช่สัญญาหรือการจอง'**
  String get guideInsuranceFuneralBody;

  /// No description provided for @guideInsuranceFuneralKeywords.
  ///
  /// In th, this message translates to:
  /// **'ประกัน, เคลม, งานศพ, ผู้รับผลประโยชน์, ฌาปนกิจ'**
  String get guideInsuranceFuneralKeywords;

  /// No description provided for @nextVisitShort.
  ///
  /// In th, this message translates to:
  /// **'นัดถัดไป'**
  String get nextVisitShort;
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
