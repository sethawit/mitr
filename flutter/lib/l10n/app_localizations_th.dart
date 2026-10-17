// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'มิตร — Oncology Care & Wishes (DEMO)';

  @override
  String get rolePatient => 'ผู้ป่วย';

  @override
  String get roleCaregiver => 'ผู้ดูแล';

  @override
  String get roleClinician => 'พยาบาล/แพทย์';

  @override
  String get roleOrganizer => 'ผู้จัดงานศพ';

  @override
  String get roleAdmin => 'ผู้ดูแลระบบสาธิต';

  @override
  String get scopeCareWishes =>
      'ความประสงค์การดูแล (What matters to me / Living Will)';

  @override
  String get scopeFuneralWishes => 'ความประสงค์งานศพ';

  @override
  String get scopeTreatment => 'ข้อมูลการรักษา';

  @override
  String get scopeSymptoms => 'อาการและการเช็กอิน';

  @override
  String get scopeDocuments => 'เอกสารทั่วไป';

  @override
  String get scopeInsurance => 'ประกัน';

  @override
  String get scopeLastWill => 'พินัยกรรม / มรดก';

  @override
  String get lwNotStarted => 'ยังไม่เริ่ม';

  @override
  String get lwDraft => 'ร่างความประสงค์ไว้แล้ว';

  @override
  String get lwReadyToDiscuss => 'พร้อมปรึกษาแพทย์/ครอบครัว';

  @override
  String get lwFormalRecorded => 'บันทึกข้อมูลเอกสารทางการแล้ว';

  @override
  String get docTypeLivingWill => 'Living Will / หนังสือแสดงเจตนา';

  @override
  String get docTypeLastWill => 'พินัยกรรม (Last Will)';

  @override
  String get docTypeInsurance => 'เอกสารประกัน';

  @override
  String get docTypeIdentity => 'รายการเอกสารประจำตัว';

  @override
  String get docTypeOther => 'อื่น ๆ';

  @override
  String get symFever => 'ไข้ / หนาวสั่น';

  @override
  String get symPain => 'ปวด';

  @override
  String get symNausea => 'คลื่นไส้ / อาเจียน';

  @override
  String get symFatigue => 'อ่อนเพลีย';

  @override
  String get symDiarrhea => 'ท้องเสีย';

  @override
  String get symDyspnea => 'หายใจลำบาก / หอบเหนื่อย';

  @override
  String get symOther => 'อื่น ๆ (เล่าเพิ่มเติม)';

  @override
  String get promptMattersMostQ =>
      'อะไรสำคัญที่สุดสำหรับคุณ? วันที่ดีของคุณเป็นอย่างไร?';

  @override
  String get promptMattersMostHint =>
      'เช่น ได้อยู่บ้านกับหลาน ได้กินข้าวกับครอบครัว';

  @override
  String get promptMattersMostLabel => 'สิ่งที่สำคัญที่สุด';

  @override
  String get promptComfortQ =>
      'ความสบาย ความสัมพันธ์ ความเชื่อ หรือสิ่งที่ให้ความสำคัญมีอะไรบ้าง?';

  @override
  String get promptComfortHint =>
      'เช่น อยากให้พระมาเยี่ยม อยากฟังเพลงที่ชอบ ไม่อยากเจ็บปวด';

  @override
  String get promptComfortLabel => 'ความสบายและความเชื่อ';

  @override
  String get promptWhoQ => 'อยากให้ทีมรักษาและครอบครัวติดต่อหรือปรึกษาใคร?';

  @override
  String get promptWhoHint =>
      'เช่น ลูกชาย (คุณวิทยา) เป็นผู้ตัดสินใจแทนเมื่อฉันพูดไม่ได้';

  @override
  String get promptWhoLabel => 'บุคคลที่อยากให้ติดต่อ/ร่วมตัดสินใจ';

  @override
  String get promptDoctorQ => 'มีคำถามหรือความกังวลที่อยากคุยกับแพทย์ไหม?';

  @override
  String get promptDoctorHint =>
      'เช่น การรักษาต่อไปจะเป็นอย่างไร ถ้าไม่รักษาต่อจะเกิดอะไรขึ้น';

  @override
  String get promptDoctorLabel => 'คำถามที่อยากคุยกับแพทย์';

  @override
  String get promptCannotCommunicateQ =>
      'ถ้าวันหนึ่งคุณสื่อสารไม่ได้ อยากให้บันทึกความประสงค์อะไรไว้?';

  @override
  String get promptCannotCommunicateHint =>
      'เช่น ไม่ต้องการใส่ท่อช่วยหายใจ อยากเสียชีวิตอย่างสงบที่บ้าน';

  @override
  String get promptCannotCommunicateLabel => 'ความประสงค์หากสื่อสารไม่ได้';

  @override
  String get sevMild => 'เล็กน้อย';

  @override
  String get sevModerate => 'ปานกลาง';

  @override
  String get sevSevere => 'รุนแรง';

  @override
  String get trendBetter => 'ดีขึ้น';

  @override
  String get trendSame => 'เท่าเดิม';

  @override
  String get trendWorse => 'แย่ลง';

  @override
  String get srcPatientSelf => 'ผู้ป่วยรายงานเอง';

  @override
  String get srcCaregiverObserved => 'ผู้ดูแลสังเกตเห็น';

  @override
  String get srcCaregiverRelayed => 'ผู้ดูแลรายงานแทนผู้ป่วย';

  @override
  String get checkInComfortable => 'สบายดี';

  @override
  String get checkInSomeSymptoms => 'มีอาการบ้าง';

  @override
  String get checkInNeedHelp => 'ต้องการความช่วยเหลือ';

  @override
  String get txChemotherapy => 'เคมีบำบัด';

  @override
  String get txRadiotherapy => 'รังสีรักษา';

  @override
  String get txTargeted => 'ยามุ่งเป้า';

  @override
  String get txSupportive => 'ยาประคับประคอง';

  @override
  String get txLab => 'ผลแล็บ';

  @override
  String get txAdr => 'อาการไม่พึงประสงค์จากยา';

  @override
  String get txDelay => 'เลื่อน/พักการรักษา';

  @override
  String get txDoseChange => 'ปรับขนาดยา (ประวัติ)';

  @override
  String get txVisit => 'มาโรงพยาบาล';

  @override
  String get txSymptom => 'อาการที่รายงาน';

  @override
  String get txStatusPlanned => 'วางแผน';

  @override
  String get txStatusAdministered => 'ให้แล้ว';

  @override
  String get txStatusDelayed => 'เลื่อน';

  @override
  String get txStatusHeld => 'พัก';

  @override
  String get txStatusCompleted => 'ครบแล้ว';

  @override
  String get txStatusNoted => 'บันทึก';

  @override
  String get alertStatusNew => 'ใหม่';

  @override
  String get alertStatusAcknowledged => 'รับทราบแล้ว';

  @override
  String get alertStatusReviewed => 'ทบทวนแล้ว';

  @override
  String get alertStatusClosed => 'ปิดแล้ว';

  @override
  String get frRequested => 'ส่งคำขอแล้ว';

  @override
  String get frQuoted => 'ได้รับใบเสนอราคา';

  @override
  String get frInterested => 'ครอบครัวสนใจ';

  @override
  String get frDeclined => 'ปฏิเสธ';

  @override
  String get claimNotStarted => 'ยังไม่เริ่ม';

  @override
  String get claimGathering => 'กำลังรวบรวมเอกสาร';

  @override
  String get claimReady => 'พร้อมติดต่อบริษัทประกัน (นอกแอป)';

  @override
  String get dispCremation => 'ฌาปนกิจ (เผา)';

  @override
  String get dispBurial => 'ฝัง';

  @override
  String get dispOther => 'อื่น ๆ';

  @override
  String get fileRefOnly => 'ข้อมูลอ้างอิงเท่านั้น';

  @override
  String get fileMockAttachment => 'ไฟล์จำลอง (DEMO)';

  @override
  String get accessNotShared => 'ยังไม่แบ่งปัน';

  @override
  String get accessShared => 'แบ่งปันแล้ว';

  @override
  String get accessRevoked => 'ถอนสิทธิ์แล้ว';

  @override
  String get monitoringDisclaimer =>
      'แอปนี้ไม่ได้มีเจ้าหน้าที่เฝ้าดูตลอด 24 ชั่วโมง หากฉุกเฉินให้โทร 1669 หรือไปห้องฉุกเฉินที่ใกล้ที่สุด';

  @override
  String get redFlagDyspnea =>
      'หายใจลำบากรุนแรง: โทร 1669 หรือไปห้องฉุกเฉินทันที';

  @override
  String get redFlagFever =>
      'มีไข้ ≥ 38°C ระหว่างได้รับเคมีบำบัด: ติดต่อทีมรักษามะเร็งของคุณทันที';

  @override
  String get redFlagNeedHelp => 'ผู้ป่วยเช็กอินว่า \"ต้องการความช่วยเหลือ\"';

  @override
  String get apiTimeout => 'เซิร์ฟเวอร์ไม่ตอบสนอง (timeout)';

  @override
  String apiUnreachable(String detail) {
    return 'เชื่อมต่อเซิร์ฟเวอร์ไม่ได้: $detail';
  }

  @override
  String get tplWishHeading => 'สิ่งที่ฉันอยากให้คนสำคัญรู้';

  @override
  String tplVisitHeading(String days) {
    return 'ร่างสรุปก่อนพบแพทย์ (TEMPLATE — ไม่ใช่ AI, ต้องตรวจทาน) ช่วง $days วัน';
  }

  @override
  String get tplVisitNoReports => 'ไม่มีรายงานอาการในช่วงนี้';

  @override
  String tplVisitReports(String count) {
    return 'อาการที่รายงาน ($count รายการ):';
  }

  @override
  String get tplVisitNoTreatment => 'ไม่มีข้อมูลการรักษาในช่วงนี้';

  @override
  String get tplVisitTreatment => 'การรักษา:';

  @override
  String tplPlannedGiven(String planned, String given) {
    return 'วางแผน $planned / ให้จริง $given';
  }

  @override
  String get tplVisitNoCheckIns => 'ไม่มีการเช็กอินรายวัน';

  @override
  String get tplVisitNoExam => 'ไม่มีผลตรวจร่างกาย — ระบบไม่สร้างผลตรวจขึ้นเอง';

  @override
  String get tplNoReportsSelected => 'ยังไม่ได้เลือกรายงานอาการ';

  @override
  String get guideFallback =>
      'ยังไม่พบเนื้อหาที่ตรงกับคำถามนี้ในคู่มือ กรุณาสอบถามทีมรักษาของคุณ';

  @override
  String get noteSignedLocked =>
      'บันทึกที่ลงนามแล้วแก้ไขไม่ได้ ให้เพิ่ม addendum แทน';

  @override
  String taskNoteInterested(String organizer) {
    return 'สนใจใบเสนอราคาจาก $organizer';
  }

  @override
  String taskNoteDeclined(String organizer) {
    return 'ปฏิเสธใบเสนอราคาจาก $organizer';
  }

  @override
  String get fdFamily => 'ครอบครัว';

  @override
  String get fdContact => 'ผู้ติดต่อ';

  @override
  String get fdCeremony => 'รูปแบบพิธี';

  @override
  String get fdDisposition => 'การจัดการร่าง';

  @override
  String get fdReligion => 'ศาสนา/วัฒนธรรม';

  @override
  String get fdVenue => 'สถานที่/พื้นที่';

  @override
  String get fdBudget => 'งบประมาณ';

  @override
  String get fdFlowersMusic => 'ดอกไม้/ดนตรี';

  @override
  String get guideNotReady =>
      'ระบบตอบคำถามยังไม่พร้อม กรุณาสอบถามทีมรักษาของคุณ';

  @override
  String get remoteNoUndoDeath =>
      'ยังไม่มี endpoint สำหรับยกเลิกเหตุการณ์จำลองในโหมด remote';

  @override
  String get modeBannerMock => 'ข้อมูลสมมติทั้งหมด • mock (ออฟไลน์)';

  @override
  String get modeBannerRemote => 'ข้อมูลสมมติ • remote (FastAPI ของทีม)';

  @override
  String get chooseRole => 'เลือกบทบาท';

  @override
  String get switchRoleTitle => 'สลับบทบาท';

  @override
  String get switchRoleDisclaimer =>
      'สำหรับสาธิตเท่านั้น ไม่ใช่การยืนยันตัวตน และไม่ใช่สิทธิ์ของเซิร์ฟเวอร์';

  @override
  String get personaPatient =>
      'ผู้ป่วยมะเร็งลำไส้ใหญ่ อายุ 62 ปี — ข้อมูลสมมติ';

  @override
  String get personaCaregiver => 'บุตรชาย / ผู้ดูแลหลัก — ข้อมูลสมมติ';

  @override
  String get personaClinician => 'พยาบาลหน่วยมะเร็งวิทยา — ข้อมูลสมมติ';

  @override
  String get personaOrganizer => 'ผู้จัดงานศพตัวอย่าง — ไม่ใช่บริษัทจริง';

  @override
  String get personaAdmin => 'ควบคุมสถานการณ์จำลองเท่านั้น';

  @override
  String get permissionDeniedGeneric => 'คุณไม่มีสิทธิ์ดูข้อมูลส่วนนี้';

  @override
  String permissionDeniedScope(String scope) {
    return 'ผู้ป่วยยังไม่ได้แบ่งปัน \"$scope\" กับคุณ';
  }

  @override
  String get permissionNotInherited =>
      'สิทธิ์ไม่ได้ถูกส่งต่อโดยอัตโนมัติ ผู้ป่วยต้องเลือกแบ่งปันเอง';

  @override
  String get loadFailed => 'โหลดข้อมูลไม่สำเร็จ';

  @override
  String get retry => 'ลองใหม่';

  @override
  String get switchToMock => 'สลับไปใช้ข้อมูล DEMO (mock)';

  @override
  String noPermission(String scope) {
    return 'ไม่มีสิทธิ์: $scope';
  }

  @override
  String get thisRole => 'บทบาทนี้';

  @override
  String saveFailed(String error) {
    return 'บันทึกไม่สำเร็จ: $error';
  }

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get confirm => 'ยืนยัน';

  @override
  String notConnectedBody(String what) {
    return '$what ยังไม่ได้เชื่อมต่อในต้นแบบนี้ ไม่มีการส่งข้อมูลไปที่ใด';
  }

  @override
  String get understood => 'เข้าใจแล้ว';

  @override
  String daysN(String n) {
    return '$n วัน';
  }

  @override
  String get loading => 'กำลังโหลด';

  @override
  String get navHome => 'หน้าหลัก';

  @override
  String get navWishes => 'ความประสงค์';

  @override
  String get navSymptoms => 'อาการ';

  @override
  String get navTreatment => 'การรักษา';

  @override
  String get navMore => 'เพิ่มเติม';

  @override
  String get navToday => 'วันนี้';

  @override
  String get navReport => 'รายงาน';

  @override
  String get navTasks => 'งาน';

  @override
  String get navGuide => 'คู่มือ';

  @override
  String get navPatients => 'ผู้ป่วย';

  @override
  String get navAlerts => 'การแจ้งเตือน';

  @override
  String get navNotes => 'บันทึกพยาบาล';

  @override
  String get languageLabel => 'ภาษา';

  @override
  String get statusNotStarted => 'ยังไม่เริ่ม';

  @override
  String get statusConfirmed => 'ยืนยันแล้ว';

  @override
  String get statusDraft => 'ฉบับร่าง';

  @override
  String sharedNCategories(String count) {
    return 'แบ่งปัน $count หมวด';
  }

  @override
  String get stepFuneral => 'งานศพ';

  @override
  String get stepSharing => 'การแบ่งปัน';

  @override
  String get wishesStartHere => 'เริ่มที่นี่';

  @override
  String get stepValues => 'สิ่งที่สำคัญกับฉัน';

  @override
  String get wishesValuesBody =>
      'ตอบคำถามสั้น ๆ 5 ข้อด้วยการพิมพ์ แล้วตรวจทานสรุปภาษาง่ายก่อนยืนยัน';

  @override
  String get wishesLivingWillBody =>
      'ความรู้ สถานะ และลิงก์ e-Living Will ทางการ';

  @override
  String get wishesFuneralBody => 'รูปแบบพิธี สถานที่ งบประมาณ ผู้ติดต่อ';

  @override
  String get contactsTitleLong => 'ผู้ติดต่อที่ไว้ใจและการแบ่งปัน';

  @override
  String get contactsSubtitle => 'เลือกว่าใครเห็นหมวดไหน ถอนได้ทุกเมื่อ';

  @override
  String get documentsTitle => 'คลังเอกสาร';

  @override
  String get documentsSubtitle => 'ข้อมูลอ้างอิงเอกสาร ไม่ใช่การอัปโหลดจริง';

  @override
  String get insuranceSubtitle => 'รายการกรมธรรม์และผู้ติดต่อ';

  @override
  String get lastWillSubtitle =>
      'แยกจาก Living Will — ที่เก็บและที่ปรึกษากฎหมาย';

  @override
  String get myWishesTitle => 'ความประสงค์ของฉัน';

  @override
  String get promise => 'แม้วันที่พูดไม่ได้ ความประสงค์ของคุณจะไม่หายไป';

  @override
  String get wishesHubBody =>
      'ทุกส่วนเป็นทางเลือก ทำทีละน้อยได้ การบันทึกนี้คือการเก็บความต้องการ ไม่ได้หมายความว่าคุณกำลังจะจากไป';

  @override
  String get familyRecordsEyebrow => 'เอกสารสำหรับครอบครัว';

  @override
  String get wishSummaryRequired => 'กรุณาสร้างหรือเขียนสรุปก่อนยืนยัน';

  @override
  String get wishConfirmTitle => 'ยืนยันสรุปนี้?';

  @override
  String get wishConfirmBody =>
      'สรุปนี้จะถูกบันทึกเป็นฉบับยืนยัน คุณยังแก้ไขได้ภายหลัง (จะเกิดฉบับใหม่) นี่ไม่ใช่เอกสาร Living Will ทางกฎหมาย';

  @override
  String wishConfirmedVersion(String version) {
    return 'ยืนยันแล้ว — ฉบับที่ $version';
  }

  @override
  String wishCurrentVersion(String version) {
    return 'ฉบับปัจจุบัน: ฉบับที่ $version';
  }

  @override
  String updatedAt(String date) {
    return 'อัปเดต $date';
  }

  @override
  String versionN(String version) {
    return 'ฉบับที่ $version';
  }

  @override
  String questionNofM(String n, String total) {
    return 'คำถามที่ $n จาก $total';
  }

  @override
  String get summaryFromAi => 'ร่างจาก AI (FastAPI) — ต้องตรวจทาน';

  @override
  String get summaryFromTemplate => 'สรุปจากแม่แบบ — ไม่ใช่ AI';

  @override
  String get draftSaved => 'บันทึกฉบับร่างแล้ว';

  @override
  String get versionHistory => 'ประวัติฉบับ';

  @override
  String get back => 'ย้อนกลับ';

  @override
  String get skipQuestion => 'ข้ามข้อนี้';

  @override
  String get next => 'ถัดไป';

  @override
  String get originalAnswers => 'คำตอบเดิมของคุณ (เก็บไว้ตามที่พิมพ์)';

  @override
  String get skipped => '(ข้าม)';

  @override
  String get editAnswers => 'แก้ไขคำตอบ';

  @override
  String get plainSummaryEditable => 'สรุปภาษาง่าย (แก้ไขได้)';

  @override
  String get generateSummary => 'สร้างสรุปจากคำตอบ';

  @override
  String get summary => 'สรุป';

  @override
  String get summaryHint => 'กด \"สร้างสรุป\" หรือพิมพ์เอง';

  @override
  String get summaryDraftNotice =>
      'สรุปเป็นเพียงฉบับร่างจนกว่าคุณจะยืนยัน และไม่ใช่เอกสารทางกฎหมาย';

  @override
  String get saveDraft => 'บันทึกฉบับร่าง';

  @override
  String get approveSummary => 'ฉันอนุมัติสรุปนี้';

  @override
  String openLinkFailed(String url) {
    return 'เปิดลิงก์ไม่สำเร็จ: $url';
  }

  @override
  String get lwDocTitleRequired =>
      'กรุณากรอกชื่อเอกสารทางการก่อนเลือกสถานะ \"บันทึกข้อมูลเอกสารทางการแล้ว\"';

  @override
  String get lwDefaultDocType => 'หนังสือแสดงเจตนา';

  @override
  String get lwSaved => 'บันทึกสถานะ Living Will แล้ว';

  @override
  String get lwExplainer =>
      '• ความประสงค์ล่วงหน้า (advance care preferences): สิ่งที่คุณบันทึกในแอปนี้ ช่วยให้ครอบครัวและทีมรักษาเข้าใจคุณ แต่ยังไม่มีผลทางกฎหมาย\n• Living Will / หนังสือแสดงเจตนาฯ: เอกสารตามกฎหมายที่ทำผ่านช่องทางทางการ แอปนี้ไม่ได้เชื่อมต่อกับระบบนั้น\n• พินัยกรรม (Last Will): เรื่องทรัพย์สินและมรดก เป็นเอกสารคนละประเภท';

  @override
  String get lwOpensInBrowser =>
      '(เปิดในเบราว์เซอร์ — ไม่มีการเชื่อมต่อข้อมูล)';

  @override
  String lastUpdated(String date) {
    return 'อัปเดตล่าสุด $date';
  }

  @override
  String get pickDocDate => 'เลือกวันที่ทำเอกสาร';

  @override
  String dateValue(String date) {
    return 'วันที่: $date';
  }

  @override
  String get lwDifferenceTitle =>
      'ความประสงค์ล่วงหน้า กับ Living Will ทางกฎหมาย ต่างกันอย่างไร';

  @override
  String get lwOpenOfficial => 'เปิดเว็บไซต์ e-Living Will ทางการ';

  @override
  String get myStatus => 'สถานะของฉัน';

  @override
  String get lwFormalRefTitle => 'ข้อมูลอ้างอิงเอกสารทางการ (ถ้ามี)';

  @override
  String get lwFormalRefSubtitle =>
      'บันทึกเฉพาะข้อมูลอ้างอิง — ไม่มีการอัปโหลดไฟล์ในต้นแบบนี้';

  @override
  String get docTitle => 'ชื่อเอกสาร';

  @override
  String get docType => 'ประเภทเอกสาร';

  @override
  String get docTypeHint => 'เช่น หนังสือแสดงเจตนาฯ มาตรา 12';

  @override
  String get docReference => 'เลขอ้างอิง / ที่เก็บเอกสาร';

  @override
  String get docReferenceHint => 'mock://... หรือ \"เก็บที่บ้าน\"';

  @override
  String get save => 'บันทึก';

  @override
  String get funeralConfirmed => 'ยืนยันความประสงค์งานศพแล้ว';

  @override
  String get funeralCeremonyHint => 'เช่น สวดอภิธรรม 3 คืน / พิธีเรียบง่าย';

  @override
  String get funeralBudget => 'ช่วงงบประมาณ';

  @override
  String get funeralBudgetHint => 'เช่น 100,000–200,000 บาท';

  @override
  String get notSpecified => 'ยังไม่ระบุ';

  @override
  String sharedSince(String name, String date) {
    return '$name (ตั้งแต่ $date)';
  }

  @override
  String get funeralNotContract =>
      'นี่คือความต้องการของคุณ ไม่ใช่สัญญาหรือการจองงานศพ ทุกข้อไม่บังคับ';

  @override
  String get funeralReligion => 'ศาสนา / วัฒนธรรม (ไม่บังคับ)';

  @override
  String get funeralVenue => 'สถานที่ / พื้นที่';

  @override
  String get funeralFlowersMusic => 'ดอกไม้ / ดนตรี';

  @override
  String get funeralNotes => 'ความประสงค์ส่วนตัวอื่น ๆ';

  @override
  String get funeralContactPerson => 'ผู้ที่อยากให้เป็นผู้ติดต่อหลัก';

  @override
  String get funeralPreferredOrganizer => 'ผู้จัดงานที่สนใจ (ไม่บังคับ, DEMO)';

  @override
  String get whoCanSee => 'ใครเห็นข้อมูลนี้';

  @override
  String get manageSharing => 'จัดการการแบ่งปัน';

  @override
  String get sharedWithNobody => 'ยังไม่ได้แบ่งปันกับใคร — มีเพียงคุณที่เห็น';

  @override
  String get confirmWishes => 'ยืนยันความประสงค์';

  @override
  String get contactAdded => 'เพิ่มผู้ติดต่อแล้ว — ยังไม่ได้แบ่งปันข้อมูลใด ๆ';

  @override
  String get contactsBanner =>
      'เลือกแบ่งปันทีละหมวด และถอนได้ทุกเมื่อ ผู้ดูแลไม่ได้รับสิทธิ์โดยอัตโนมัติ ในโหมด DEMO การเปลี่ยนแปลงมีผลทันที (ในระบบจริง เซิร์ฟเวอร์ต้องบังคับใช้สิทธิ์เดียวกัน)';

  @override
  String get hasAppAccount => 'มีบัญชีในแอป (DEMO)';

  @override
  String get noAppAccount =>
      'ยังไม่มีบัญชีในแอป — แบ่งปันได้แต่ยังเข้าดูไม่ได้';

  @override
  String get careTeamNote =>
      'ข้อมูลอาการและการรักษาเป็นส่วนหนึ่งของเวชระเบียน ทีมรักษาเห็นอยู่แล้ว';

  @override
  String scopeShared(String scope) {
    return 'แบ่งปัน \"$scope\" แล้ว';
  }

  @override
  String scopeRevoked(String scope) {
    return 'ถอนสิทธิ์ \"$scope\" แล้ว';
  }

  @override
  String allRevoked(String name) {
    return 'ถอนสิทธิ์ทั้งหมดของ $name แล้ว';
  }

  @override
  String get addTrustedContact => 'เพิ่มผู้ติดต่อที่ไว้ใจ (DEMO)';

  @override
  String get nameFictional => 'ชื่อ (สมมติ)';

  @override
  String get relationship => 'ความสัมพันธ์';

  @override
  String get phoneFictional => 'เบอร์ติดต่อ (สมมติ)';

  @override
  String get add => 'เพิ่ม';

  @override
  String get contactsTitle => 'ผู้ติดต่อและการแบ่งปัน';

  @override
  String get addContact => 'เพิ่มผู้ติดต่อ';

  @override
  String get noContacts => 'ยังไม่มีผู้ติดต่อ';

  @override
  String get revokeAll => 'ถอนทั้งหมด';

  @override
  String get confirmedByPatient => 'ยืนยันโดยผู้ป่วยแล้ว';

  @override
  String get aiDraft => 'ร่างจาก AI';

  @override
  String get templateSummary => 'สรุปจากแม่แบบ';

  @override
  String get whatMattersTitle => 'สิ่งที่สำคัญกับฉัน (What matters to me)';

  @override
  String get noConfirmedSummary => 'ยังไม่มีสรุปที่ยืนยันแล้ว';

  @override
  String patientYouCareFor(String name) {
    return 'ผู้ป่วยที่คุณดูแล: $name';
  }

  @override
  String deathBannerSubtitle(String date) {
    return '$date — ดูรายการสิ่งที่ต้องทำสำหรับครอบครัว';
  }

  @override
  String byRole(String role) {
    return 'โดย$role';
  }

  @override
  String doneNofM(String done, String total) {
    return 'เสร็จแล้ว $done จาก $total รายการ';
  }

  @override
  String plannedOn(String date, String relative) {
    return 'วางแผน $date ($relative)';
  }

  @override
  String get deathBannerTitle => 'ได้รับการยืนยันการเสียชีวิต (SIMULATED)';

  @override
  String get latestCheckIns => 'การเช็กอินล่าสุด';

  @override
  String get noCheckIns => 'ยังไม่มีการเช็กอิน';

  @override
  String get symptomWarnings => 'คำเตือนจากอาการ (DEMO)';

  @override
  String get noWarnings7d => 'ไม่มีอาการที่เข้าเงื่อนไขเตือนใน 7 วันที่ผ่านมา';

  @override
  String get homeCareToday => 'งานดูแลที่บ้านวันนี้';

  @override
  String get openList => 'เปิดรายการ';

  @override
  String get upcomingTreatment => 'การรักษาที่จะถึง';

  @override
  String get noPlannedVisits => 'ไม่มีนัดที่วางแผนไว้';

  @override
  String get symptomTimeline7d => 'ไทม์ไลน์อาการ 7 วัน';

  @override
  String get caregiverReportTitle => 'รายงานจากผู้ดูแล';

  @override
  String get caregiverReportBanner =>
      'รายงานของคุณจะถูกบันทึกแยกจากของผู้ป่วย และแสดงชื่อคุณเป็นผู้รายงาน';

  @override
  String get caregiverReportSection => 'รายงานอาการ / สิ่งที่สังเกตเห็น';

  @override
  String get familyChecklistTitle => 'สิ่งที่ครอบครัวต้องทำ';

  @override
  String simulatedAt(String date) {
    return 'เหตุการณ์จำลองเมื่อ $date';
  }

  @override
  String get afterDeathDisclaimer =>
      'รายการช่วยจำเท่านั้น แอปไม่ได้แจ้งหน่วยงานราชการ ไม่กำหนดเส้นตาย และไม่ได้ให้คำแนะนำทางกฎหมาย';

  @override
  String get noAfterDeathTasks =>
      'ยังไม่มีรายการหลังการเสียชีวิต\n(แสดงเมื่อผู้ดูแลระบบสาธิตจำลองเหตุการณ์ และคุณเป็นผู้ได้รับมอบหมาย)';

  @override
  String noteValue(String note) {
    return 'โน้ต: $note';
  }

  @override
  String get noteSaved => 'บันทึกโน้ตแล้ว';

  @override
  String get afterDeathTitle => 'หลังการเสียชีวิต (SIMULATED)';

  @override
  String get sharedWishesTitle => 'ความประสงค์ที่ได้รับแบ่งปัน';

  @override
  String get documentsShort => 'เอกสาร';

  @override
  String get dailyCare => 'งานดูแลประจำวัน';

  @override
  String get noTasks => 'ไม่มีงาน';

  @override
  String get addNote => 'เพิ่มโน้ต';

  @override
  String get chooseOrganizerAndQuote => 'เลือกผู้จัดงานและขอใบเสนอราคา';

  @override
  String get sendQuoteRequestTitle => 'ส่งคำขอใบเสนอราคา?';

  @override
  String sendQuoteRequestBody(String organizer) {
    return 'ผู้จัดงาน \"$organizer\" จะเห็นเฉพาะ: ชื่อครอบครัว ผู้ติดต่อ (คุณ) และความประสงค์งานศพที่ผู้ป่วยแบ่งปัน\nจะไม่เห็นการวินิจฉัย อาการ ยา ประกัน หรือเอกสารส่วนตัว\n\nนี่เป็นการสอบถามราคา ไม่ใช่การจองหรือชำระเงิน (DEMO)';
  }

  @override
  String get sendRequest => 'ส่งคำขอ';

  @override
  String requestSentTo(String organizer) {
    return 'ส่งคำขอถึง $organizer แล้ว';
  }

  @override
  String get markedInterested => 'แจ้งว่าสนใจแล้ว';

  @override
  String get quoteDeclined => 'ปฏิเสธใบเสนอราคาแล้ว';

  @override
  String sentAt(String date) {
    return 'ส่งเมื่อ $date';
  }

  @override
  String sampleQuote(String amount) {
    return 'ใบเสนอราคาตัวอย่าง: $amount';
  }

  @override
  String remarkValue(String note) {
    return 'หมายเหตุ: $note';
  }

  @override
  String receivedAt(String date) {
    return 'ได้รับเมื่อ $date';
  }

  @override
  String get funeralOrganizersTitle => 'ผู้จัดงานศพ (DEMO)';

  @override
  String get organizersFictional =>
      'รายชื่อผู้จัดงานเป็นข้อมูลสมมติ ไม่มีการจองหรือชำระเงินจริง';

  @override
  String get yourRequests => 'คำขอของคุณ';

  @override
  String get noRequests => 'ยังไม่มีคำขอ';

  @override
  String get chooseOrganizer => 'เลือกผู้จัดงาน';

  @override
  String get requestQuote => 'ส่งคำขอใบเสนอราคา';

  @override
  String get waitingForQuote => 'รอผู้จัดงานส่งใบเสนอราคา';

  @override
  String get interested => 'สนใจ';

  @override
  String get decline => 'ปฏิเสธ';

  @override
  String updatedByPatient(String date) {
    return 'อัปเดตโดยผู้ป่วย $date';
  }

  @override
  String get status => 'สถานะ';

  @override
  String get yourAccess => 'สิทธิ์ที่คุณได้รับ';

  @override
  String get nothingShared => 'ผู้ป่วยยังไม่ได้แบ่งปันข้อมูลใดกับคุณ';

  @override
  String get reference => 'อ้างอิง';

  @override
  String get sharedDocuments => 'เอกสารที่แบ่งปัน';

  @override
  String get noFuneralWishes => 'ผู้ป่วยยังไม่ได้บันทึกความประสงค์งานศพ';

  @override
  String get venue => 'สถานที่';

  @override
  String get otherWishes => 'ความประสงค์อื่น';

  @override
  String get mainContact => 'ผู้ติดต่อหลัก';

  @override
  String get patientPreferenceNotContract =>
      'เป็นความต้องการของผู้ป่วย ไม่ใช่สัญญาหรือการจอง';

  @override
  String get requestOrganizerQuote => 'ขอใบเสนอราคาจากผู้จัดงาน';

  @override
  String alertsCount(String count) {
    return 'การแจ้งเตือน $count';
  }

  @override
  String itemsCount(String count) {
    return '$count รายการ';
  }

  @override
  String get rosterTitle => 'รายชื่อผู้ป่วย (DEMO)';

  @override
  String get noPatients => 'ไม่มีผู้ป่วย';

  @override
  String get lastCheckIn => 'เช็กอินล่าสุด';

  @override
  String get symptomReports7d => 'รายงานอาการ 7 วัน';

  @override
  String get lastTreatment => 'การรักษาล่าสุด';

  @override
  String get nextVisit => 'นัดครั้งถัดไป';

  @override
  String ageYears(String age) {
    return 'อายุ $age ปี';
  }

  @override
  String get clinicWishesNote =>
      'แสดงเฉพาะความประสงค์การดูแลที่ผู้ป่วยอนุญาตให้ทีมรักษา ความประสงค์งานศพ ประกัน และเอกสารมรดกถูกซ่อน';

  @override
  String get pendingReview => 'รอทบทวน';

  @override
  String nextFollowUp(String title, String date) {
    return 'ติดตามครั้งถัดไป: $title $date';
  }

  @override
  String get localTemplateDraft => 'ร่างจากแม่แบบในเครื่อง — ไม่ใช่ AI';

  @override
  String missingData(String items) {
    return 'ข้อมูลที่ขาด: $items';
  }

  @override
  String sources(String ids) {
    return 'แหล่งข้อมูล: $ids';
  }

  @override
  String symptomTimelineWithTx(String days) {
    return 'ไทม์ไลน์อาการ $days วัน + การรักษา';
  }

  @override
  String get hideFullTimeline => 'ซ่อนไทม์ไลน์การรักษาเต็ม';

  @override
  String get showFullTimeline => 'แสดงไทม์ไลน์การรักษาเต็ม (วางแผน vs ให้จริง)';

  @override
  String get patientDetail => 'ข้อมูลผู้ป่วย';

  @override
  String get exportSummary => 'ส่งออกสรุป';

  @override
  String get diagnosis => 'การวินิจฉัย';

  @override
  String get regimen => 'สูตรการรักษา';

  @override
  String get patientAlerts => 'การแจ้งเตือนของผู้ป่วยนี้';

  @override
  String get alertInbox => 'กล่องแจ้งเตือน';

  @override
  String get noOpenAlerts => 'ไม่มีการแจ้งเตือนที่เปิดอยู่';

  @override
  String get medLabMonitoring => 'ติดตามยาและผลแล็บ';

  @override
  String get medLabMonitoringSubtitle =>
      'รายการที่ถูกทำเครื่องหมายในอดีต — อ่านอย่างเดียว ไม่สั่งยา';

  @override
  String get visitSummary => 'สรุปก่อนพบแพทย์';

  @override
  String get draftNursingNote => 'ร่างบันทึกพยาบาล';

  @override
  String get alertsDisclaimer =>
      'การแจ้งเตือนเป็นกฎสาธิตอย่างง่าย ไม่ใช่ระบบคัดกรองทางคลินิกที่ผ่านการรับรอง';

  @override
  String get filterOpen => 'ยังไม่ปิด';

  @override
  String get filterAll => 'ทั้งหมด';

  @override
  String statusChangedTo(String status) {
    return 'เปลี่ยนสถานะเป็น \"$status\" แล้ว';
  }

  @override
  String createdAtRule(String date, String rule) {
    return 'สร้าง $date • กฎ $rule';
  }

  @override
  String reportId(String id) {
    return 'รายงาน $id';
  }

  @override
  String ownerId(String id) {
    return 'ผู้รับผิดชอบ $id';
  }

  @override
  String followUpValue(String note) {
    return 'การติดตาม: $note';
  }

  @override
  String get noAlerts => 'ไม่มีการแจ้งเตือน';

  @override
  String get followUp => 'บันทึกการติดตาม';

  @override
  String get followUpHint => 'เช่น โทรสอบถามผู้ป่วยแล้ว นัดมาตรวจเลือดพรุ่งนี้';

  @override
  String get followUpSaved => 'บันทึกการติดตามแล้ว';

  @override
  String get acknowledge => 'รับทราบ';

  @override
  String get close => 'ปิด';

  @override
  String get assignedToYou => 'มอบหมายให้คุณแล้ว';

  @override
  String get takeOwnership => 'รับเป็นผู้รับผิดชอบ';

  @override
  String get viewPatient => 'ดูผู้ป่วย';

  @override
  String draftFromNReports(String count) {
    return 'ร่างบันทึกจาก $count รายงาน';
  }

  @override
  String get signConfirmTitle => 'ลงนามจำลอง (SIMULATED)?';

  @override
  String get signConfirmBody =>
      'การลงนามนี้เป็นการจำลองเท่านั้น ไม่ใช่การรับรองใน EHR และไม่ส่งข้อมูลไป HIS\nหลังลงนามจะแก้ไขไม่ได้ ต้องเพิ่ม addendum แทน';

  @override
  String get signSimulated => 'ลงนามจำลอง';

  @override
  String noteTitle(String id) {
    return 'บันทึก $id';
  }

  @override
  String signedAt(String date) {
    return 'ลงนามจำลองแล้ว $date';
  }

  @override
  String get noteDraftNotice =>
      'ร่างนี้ดึงเฉพาะข้อความที่ผู้ป่วย/ผู้ดูแลรายงาน ระบบไม่สร้างผลตรวจร่างกายหรือการให้ยา กรุณาตรวจทานและกรอกเอง';

  @override
  String get selectReportsForNote => 'เลือกรายงานอาการเพื่อร่างบันทึก (30 วัน)';

  @override
  String get noSymptomReports => 'ไม่มีรายงานอาการ';

  @override
  String get noteDraftCreated => 'สร้างร่างบันทึกแล้ว';

  @override
  String get noNotesForPatient => 'ยังไม่มีบันทึกพยาบาลสำหรับผู้ป่วยนี้';

  @override
  String get signedDone => 'ลงนามจำลองแล้ว';

  @override
  String get objectiveHint => 'กรอกโดยพยาบาล — ระบบไม่สร้างผลตรวจ';

  @override
  String get draftSaved2 => 'บันทึกร่างแล้ว';

  @override
  String get saveDraftShort => 'บันทึกร่าง';

  @override
  String get signSimulatedButton => 'ลงนาม (จำลอง)';

  @override
  String get addAddendum => 'เพิ่ม addendum';

  @override
  String get addendumAdded => 'เพิ่ม addendum แล้ว';

  @override
  String get saveAddendum => 'บันทึก addendum';

  @override
  String get insProviderFictional => 'บริษัทประกัน (สมมติ)';

  @override
  String get insNickname => 'ชื่อเรียกกรมธรรม์';

  @override
  String get insNumberFictional => 'เลขกรมธรรม์ (สมมติ)';

  @override
  String get insAgentContact => 'ตัวแทน / ผู้ติดต่อ';

  @override
  String get insuranceBanner =>
      'รายการนี้ช่วยให้ครอบครัวรู้ว่ามีกรมธรรม์อะไรบ้าง แอปไม่ได้เชื่อมต่อบริษัทประกัน ไม่คำนวณสินไหม และไม่ยื่นเคลมแทน';

  @override
  String get addPolicyDemo => 'เพิ่มกรมธรรม์ (DEMO)';

  @override
  String get policyAdded => 'เพิ่มกรมธรรม์แล้ว';

  @override
  String get addPolicy => 'เพิ่มกรมธรรม์';

  @override
  String get noPolicies => 'ยังไม่มีกรมธรรม์';

  @override
  String get company => 'บริษัท';

  @override
  String get policyNumber => 'เลขกรมธรรม์';

  @override
  String get insBeneficiary => 'ผู้รับผลประโยชน์';

  @override
  String get claimStatusField => 'สถานะเอกสารเคลม (ติดตามเอง)';

  @override
  String get statusUpdated => 'อัปเดตสถานะแล้ว';

  @override
  String get documentsPatientBanner =>
      'บันทึกเฉพาะข้อมูลอ้างอิง (metadata) การอัปโหลดไฟล์จริงต้องรอระบบหลังบ้าน กรุณาอย่าใส่เอกสารจริงในต้นแบบนี้';

  @override
  String get documentsSharedBanner =>
      'แสดงเฉพาะเอกสารในหมวดที่ผู้ป่วยแบ่งปันกับคุณ';

  @override
  String fileStatusValue(String status) {
    return 'สถานะไฟล์: $status';
  }

  @override
  String accessCategoryValue(String scope) {
    return 'หมวดสิทธิ์: $scope';
  }

  @override
  String referenceValue(String ref) {
    return 'อ้างอิง: $ref';
  }

  @override
  String contactValue(String contact) {
    return 'ผู้ติดต่อ: $contact';
  }

  @override
  String whoCanSeeCategory(String scope) {
    return 'ผู้ที่เห็นได้: ผู้ที่คุณแบ่งปันหมวด \"$scope\"';
  }

  @override
  String get addDocument => 'เพิ่มข้อมูลเอกสาร';

  @override
  String get noAccessibleDocuments => 'ยังไม่มีเอกสารที่คุณเข้าถึงได้';

  @override
  String get addDocumentDemo => 'เพิ่มข้อมูลเอกสาร (DEMO)';

  @override
  String get type => 'ประเภท';

  @override
  String get referenceLocation => 'อ้างอิง / ที่เก็บ';

  @override
  String get referenceLocationHint => 'เช่น เก็บที่สำนักงานทนาย (DEMO)';

  @override
  String get relatedContactOptional => 'ผู้ติดต่อที่เกี่ยวข้อง (ไม่บังคับ)';

  @override
  String get remark => 'หมายเหตุ';

  @override
  String get saveReference => 'บันทึกข้อมูลอ้างอิง';

  @override
  String get referenceSaved => 'บันทึกข้อมูลอ้างอิงแล้ว (ไม่มีการอัปโหลดไฟล์)';

  @override
  String get lastWillBanner =>
      'พินัยกรรม (Last Will) เกี่ยวกับทรัพย์สินและมรดก แยกจาก Living Will ซึ่งเกี่ยวกับการรักษาพยาบาล\nแอปนี้บันทึกเฉพาะ \"มีพินัยกรรมหรือไม่ เก็บที่ไหน และติดต่อใคร\" ไม่ร่างพินัยกรรมให้ และไม่ใช่คำแนะนำทางกฎหมาย';

  @override
  String get addReference => 'เพิ่มข้อมูลอ้างอิง';

  @override
  String get noLastWill =>
      'ยังไม่มีข้อมูลพินัยกรรม\nกด \"เพิ่มข้อมูลอ้างอิง\" เพื่อบันทึกที่เก็บและที่ปรึกษากฎหมาย';

  @override
  String get storedAtReference => 'ที่เก็บ / อ้างอิง';

  @override
  String get legalAdvisor => 'ที่ปรึกษากฎหมาย';

  @override
  String get updated => 'อัปเดต';

  @override
  String requestWithheld(String id) {
    return 'คำขอ $id (รายละเอียดถูกถอนสิทธิ์)';
  }

  @override
  String get quoteRequests => 'คำขอใบเสนอราคา';

  @override
  String get organizerBanner =>
      'คุณเห็นเฉพาะรายละเอียดงานศพขั้นต่ำที่ครอบครัวอนุญาต ไม่มีข้อมูลทางการแพทย์ ประกัน หรือเอกสารส่วนตัว';

  @override
  String get partnerFeeNote =>
      'Partner referral fee (future): สมมติฐานทางธุรกิจในอนาคตเท่านั้น ไม่มีการเรียกเก็บเงินในต้นแบบนี้';

  @override
  String get sendSampleQuote => 'ส่งใบเสนอราคาตัวอย่าง';

  @override
  String get editQuote => 'แก้ไขใบเสนอราคา';

  @override
  String lastSent(String date) {
    return 'ส่งล่าสุด $date';
  }

  @override
  String get sendQuote => 'ส่งใบเสนอราคา';

  @override
  String get updateQuote => 'อัปเดตใบเสนอราคา';

  @override
  String get sampleQuoteSent => 'ส่งใบเสนอราคาตัวอย่างแล้ว';

  @override
  String get requestDetail => 'รายละเอียดคำขอ';

  @override
  String get requestNotFound => 'ไม่พบคำขอนี้';

  @override
  String get familySharedMinimal => 'ข้อมูลที่ครอบครัวแบ่งปัน (ขั้นต่ำ)';

  @override
  String get detailsWithdrawn =>
      'ผู้ป่วย/ครอบครัวถอนสิทธิ์การแบ่งปันความประสงค์งานศพแล้ว รายละเอียดจึงถูกซ่อน';

  @override
  String get estimatedTotal => 'ราคารวมโดยประมาณ (บาท)';

  @override
  String get enterAmount => 'กรุณากรอกจำนวนเงิน';

  @override
  String get items => 'รายการ';

  @override
  String get itemsHint => 'เช่น สวดอภิธรรม 3 คืน, ดอกไม้, รถ';

  @override
  String get enterItems => 'กรุณากรอกรายการ';

  @override
  String get quoteNotContract =>
      'ใบเสนอราคาเป็นตัวอย่าง ไม่ใช่สัญญา ไม่มีการชำระเงิน';

  @override
  String get requestDeclined => 'ปฏิเสธคำขอแล้ว';

  @override
  String get cannotTakeJob => 'ไม่สามารถรับงานได้';

  @override
  String get adminBanner =>
      'หน้านี้ใช้ควบคุมสถานการณ์จำลองระหว่างการนำเสนอเท่านั้น ไม่ใช่ฟีเจอร์ทางคลินิก ไม่มีการแจ้งหน่วยงานราชการ หรือยืนยันทางการแพทย์จริง';

  @override
  String adminPatientNominee(String patient, String nominee) {
    return 'ผู้ป่วย: $patient • ผู้ได้รับมอบหมาย: $nominee';
  }

  @override
  String get adminNoEvent => 'สถานะ: ยังไม่มีเหตุการณ์';

  @override
  String adminSimulatedAt(String date) {
    return 'สถานะ: จำลองเมื่อ $date';
  }

  @override
  String simulateDeathBody(String time) {
    return 'จำลองว่าระบบได้รับการยืนยันการเสียชีวิตของผู้ป่วยสมมติ\n• ไม่ใช่การแจ้งจากผู้ดูแล ไม่ใช่การส่งข้อมูลถึงรัฐ ไม่ใช่การยืนยันทางการแพทย์\n• ผู้ดูแลที่ได้รับมอบหมายจะเห็นรายการสิ่งที่ต้องทำ\nเวลา: $time';
  }

  @override
  String get simulateEvent => 'จำลองเหตุการณ์';

  @override
  String get eventSimulated =>
      'จำลองเหตุการณ์แล้ว — สลับไปบทบาทผู้ดูแลเพื่อดูรายการ';

  @override
  String get notSet => 'ไม่ได้ตั้ง';

  @override
  String get isSet => 'ตั้งแล้ว';

  @override
  String get resetBody =>
      'ข้อมูลสมมติทั้งหมดจะกลับเป็นค่าเริ่มต้น (การแก้ไขทั้งหมดจะหายไป)';

  @override
  String get reset => 'รีเซ็ต';

  @override
  String get adminTitle => 'Demo Admin (สาธิตเท่านั้น)';

  @override
  String get deathEventTitle => 'เหตุการณ์ยืนยันการเสียชีวิต (SIMULATED)';

  @override
  String get eventCleared => 'ยกเลิกเหตุการณ์จำลองแล้ว';

  @override
  String get clearEvent => 'ยกเลิกเหตุการณ์จำลอง';

  @override
  String get apiConnection => 'การเชื่อมต่อ API';

  @override
  String get mode => 'โหมด';

  @override
  String get modesNotMixed =>
      'ข้อมูลจากสองโหมดไม่ถูกผสมกัน การสลับจะโหลดข้อมูลใหม่ทั้งหมด';

  @override
  String get resetDemo => 'รีเซ็ตข้อมูลสาธิต';

  @override
  String get resetDemoQ => 'รีเซ็ตข้อมูลสาธิต?';

  @override
  String get demoReset => 'รีเซ็ตข้อมูลแล้ว';

  @override
  String get needHelpBody =>
      'ระบบสร้างการแจ้งเตือนสาธิต (DEMO) ให้ทีมพยาบาลเห็นในแอปแล้ว แต่ยังไม่มีใครตรวจดูจนกว่าพยาบาลจะกดรับทราบ';

  @override
  String get saving => 'กำลังบันทึก…';

  @override
  String get saveCheckIn => 'บันทึกเช็กอิน';

  @override
  String get checkInSaved => 'บันทึกการเช็กอินแล้ว';

  @override
  String get checkInToday => 'เช็กอินวันนี้';

  @override
  String get extraNoteOptional => 'บันทึกเพิ่มเติม (ไม่บังคับ)';

  @override
  String get chooseSymptom => 'กรุณาเลือกอาการ';

  @override
  String get redFlagAlertCreated =>
      'ระบบสร้างการแจ้งเตือนสาธิตในแอปแล้ว ยังไม่มีพยาบาลตรวจดูจนกว่าจะกดรับทราบ และไม่มีการโทรแจ้งฉุกเฉินใด ๆ';

  @override
  String reporterValue(String name) {
    return 'ผู้รายงาน: $name';
  }

  @override
  String occurredAt(String date) {
    return 'เกิดอาการเมื่อ: $date';
  }

  @override
  String get submitSymptom => 'ส่งรายงานอาการ';

  @override
  String get symptomSaved => 'บันทึกรายงานอาการแล้ว';

  @override
  String get urgentAdvice => 'คำแนะนำเร่งด่วน (DEMO)';

  @override
  String get iObserved => 'ฉันสังเกตเห็นเอง';

  @override
  String get patientToldMe => 'ผู้ป่วยเล่าให้ฟัง';

  @override
  String get measuredTemp => 'อุณหภูมิที่วัดได้ (°C)';

  @override
  String get tempRange => 'กรุณากรอกตัวเลข 30–45';

  @override
  String get describeSymptom => 'เล่าอาการด้วยคำของคุณ';

  @override
  String get otherSymptomHint =>
      'เช่น แผลในปาก กลืนลำบาก ผื่น ชาปลายมือ เลือดออก ปัสสาวะ อารมณ์ ความจำ';

  @override
  String get symptomHint => 'เกิดอะไรขึ้น เป็นมากแค่ไหน';

  @override
  String get describeShort => 'กรุณาเล่าอาการสั้น ๆ';

  @override
  String get severity => 'ความรุนแรง';

  @override
  String get trend => 'แนวโน้ม';

  @override
  String get moreDetailsOptional => 'รายละเอียดเพิ่มเติม (ไม่บังคับ)';

  @override
  String get frequency => 'ความถี่';

  @override
  String get frequencyHint => 'เช่น วันละ 3 ครั้ง';

  @override
  String get dailyImpact => 'ผลต่อกิจวัตรประจำวัน';

  @override
  String get actionsTaken => 'ทำอะไรไปแล้วบ้าง';

  @override
  String get actionsHint => 'เช่น กินยาแก้ปวด';

  @override
  String get outcome => 'ผลหลังทำ';

  @override
  String get wantCallback => 'ต้องการให้ทีมรักษาติดต่อกลับ';

  @override
  String givenOn(String date) {
    return 'ให้จริง $date';
  }

  @override
  String plannedDate(String date) {
    return 'วางแผน $date';
  }

  @override
  String severityValue(String value) {
    return 'ความรุนแรง: $value';
  }

  @override
  String trendValue(String value) {
    return 'แนวโน้ม: $value';
  }

  @override
  String temperatureValue(String temp) {
    return 'อุณหภูมิ $temp°C';
  }

  @override
  String get nothingInRange => 'ไม่มีรายการในช่วงเวลานี้';

  @override
  String symptomTimelineCount(String count) {
    return 'ไทม์ไลน์อาการ ($count รายการ)';
  }

  @override
  String get mySymptoms => 'อาการของฉัน';

  @override
  String get reportSymptom => 'รายงานอาการ';

  @override
  String get chemoDatesShown => 'วันที่ให้ยาเคมีบำบัดแสดงไว้เพื่อเทียบ';

  @override
  String get reportSymptomText => 'รายงานอาการ (พิมพ์ข้อความ)';

  @override
  String get labs => 'ผลแล็บ';

  @override
  String referenceRange(String range) {
    return 'ช่วงอ้างอิง $range';
  }

  @override
  String get low => 'ต่ำ';

  @override
  String get high => 'สูง';

  @override
  String symptomValue(String symptom) {
    return 'อาการ: $symptom';
  }

  @override
  String get diffFromPlan => 'ต่างจากแผน';

  @override
  String get stage => 'ระยะ';

  @override
  String get unknown => 'ไม่ทราบ';

  @override
  String get treatmentType => 'ประเภทการรักษา';

  @override
  String get exportHeading =>
      'สรุปการรักษาและอาการ — ข้อมูลสมมติ (DEMO) ห้ามใช้ทางการแพทย์';

  @override
  String generatedAt(String date) {
    return 'สร้างเมื่อ $date';
  }

  @override
  String exportPatient(String name, String hn) {
    return 'ผู้ป่วย: $name ($hn)';
  }

  @override
  String exportDiagnosis(String value) {
    return 'การวินิจฉัย: $value';
  }

  @override
  String exportRegimen(String value) {
    return 'สูตรการรักษา: $value';
  }

  @override
  String get exportTimeline => 'ไทม์ไลน์การรักษา:';

  @override
  String get exportSymptoms90 => 'อาการ 90 วันล่าสุด:';

  @override
  String get nothingForFilter => 'ไม่มีรายการในตัวกรองนี้';

  @override
  String get cycle => 'รอบที่';

  @override
  String get plannedDateLabel => 'วันที่วางแผน';

  @override
  String get givenDateLabel => 'วันที่ให้จริง';

  @override
  String get dose => 'ขนาดยา';

  @override
  String get details => 'รายละเอียด';

  @override
  String get nearbyLabs => 'ผลแล็บใกล้เคียง (±7 วัน)';

  @override
  String get nearbySymptoms => 'อาการที่รายงานใกล้เคียง (±7 วัน)';

  @override
  String get readOnlyNoDose =>
      'ข้อมูลอ่านอย่างเดียว แอปไม่คำนวณขนาดยาหรืออนุมัติการรักษา';

  @override
  String get treatmentOverview => 'ภาพรวมการรักษา';

  @override
  String get regimenCycle => 'สูตร / รอบปัจจุบัน';

  @override
  String get lastGiven => 'ให้ล่าสุด';

  @override
  String get nextPlanned => 'ครั้งถัดไป (วางแผน)';

  @override
  String get ancTrend => 'แนวโน้ม ANC (Mock FHIR)';

  @override
  String get exportTitle => 'ส่งออกสรุป (ข้อความ)';

  @override
  String get copiedSummary => 'คัดลอกสรุปแล้ว — นำไปวางเพื่อแชร์ได้';

  @override
  String get copyToShare => 'คัดลอกเพื่อแชร์';

  @override
  String get myTreatment => 'การรักษาของฉัน';

  @override
  String get exportShare => 'ส่งออก / แชร์';

  @override
  String get treatmentBanner =>
      'ข้อมูลการรักษาแสดงแบบอ่านอย่างเดียว ป้าย \"Mock FHIR\" หมายถึงข้อมูลจำลองจากระบบโรงพยาบาล';

  @override
  String get onb1Eyebrow => 'สิ่งที่แอปช่วยได้';

  @override
  String get onb1Title => 'แม้วันที่พูดไม่ได้\nความประสงค์ของคุณจะไม่หายไป';

  @override
  String get onb1Body =>
      'บันทึกสิ่งที่สำคัญกับคุณ ให้ครอบครัวและทีมรักษาเข้าใจ — ทำเมื่อพร้อม แก้ไขได้เสมอ';

  @override
  String get onb1Point1 => 'สิ่งที่สำคัญกับฉัน และ Living Will';

  @override
  String get onb1Point2 => 'ความประสงค์งานศพ';

  @override
  String get onb1Point3 => 'รายงานอาการ และไทม์ไลน์การรักษา';

  @override
  String get onb2Eyebrow => 'คำแนะนำ ไม่ใช่ห้องฉุกเฉิน';

  @override
  String get onb2Title => 'ข้อมูลในแอปคือความรู้\nไม่ใช่การวินิจฉัย';

  @override
  String get onb2Point1 => 'ฉุกเฉินโทร 1669';

  @override
  String get onb2Point2 => 'ไข้ ≥ 38°C ระหว่างเคมีบำบัด: ติดต่อทีมรักษาทันที';

  @override
  String get onb3Eyebrow => 'ความเป็นส่วนตัว';

  @override
  String get onb3Title => 'คุณเลือกเองว่า\nใครเห็นอะไร';

  @override
  String get onb3Body =>
      'แบ่งปันทีละหมวด ถอนสิทธิ์ได้ทุกเมื่อ ผู้ดูแลไม่ได้รับสิทธิ์โดยอัตโนมัติ';

  @override
  String get onb3Point1 => 'ต้นแบบนี้ใช้ข้อมูลสมมติ (DEMO) เท่านั้น';

  @override
  String get onb3Point2 => 'กรุณาอย่ากรอกข้อมูลสุขภาพหรือเอกสารจริง';

  @override
  String get getStarted => 'เริ่มใช้งาน';

  @override
  String get previewReady => 'พร้อมปรึกษาแพทย์';

  @override
  String get previewSharedWithSon => 'แบ่งปันกับลูกชาย';

  @override
  String get previewTwoCategories => '2 หมวด';

  @override
  String get skip => 'ข้าม';

  @override
  String get previewEyebrow => 'ตัวอย่าง (DEMO)';

  @override
  String get demoOnly => 'สาธิตเท่านั้น';

  @override
  String get chooseDemoRole => 'เลือกบทบาทสาธิต (DEMO)';

  @override
  String get roleSelectBody =>
      'ทุกคนในรายการเป็นบุคคลสมมติ การเลือกบทบาทไม่ใช่การยืนยันตัวตน';

  @override
  String greeting(String name) {
    return 'สวัสดีค่ะ $name';
  }

  @override
  String get latestStatus => 'สถานะล่าสุด';

  @override
  String get nextAppointments => 'นัดและการรักษาครั้งถัดไป';

  @override
  String get seeAll => 'ดูทั้งหมด';

  @override
  String get careGuideTitle => 'คู่มือดูแลตัวเอง';

  @override
  String get heroEyebrow => 'My Wishes · ความประสงค์ของฉัน';

  @override
  String get heroBody => 'บันทึกเมื่อพร้อม ไม่บังคับ แก้ไขได้เสมอ';

  @override
  String get openMyWishes => 'เปิดความประสงค์ของฉัน';

  @override
  String get consentPrivacy => 'ความยินยอมและความเป็นส่วนตัว';

  @override
  String get consentBody =>
      '• ข้อมูลทั้งหมดในต้นแบบนี้เป็นข้อมูลสมมติ\n• คุณเลือกแบ่งปันทีละหมวดได้ในหน้า \"ผู้ติดต่อและการแบ่งปัน\"\n• ข้อมูลในโหมด DEMO เก็บในเครื่องนี้ (ไม่เข้ารหัส) ห้ามใส่ข้อมูลจริง';

  @override
  String get languageBody =>
      'เลือกภาษาที่ใช้แสดงในแอป ชื่อบุคคลจะแสดงเป็นภาษาไทยเสมอ';

  @override
  String get careGuideSubtitle => 'บทความ ค้นหา และถามคำถาม';

  @override
  String get questionsForTeam => 'คำถามที่อยากถามทีมรักษา';

  @override
  String get questionsHowTo =>
      'พิมพ์คำถามลงในบันทึกการเช็กอิน (ลงท้ายด้วย ?) แล้วจะแสดงที่นี่เพื่อนำไปถามในวันนัด';

  @override
  String get profileDemo => 'โปรไฟล์ (DEMO)';

  @override
  String get name => 'ชื่อ';

  @override
  String get age => 'อายุ';

  @override
  String get replayOnboarding => 'ดูคำแนะนำการใช้งานอีกครั้ง';

  @override
  String get educationNotice =>
      'เนื้อหาเพื่อการศึกษา ไม่ใช่คำแนะนำทางการแพทย์เฉพาะบุคคล';

  @override
  String get searching => 'กำลังค้นหา…';

  @override
  String get ask => 'ถาม';

  @override
  String get noMatchingSource => 'ไม่มีแหล่งอ้างอิงที่ตรงกัน';

  @override
  String sourceArticle(String title) {
    return 'แหล่งที่มา: บทความ \"$title\" ในคู่มือนี้';
  }

  @override
  String sourceValue(String source) {
    return 'แหล่งที่มา: $source';
  }

  @override
  String get askTyped => 'ถามคำถาม (พิมพ์)';

  @override
  String get askHint => 'เช่น มีไข้ต้องทำอย่างไร';

  @override
  String get searchArticles => 'ค้นหาบทความ';

  @override
  String get noArticles => 'ไม่พบบทความ';

  @override
  String get familyContacts => 'ผู้ติดต่อในครอบครัว';

  @override
  String get guideSource =>
      'เนื้อหาตัวอย่างเพื่อการสาธิต (DEMO) — ยังไม่ผ่านการตรวจทานโดยทีมแพทย์ ห้ามใช้แทนคำแนะนำเฉพาะบุคคล';

  @override
  String get guideAfterChemoTitle => 'การดูแลตัวเองหลังได้รับเคมีบำบัด';

  @override
  String get guideAfterChemoCategory => 'หลังการรักษา';

  @override
  String get guideAfterChemoBody =>
      'พักผ่อนให้เพียงพอ ล้างมือบ่อย ๆ หลีกเลี่ยงคนที่ป่วยเป็นหวัด จดบันทึกอาการทุกวัน และนำบันทึกไปคุยกับทีมรักษาในวันนัด';

  @override
  String get guideAfterChemoKeywords =>
      'เคมี, หลังให้ยา, คีโม, ดูแลตัวเอง, chemo';

  @override
  String get guideHydrationTitle => 'การดื่มน้ำให้เพียงพอ';

  @override
  String get guideHydrationCategory => 'การกินอยู่';

  @override
  String get guideHydrationBody =>
      'จิบน้ำบ่อย ๆ ตลอดวัน สังเกตสีปัสสาวะ หากท้องเสียหรืออาเจียนมากจนดื่มน้ำไม่ได้ ให้ติดต่อทีมรักษา';

  @override
  String get guideHydrationKeywords =>
      'น้ำ, ดื่มน้ำ, ขาดน้ำ, ท้องเสีย, ปัสสาวะ';

  @override
  String get guideMouthTitle => 'การดูแลช่องปาก';

  @override
  String get guideMouthCategory => 'การดูแลร่างกาย';

  @override
  String get guideMouthBody =>
      'ใช้แปรงขนนุ่ม บ้วนปากด้วยน้ำเกลืออ่อน ๆ หลังอาหาร หลีกเลี่ยงอาหารเผ็ดจัดหรือร้อนจัด หากเจ็บจนกินไม่ได้ให้แจ้งทีมรักษา';

  @override
  String get guideMouthKeywords => 'ปาก, แผลในปาก, ช่องปาก, กลืน, ฟัน';

  @override
  String get guideFatigueTitle => 'รับมือกับความอ่อนเพลีย';

  @override
  String get guideFatigueCategory => 'อาการ';

  @override
  String get guideFatigueBody =>
      'แบ่งกิจกรรมเป็นช่วงสั้น ๆ พักระหว่างวัน ขยับร่างกายเบา ๆ ตามที่ทำได้ และให้ครอบครัวช่วยงานบ้านที่หนัก';

  @override
  String get guideFatigueKeywords => 'เพลีย, เหนื่อย, อ่อนเพลีย, ไม่มีแรง, นอน';

  @override
  String get guideFeverTitle => 'ไข้และอาการที่ต้องรีบติดต่อทีมรักษา';

  @override
  String get guideFeverCategory => 'อาการเร่งด่วน';

  @override
  String get guideFeverBody =>
      'หากมีไข้ตั้งแต่ 38°C ขึ้นไประหว่างได้รับเคมีบำบัด ให้ติดต่อทีมรักษาทันที หากหายใจลำบากรุนแรง เจ็บหน้าอก หรือหมดสติ ให้โทร 1669';

  @override
  String get guideFeverKeywords =>
      'ไข้, หนาวสั่น, ตัวร้อน, ฉุกเฉิน, หายใจ, เลือดออก';

  @override
  String get guideCaregiverTitle => 'ดูแลผู้ดูแล: อย่าลืมดูแลใจตัวเอง';

  @override
  String get guideCaregiverCategory => 'สำหรับผู้ดูแล';

  @override
  String get guideCaregiverBody =>
      'แบ่งหน้าที่กับคนในครอบครัว พักผ่อนเป็นระยะ และขอความช่วยเหลือจากทีมประคับประคองได้';

  @override
  String get guideCaregiverKeywords => 'ผู้ดูแล, เครียด, เหนื่อยใจ, ครอบครัว';

  @override
  String get guidePalliativeTitle => 'การดูแลแบบประคับประคองคืออะไร';

  @override
  String get guidePalliativeCategory => 'การดูแลประคับประคอง';

  @override
  String get guidePalliativeBody =>
      'เป็นการดูแลที่มุ่งให้ผู้ป่วยสุขสบาย ลดความทุกข์ทรมาน และเคารพความประสงค์ ทำควบคู่กับการรักษามะเร็งได้ ไม่จำเป็นต้องเป็นระยะสุดท้ายเท่านั้น';

  @override
  String get guidePalliativeKeywords =>
      'ประคับประคอง, palliative, ระยะท้าย, คุณภาพชีวิต';

  @override
  String get guideLivingWillTitle => 'Living Will กับ พินัยกรรม ต่างกันอย่างไร';

  @override
  String get guideLivingWillCategory => 'ความประสงค์';

  @override
  String get guideLivingWillBody =>
      'Living Will (หนังสือแสดงเจตนาไม่ประสงค์จะรับบริการสาธารณสุข) เกี่ยวกับการรักษาพยาบาล ส่วนพินัยกรรม (Last Will) เกี่ยวกับทรัพย์สินและมรดก เป็นเอกสารคนละประเภท บันทึกความประสงค์ในแอปนี้ยังไม่ใช่เอกสารทางกฎหมาย';

  @override
  String get guideLivingWillKeywords =>
      'living will, พินัยกรรม, หนังสือแสดงเจตนา, มรดก, มาตรา 12';

  @override
  String get guideInsuranceFuneralTitle =>
      'พื้นฐานเรื่องประกันและการเตรียมงานศพ';

  @override
  String get guideInsuranceFuneralCategory => 'ครอบครัว';

  @override
  String get guideInsuranceFuneralBody =>
      'รวบรวมรายชื่อกรมธรรม์และผู้ติดต่อไว้ล่วงหน้า สอบถามเอกสารที่ต้องใช้จากบริษัทประกันโดยตรง ความประสงค์งานศพในแอปเป็นเพียงความต้องการ ไม่ใช่สัญญาหรือการจอง';

  @override
  String get guideInsuranceFuneralKeywords =>
      'ประกัน, เคลม, งานศพ, ผู้รับผลประโยชน์, ฌาปนกิจ';

  @override
  String get nextVisitShort => 'นัดถัดไป';
}
