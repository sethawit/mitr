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
  String get roleOrganizer => 'ผู้จัดงานศพ';

  @override
  String get roleAdmin => 'ผู้ดูแลระบบสาธิต';

  @override
  String get scopeCareWishes =>
      'ความประสงค์การดูแล (What matters to me / Living Will)';

  @override
  String get scopeFuneralWishes => 'ความประสงค์งานศพ';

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
  String get apiTimeout => 'เซิร์ฟเวอร์ไม่ตอบสนอง (timeout)';

  @override
  String apiUnreachable(String detail) {
    return 'เชื่อมต่อเซิร์ฟเวอร์ไม่ได้: $detail';
  }

  @override
  String get tplWishHeading => 'สิ่งที่ฉันอยากให้คนสำคัญรู้';

  @override
  String get guideFallback =>
      'ยังไม่พบเนื้อหาที่ตรงกับคำถามนี้ในคู่มือ กรุณาสอบถามทีมรักษาของคุณ';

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
  String get personaPatient => 'ผู้ใช้หลัก อายุ 62 ปี — ข้อมูลสมมติ';

  @override
  String get personaCaregiver => 'บุตรชาย / ผู้ดูแลหลัก — ข้อมูลสมมติ';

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
  String get loading => 'กำลังโหลด';

  @override
  String get navHome => 'หน้าหลัก';

  @override
  String get navWishes => 'ความประสงค์';

  @override
  String get navMore => 'เพิ่มเติม';

  @override
  String get navToday => 'วันนี้';

  @override
  String get navTasks => 'งาน';

  @override
  String get navGuide => 'คู่มือ';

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
  String doneNofM(String done, String total) {
    return 'เสร็จแล้ว $done จาก $total รายการ';
  }

  @override
  String get deathBannerTitle => 'ได้รับการยืนยันการเสียชีวิต (SIMULATED)';

  @override
  String get openList => 'เปิดรายการ';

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
  String get filterAll => 'ทั้งหมด';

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
  String get onb1Point3 => 'สิ่งที่ควรเตรียมไว้ให้ครอบครัว';

  @override
  String get onb2Eyebrow => 'เตรียมตัวล่วงหน้า';

  @override
  String get onb2Title =>
      'คำถามที่ปรับตามคำตอบของคุณ\nแล้วสรุปเป็นสิ่งที่ควรเตรียม';

  @override
  String get onb2Point1 => 'เอกสาร ประกัน พินัยกรรม และงานศพ';

  @override
  String get onb2Point2 => 'คนที่ต้องพึ่งพาคุณ และข้อความถึงคนที่คุณรัก';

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
  String get onb3Point2 => 'กรุณาอย่าใส่ข้อมูลหรือเอกสารจริง';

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
  String get navPrepare => 'เตรียมตัว';

  @override
  String get prepTitle => 'เตรียมไว้ให้คนที่คุณรัก';

  @override
  String get prepIntro =>
      'ตอบคำถามทีละข้อ แล้วแอปจะสรุปว่าควรเตรียมอะไรไว้ หากวันหนึ่งคุณไม่ได้อยู่แล้ว คำตอบถูกบันทึกทุกข้อ กลับมาทำต่อได้เสมอ';

  @override
  String prepAnswered(String count) {
    return 'ตอบแล้ว $count ข้อ';
  }

  @override
  String get prepBack => 'ย้อนกลับ';

  @override
  String get prepNext => 'ถัดไป';

  @override
  String get prepSkip => 'ข้าม';

  @override
  String get prepTypeHint => 'พิมพ์คำตอบของคุณ';

  @override
  String get prepPlanTitle => 'สิ่งที่ควรเตรียม';

  @override
  String get prepPlanIntro =>
      'สรุปจากคำตอบของคุณ เป็นแนวทางเท่านั้น ไม่ใช่คำแนะนำทางกฎหมายหรือการเงิน';

  @override
  String get prepOpen => 'เปิด';

  @override
  String get prepChangeLast => 'แก้คำตอบข้อสุดท้าย';

  @override
  String get prepStartOver => 'เริ่มใหม่';

  @override
  String get prepStartOverTitle => 'เริ่มตอบใหม่ทั้งหมด?';

  @override
  String get prepStartOverBody => 'คำตอบเดิมจะถูกล้าง และเริ่มจากคำถามแรก';

  @override
  String get prepSourceNote =>
      'ชุดคำถามมาจากระบบหลังบ้าน และเปลี่ยนตามคำตอบก่อนหน้า (ตอนนี้เป็นชุดสาธิตในเครื่อง)';

  @override
  String get prepHomeTitle => 'เตรียมตัวไว้ล่วงหน้า';

  @override
  String get prepHomeStart =>
      'ตอบคำถามสั้น ๆ เพื่อดูว่าควรเตรียมอะไรไว้ให้ครอบครัว';

  @override
  String prepHomeInProgress(String count) {
    return 'ตอบไปแล้ว $count ข้อ ทำต่อจากที่ค้างไว้ได้';
  }

  @override
  String prepHomeDone(String count) {
    return 'มี $count รายการที่ควรเตรียม';
  }

  @override
  String get prepStartButton => 'เริ่มตอบ';

  @override
  String get prepContinueButton => 'ทำต่อ';

  @override
  String get prepViewPlanButton => 'ดูสิ่งที่ควรเตรียม';

  @override
  String get prepQTrustedPerson =>
      'ถ้าวันหนึ่งคุณไม่อยู่แล้ว อยากให้ใครเป็นคนจัดการเรื่องต่าง ๆ แทน?';

  @override
  String get prepHelpTrustedPerson =>
      'เลือกคนที่ใกล้เคียงที่สุด เปลี่ยนใจได้ภายหลัง';

  @override
  String get prepQAssets =>
      'คุณมีทรัพย์สินที่อยากส่งต่อไหม เช่น บ้าน ที่ดิน เงินฝาก?';

  @override
  String get prepQWill => 'คุณมีพินัยกรรมแล้วหรือยัง?';

  @override
  String get prepQInsurance => 'คุณมีสิทธิ์หรือประกันเหล่านี้ไหม?';

  @override
  String get prepHelpMulti => 'เลือกได้มากกว่าหนึ่งข้อ';

  @override
  String get prepQCareWishes =>
      'คุณได้บันทึกความประสงค์เรื่องการดูแลรักษาในวาระสุดท้ายไว้หรือยัง?';

  @override
  String get prepHelpCareWishes =>
      'เช่น Living Will หรือการพูดคุยกับครอบครัวว่าต้องการหรือไม่ต้องการการรักษาแบบใด';

  @override
  String get prepQDependents => 'มีใครหรืออะไรที่ต้องพึ่งพาคุณอยู่ไหม?';

  @override
  String get prepQDigital =>
      'คุณมีบัญชีออนไลน์ที่ครอบครัวอาจต้องจัดการไหม เช่น แอปธนาคาร โซเชียลมีเดีย รูปภาพ?';

  @override
  String get prepHelpDigital => 'ไม่ต้องใส่รหัสผ่านในแอปนี้';

  @override
  String get prepQReligion => 'อยากให้จัดพิธีตามความเชื่อแบบใด?';

  @override
  String get prepQDonation => 'คุณสนใจบริจาคอวัยวะหรือร่างกายไหม?';

  @override
  String get prepQMessage => 'มีข้อความที่อยากฝากถึงคนที่คุณรักไหม?';

  @override
  String get prepHelpMessage => 'ไม่บังคับ ข้ามได้';

  @override
  String get prepOptSpouse => 'คู่สมรส / คู่ชีวิต';

  @override
  String get prepOptChild => 'ลูก';

  @override
  String get prepOptSibling => 'พี่น้อง';

  @override
  String get prepOptFriend => 'เพื่อนที่ไว้ใจ';

  @override
  String get prepOptUnsure => 'ยังไม่แน่ใจ';

  @override
  String get prepOptYes => 'มี';

  @override
  String get prepOptNo => 'ไม่มี';

  @override
  String get prepOptHasWill => 'มีแล้ว';

  @override
  String get prepOptInProgress => 'กำลังทำ';

  @override
  String get prepOptNoWill => 'ยังไม่มี';

  @override
  String get prepOptLifeInsurance => 'ประกันชีวิต';

  @override
  String get prepOptSocialSecurity => 'ประกันสังคม';

  @override
  String get prepOptGovPension => 'บำเหน็จ / บำนาญข้าราชการ';

  @override
  String get prepOptNone => 'ไม่มีเลย';

  @override
  String get prepOptRecorded => 'บันทึกแล้ว';

  @override
  String get prepOptWantTo => 'ยังไม่ได้ทำ แต่อยากทำ';

  @override
  String get prepOptNotNow => 'ยังไม่พร้อมคิดตอนนี้';

  @override
  String get prepOptChildren => 'ลูกที่ยังเล็ก';

  @override
  String get prepOptElders => 'พ่อแม่หรือผู้สูงอายุ';

  @override
  String get prepOptPets => 'สัตว์เลี้ยง';

  @override
  String get prepOptBuddhist => 'พุทธ';

  @override
  String get prepOptChristian => 'คริสต์';

  @override
  String get prepOptMuslim => 'อิสลาม';

  @override
  String get prepOptOther => 'อื่น ๆ';

  @override
  String get prepOptOrgan => 'บริจาคอวัยวะ';

  @override
  String get prepOptBody => 'บริจาคร่างกาย';

  @override
  String get prepItemIdDocs =>
      'เก็บสำเนาบัตรประชาชนและทะเบียนบ้านไว้ในที่เดียว';

  @override
  String get prepItemIdDocsDetail =>
      'ครอบครัวต้องใช้เอกสารเหล่านี้ในการแจ้งตาย ปิดบัญชี และยื่นเรื่องต่าง ๆ บันทึกว่าเก็บไว้ที่ไหนในแอป';

  @override
  String get prepItemChoosePerson => 'เลือกคนที่ไว้ใจให้จัดการแทน';

  @override
  String get prepItemChoosePersonDetail =>
      'เพิ่มผู้ติดต่อ แล้วคุยกับเขาว่าคุณอยากให้ช่วยเรื่องใดบ้าง';

  @override
  String get prepItemTellPerson => 'บอกคนที่คุณเลือกว่าเอกสารสำคัญอยู่ที่ไหน';

  @override
  String get prepItemTellPersonDetail =>
      'แบ่งปันข้อมูลที่จำเป็นให้เขาในแอป เขาจะเห็นเฉพาะหมวดที่คุณเลือก';

  @override
  String get prepItemListAssets => 'ทำรายการทรัพย์สินและบัญชีเงินฝาก';

  @override
  String get prepItemListAssetsDetail =>
      'ระบุชื่อธนาคาร ประเภทบัญชี และที่เก็บเอกสารสิทธิ์ ไม่ต้องใส่เลขบัญชีเต็มหรือรหัสผ่าน';

  @override
  String get prepItemWillLocation => 'บันทึกว่าพินัยกรรมเก็บไว้ที่ไหน';

  @override
  String get prepItemWillLocationDetail =>
      'และใครเป็นผู้จัดการมรดกหรือที่ปรึกษากฎหมายที่ติดต่อได้';

  @override
  String get prepItemMakeWill => 'ทำพินัยกรรมให้เสร็จ';

  @override
  String get prepItemMakeWillDetail =>
      'ทำได้หลายแบบ เช่น ที่สำนักงานเขต/อำเภอ หรือกับทนายความ แอปนี้ไม่ร่างพินัยกรรมให้';

  @override
  String get prepItemPolicies => 'รวบรวมกรมธรรม์และชื่อผู้รับผลประโยชน์';

  @override
  String get prepItemPoliciesDetail =>
      'บันทึกบริษัท ชื่อกรมธรรม์ และผู้ติดต่อ เพื่อให้ครอบครัวยื่นเคลมได้';

  @override
  String get prepItemSocialSecurity => 'แจ้งครอบครัวเรื่องสิทธิ์ประกันสังคม';

  @override
  String get prepItemSocialSecurityDetail =>
      'ครอบครัวอาจยื่นขอค่าทำศพและเงินสงเคราะห์กรณีตายได้ที่สำนักงานประกันสังคม';

  @override
  String get prepItemPension => 'เตรียมข้อมูลบำเหน็จ/บำนาญ';

  @override
  String get prepItemPensionDetail =>
      'บันทึกหน่วยงานต้นสังกัดและผู้ติดต่อ ครอบครัวต้องแจ้งเพื่อขอสิทธิ์ที่เกี่ยวข้อง';

  @override
  String get prepItemLivingWill => 'บันทึกความประสงค์ในการดูแลวาระสุดท้าย';

  @override
  String get prepItemLivingWillDetail =>
      'เริ่มจาก \"สิ่งที่สำคัญกับฉัน\" แล้วค่อยทำ Living Will เมื่อพร้อม';

  @override
  String get prepItemShareLivingWill => 'บอกครอบครัวว่า Living Will อยู่ที่ไหน';

  @override
  String get prepItemShareLivingWillDetail =>
      'เพิ่มข้อมูลเอกสารในแอป และแบ่งปันกับผู้ดูแล';

  @override
  String get prepItemGuardian => 'วางแผนผู้ดูแลลูก';

  @override
  String get prepItemGuardianDetail =>
      'คุยกับคนที่คุณอยากให้ดูแล และปรึกษาทนายความเรื่องการตั้งผู้ปกครอง';

  @override
  String get prepItemElders => 'วางแผนว่าใครจะดูแลพ่อแม่หรือผู้สูงอายุ';

  @override
  String get prepItemEldersDetail =>
      'จดค่าใช้จ่ายประจำและผู้ที่ช่วยดูแลอยู่ตอนนี้';

  @override
  String get prepItemPets => 'หาบ้านใหม่ให้สัตว์เลี้ยง';

  @override
  String get prepItemPetsDetail => 'บอกชื่อผู้ที่รับดูแล และข้อมูลสัตวแพทย์';

  @override
  String get prepItemDigital => 'ทำรายการบัญชีออนไลน์';

  @override
  String get prepItemDigitalDetail =>
      'จดชื่อบริการและสิ่งที่อยากให้ทำ เช่น ปิดบัญชีหรือเก็บรูปไว้ เก็บรหัสผ่านไว้นอกแอปนี้';

  @override
  String get prepItemFuneral => 'บันทึกความประสงค์งานศพ';

  @override
  String get prepItemFuneralDetail =>
      'ระบุรูปแบบพิธี สถานที่ งบประมาณ และผู้ติดต่อ';

  @override
  String get prepItemFuneralBuddhistDetail =>
      'ระบุวัดที่อยากให้จัดพิธี จำนวนวันสวดอภิธรรม และงบประมาณ';

  @override
  String get prepItemFuneralMuslimDetail =>
      'ตามประเพณีอิสลามมักฝังภายในเวลาไม่นานหลังเสียชีวิต บันทึกมัสยิดและผู้ติดต่อไว้ล่วงหน้า';

  @override
  String get prepItemOrgan => 'ลงทะเบียนบริจาคอวัยวะ';

  @override
  String get prepItemOrganDetail =>
      'ติดต่อศูนย์รับบริจาคอวัยวะ สภากาชาดไทย และบอกครอบครัวให้ทราบ';

  @override
  String get prepItemBody => 'ติดต่อเรื่องบริจาคร่างกาย';

  @override
  String get prepItemBodyDetail =>
      'ติดต่อโรงเรียนแพทย์ที่รับบริจาคร่างกาย และบอกครอบครัวให้ทราบ';

  @override
  String get prepItemDonationTalk => 'คุยกับครอบครัวเรื่องการบริจาค';

  @override
  String get prepItemDonationTalkDetail =>
      'ตัดสินใจเมื่อพร้อม การบอกครอบครัวไว้ช่วยให้ทำตามความประสงค์ได้';

  @override
  String get prepItemMessage => 'เขียนข้อความถึงคนที่คุณรัก';

  @override
  String get prepItemMessageDetail =>
      'บันทึกไว้ใน \"สิ่งที่สำคัญกับฉัน\" เมื่อพร้อม';

  @override
  String get prepItemMessageSaved => 'ข้อความของคุณถูกบันทึกแล้ว';

  @override
  String get prepItemMessageSavedDetail =>
      'ทบทวนได้ใน \"สิ่งที่สำคัญกับฉัน\" และแบ่งปันกับผู้ดูแลเมื่อพร้อม';

  @override
  String get onb2Body =>
      'ตอบทีละข้อ คำถามถัดไปจะขึ้นกับคำตอบก่อนหน้า หยุดแล้วกลับมาทำต่อได้';
}
