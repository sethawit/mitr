// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'มิตร — เตรียมใจ เตรียมพร้อม';

  @override
  String get languageLabel => 'ภาษา';

  @override
  String get loadFailed => 'โหลดข้อมูลไม่สำเร็จ';

  @override
  String get loading => 'กำลังโหลด';

  @override
  String get retry => 'ลองใหม่';

  @override
  String saveFailed(String error) {
    return 'บันทึกไม่สำเร็จ: $error';
  }

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get confirm => 'ยืนยัน';

  @override
  String get understood => 'เข้าใจแล้ว';

  @override
  String get apiTimeout => 'เซิร์ฟเวอร์ไม่ตอบสนอง (timeout)';

  @override
  String apiUnreachable(String detail) {
    return 'เชื่อมต่อเซิร์ฟเวอร์ไม่ได้: $detail';
  }

  @override
  String get permissionDenied => 'บัญชีนี้ไม่มีสิทธิ์ดูหรือแก้ไขส่วนนี้';

  @override
  String get back => 'ย้อนกลับ';

  @override
  String get next => 'ถัดไป';

  @override
  String get save => 'บันทึก';

  @override
  String get delete => 'ลบ';

  @override
  String get open => 'เปิด';

  @override
  String get copy => 'คัดลอก';

  @override
  String get copied => 'คัดลอกแล้ว';

  @override
  String get upload => 'อัปโหลด';

  @override
  String get total => 'รวมทั้งหมด';

  @override
  String openLinkFailed(String url) {
    return 'เปิดลิงก์ไม่ได้: $url';
  }

  @override
  String get navHome => 'หน้าหลัก';

  @override
  String get navPlan => 'แผน';

  @override
  String get navSettings => 'ตั้งค่า';

  @override
  String get welcomeEyebrow => 'ยินดีต้อนรับ';

  @override
  String get welcomeTitle => 'เตรียมสิ่งสำคัญไว้ล่วงหน้า ในแบบที่เป็นคุณ';

  @override
  String get welcomeBody =>
      'มิตรช่วยวางแผนเรื่อง Living Will งานศพ ทรัพย์สิน และคำฝากถึงคนที่คุณรัก ทีละขั้น ไม่เร่งรีบ';

  @override
  String get welcomeWho => 'คุณคือใคร';

  @override
  String get welcomePatient => 'ผู้ป่วย / ผู้ที่อยากวางแผนให้ตัวเอง';

  @override
  String get welcomePatientBody => 'ตอบคำถามสั้น ๆ แล้วรับแผนเฉพาะคุณ';

  @override
  String get welcomeFamily => 'สมาชิกครอบครัว';

  @override
  String get welcomeFamilyBody => 'ใช้รหัสเชิญจากผู้ป่วยเพื่อสมัครใช้งาน';

  @override
  String get haveAccount => 'มีบัญชีแล้ว?';

  @override
  String get haveAccountSignIn => 'มีบัญชีแล้ว เข้าสู่ระบบ';

  @override
  String get noAccount => 'ยังไม่มีบัญชี?';

  @override
  String get respectTitle => 'เราเคารพทุกการตัดสินใจของคุณ';

  @override
  String get respectBody =>
      'การเตรียมตัวล่วงหน้าไม่ได้แปลว่าเวลาใกล้หมด หลายคนวางแผนตั้งแต่ยังแข็งแรง เพื่อให้คนที่รักไม่ต้องเดาว่าคุณต้องการอะไร';

  @override
  String get respectPoint1 =>
      'ตอบเท่าที่สบายใจ ข้ามได้ และกลับมาแก้ได้ทุกเมื่อ';

  @override
  String get respectPoint2 => 'คุณเป็นผู้ตัดสินใจว่าใครเห็นอะไร';

  @override
  String get respectPoint3 => 'แผนนี้เป็นของคุณ ไม่ใช่สัญญาผูกมัด';

  @override
  String get respectContinue => 'เริ่มตอบคำถาม';

  @override
  String get questionsSourceNote =>
      'คำถามและแผนมาจากระบบของทีม เป็นข้อมูลทั่วไป ไม่ใช่คำแนะนำทางกฎหมายหรือการแพทย์';

  @override
  String get keepPlan => 'เก็บแผนนี้ไว้ สมัครใช้งาน';

  @override
  String get startQuestions => 'เริ่มตอบคำถาม';

  @override
  String get optBuddhist => 'พุทธ';

  @override
  String get optChristian => 'คริสต์';

  @override
  String get optMuslim => 'อิสลาม';

  @override
  String get optOther => 'อื่น ๆ';

  @override
  String get optNoReligion => 'ไม่ต้องมีพิธีทางศาสนา';

  @override
  String get optSpouse => 'คู่ชีวิต';

  @override
  String get optChild => 'ลูก';

  @override
  String get optSibling => 'พี่น้อง';

  @override
  String get planTitle => 'แผนของคุณ';

  @override
  String get planIntro => 'เรียงตามลำดับความสำคัญ';

  @override
  String get yourPlanBelow => 'แผนที่คุณเพิ่งได้รับ';

  @override
  String get signIn => 'เข้าสู่ระบบ';

  @override
  String get signUp => 'สมัครใช้งาน';

  @override
  String get signInTitle => 'เข้าสู่ระบบ';

  @override
  String get signUpTitle => 'สมัครเพื่อเก็บแผน';

  @override
  String get signUpIntro => 'ใช้อีเมลและรหัสผ่าน พร้อมคำถามกันลืมรหัสผ่าน';

  @override
  String get signUpNeedsPlanTitle => 'ตอบคำถามก่อนสมัคร';

  @override
  String get signUpNeedsPlanBody =>
      'แผนของคุณสร้างจากคำตอบ ใช้เวลาประมาณ 3 นาที';

  @override
  String get signUpSubmit => 'สมัครและเก็บแผน';

  @override
  String get joinTitle => 'เข้าร่วมในฐานะครอบครัว';

  @override
  String get joinIntro => 'ใส่รหัสเชิญที่ได้รับจากผู้ป่วย แล้วสมัครด้วยอีเมล';

  @override
  String get joinSubmit => 'สมัครและเข้าร่วม';

  @override
  String get inviteCodeTitle => 'รหัสเชิญ';

  @override
  String get inviteCodeHelp => 'ผู้ป่วยสร้างรหัสได้ที่ ตั้งค่า > ครอบครัว';

  @override
  String get inviteCheck => 'ตรวจสอบรหัส';

  @override
  String get inviteCodeLabel => 'รหัสเชิญ';

  @override
  String inviteJoining(String patient, String relation) {
    return 'คุณกำลังเข้าร่วมแผนของ $patient ในฐานะ$relation';
  }

  @override
  String get fieldName => 'ชื่อ';

  @override
  String get fieldEmail => 'อีเมล';

  @override
  String get fieldPassword => 'รหัสผ่าน';

  @override
  String get fieldConfirmPassword => 'ยืนยันรหัสผ่าน';

  @override
  String get fieldNewPassword => 'รหัสผ่านใหม่';

  @override
  String get fieldAnswer => 'คำตอบ';

  @override
  String get fieldRelation => 'ความสัมพันธ์';

  @override
  String get fieldRelationHint => 'เช่น ลูกสาว คู่ชีวิต';

  @override
  String get showPassword => 'แสดงรหัสผ่าน';

  @override
  String get hidePassword => 'ซ่อนรหัสผ่าน';

  @override
  String get securityTitle => 'คำถามกันลืมรหัสผ่าน';

  @override
  String get securityHelp => 'ใช้ร่วมกับอีเมลเมื่อลืมรหัสผ่าน';

  @override
  String get secCareMost => 'คุณห่วงใยใครมากที่สุด';

  @override
  String get secBirthPlace => 'คุณเกิดที่จังหวัดอะไร';

  @override
  String get secFirstSchool => 'โรงเรียนแรกของคุณชื่ออะไร';

  @override
  String get errEmail => 'กรุณาใส่อีเมลให้ถูกต้อง';

  @override
  String get errRequired => 'กรุณากรอกช่องนี้';

  @override
  String get errPasswordShort => 'รหัสผ่านอย่างน้อย 8 ตัวอักษร';

  @override
  String get errPasswordMismatch => 'รหัสผ่านไม่ตรงกัน';

  @override
  String get authEmailTaken => 'อีเมลนี้มีบัญชีแล้ว ลองเข้าสู่ระบบ';

  @override
  String get authWrongCredentials => 'อีเมลหรือรหัสผ่านไม่ถูกต้อง';

  @override
  String get authUnknownEmail => 'ไม่พบบัญชีของอีเมลนี้';

  @override
  String get authWrongAnswer => 'คำตอบไม่ถูกต้อง';

  @override
  String get authInvalidInvite => 'รหัสเชิญไม่ถูกต้องหรือถูกใช้ไปแล้ว';

  @override
  String get forgotPassword => 'ลืมรหัสผ่าน?';

  @override
  String get forgotTitle => 'ตั้งรหัสผ่านใหม่';

  @override
  String get forgotIntro => 'ใส่อีเมลที่ใช้สมัคร';

  @override
  String get forgotAnswerIntro => 'ตอบคำถามที่ตั้งไว้ แล้วตั้งรหัสผ่านใหม่';

  @override
  String get resetSubmit => 'ตั้งรหัสผ่านใหม่';

  @override
  String get resetDone => 'ตั้งรหัสผ่านใหม่แล้ว เข้าสู่ระบบได้เลย';

  @override
  String get backToSignIn => 'กลับไปหน้าเข้าสู่ระบบ';

  @override
  String get planUpdatedOnSignIn => 'บันทึกแผนใหม่ที่เพิ่งทำแทนแผนเดิมแล้ว';

  @override
  String homeGreeting(String name) {
    return 'สวัสดี $name';
  }

  @override
  String get homePlanEyebrow => 'แผนปัจจุบัน';

  @override
  String get homeSeePlan => 'ดูแผนทั้งหมด';

  @override
  String get homeTodoTitle => 'สิ่งที่ยังเหลือ';

  @override
  String homeTodoCount(String count) {
    return 'เหลือ $count รายการ';
  }

  @override
  String get homeAllDone => 'ทำครบทุกข้อแล้ว\nกลับมาทบทวนแผนได้ทุกเมื่อ';

  @override
  String get noPlan => 'ยังไม่มีแผน\nตอบคำถามเพื่อสร้างแผน';

  @override
  String planProgress(String done, String total) {
    return 'เสร็จ $done/$total';
  }

  @override
  String planRenewOn(String date) {
    return 'ทบทวนอีกครั้ง $date';
  }

  @override
  String get renewTitle => 'ถึงเวลาทบทวนแผน';

  @override
  String renewBody(String date) {
    return 'แผนนี้ทำไว้เมื่อ $date ชีวิตเปลี่ยนไปได้ใน 5 ปี ลองตอบคำถามอีกครั้ง';
  }

  @override
  String get renewStart => 'ทบทวนแผน';

  @override
  String get renewCardTitle => 'ทบทวนทุก 5 ปี';

  @override
  String renewCardBody(String created, String renew) {
    return 'ทำเมื่อ $created • ทบทวนครั้งถัดไป $renew';
  }

  @override
  String get renewSave => 'ใช้แผนใหม่นี้';

  @override
  String get renewSaved => 'บันทึกแผนใหม่แล้ว';

  @override
  String get serviceLawyer => 'ทนายช่วยทำพินัยกรรม';

  @override
  String get serviceCleaning => 'ทำความสะอาดและจัดการของ';

  @override
  String get serviceOrganize => 'จัดการทุกเรื่องให้';

  @override
  String get serviceConfirmBody =>
      'ทีมของเราจะโทรกลับภายใน 1 วันทำการเพื่อคุยรายละเอียดและค่าใช้จ่าย';

  @override
  String get serviceConfirm => 'ให้ทีมโทรหา';

  @override
  String get serviceSent => 'ส่งคำขอแล้ว ทีมจะติดต่อกลับ';

  @override
  String get livingWillTitle => 'Living Will';

  @override
  String get lwWhatTitle => 'Living Will คืออะไร';

  @override
  String get lwWhatBody =>
      'หนังสือแสดงเจตนาไม่ประสงค์จะรับบริการสาธารณสุขที่เป็นไปเพียงเพื่อยืดการตายในวาระสุดท้ายของชีวิต ตามมาตรา 12 พ.ร.บ.สุขภาพแห่งชาติ พ.ศ. 2550';

  @override
  String get lwPoint1 => 'ทำได้เมื่ออายุ 18 ปีขึ้นไป และมีสติสัมปชัญญะสมบูรณ์';

  @override
  String get lwPoint2 =>
      'ระบุได้ว่าต้องการหรือไม่ต้องการการรักษาแบบใด เช่น การใส่ท่อช่วยหายใจ';

  @override
  String get lwPoint3 => 'ยังได้รับการดูแลเพื่อบรรเทาความทุกข์ทรมานตามปกติ';

  @override
  String get lwPoint4 => 'แก้ไขได้ตลอด ฉบับล่าสุดคือฉบับที่ใช้';

  @override
  String get lwNotLastWill =>
      'Living Will เป็นเรื่องการรักษา ไม่ใช่พินัยกรรมแบ่งทรัพย์สิน';

  @override
  String get lwMakeTitle => 'ทำ e-Living Will ออนไลน์';

  @override
  String get lwMakeBody =>
      'ระบบทางการของสำนักงานคณะกรรมการสุขภาพแห่งชาติ (สช.) ยืนยันตัวตนด้วย ThaiID';

  @override
  String get lwOpen => 'เปิด Thai e-Living Will';

  @override
  String get lwTellTitle => 'บอกคนที่รับผิดชอบดูแลคุณ';

  @override
  String get lwTellBody =>
      'เมื่อถึงเวลา ให้เขาติดต่อทีมของเรา เราช่วยจัดการให้ได้';

  @override
  String get lwTellFuneral => 'งานศพตามที่คุณเลือกไว้';

  @override
  String get lwTellWill => 'พินัยกรรมและการติดต่อทนาย';

  @override
  String get lwTellOrganize => 'จัดการบ้านและข้าวของ';

  @override
  String get teamPhoneLabel => 'โทร';

  @override
  String get teamLineLabel => 'LINE';

  @override
  String get lwMarkDone => 'ฉันทำ e-Living Will แล้ว';

  @override
  String get funeralTitle => 'งานศพ';

  @override
  String get funeralArea => 'พื้นที่จัดงาน';

  @override
  String funeralReplaceNote(String km) {
    return 'ถ้าร้านที่เลือกอยู่ไกลจากพื้นที่เกิน $km กม. เราจะเปลี่ยนเป็นร้านพันธมิตรใกล้พื้นที่ในราคาใกล้เคียงกัน';
  }

  @override
  String get kindTemple => 'วัด / ศาสนสถาน';

  @override
  String get kindCoffin => 'โลงศพและบริการรับศพ';

  @override
  String get kindFlower => 'ดอกไม้';

  @override
  String get kindFood => 'อาหาร';

  @override
  String vendorWhere(String area, String km) {
    return '$area • $km กม.';
  }

  @override
  String get mayBeReplaced => 'อาจเปลี่ยนเป็นร้านใกล้กว่า';

  @override
  String get funeralSummary => 'สรุปค่าใช้จ่าย';

  @override
  String get funeralPickAll => 'เลือกให้ครบทั้ง 4 หมวดก่อนชำระเงิน';

  @override
  String get funeralGoPay => 'ไปชำระเงิน';

  @override
  String get funeralSaved => 'บันทึกตัวเลือกแล้ว';

  @override
  String get funeralPaidTitle => 'ชำระเงินแล้ว';

  @override
  String funeralPaidBody(String date, String method) {
    return 'ชำระเมื่อ $date ผ่าน $method';
  }

  @override
  String get funeralPaidChange => 'ต้องการเปลี่ยนแปลง ติดต่อทีมของเรา';

  @override
  String get paymentRef => 'เลขอ้างอิง';

  @override
  String get payTitle => 'ชำระเงิน';

  @override
  String get payMethod => 'วิธีชำระเงิน';

  @override
  String get payVia2c2p => 'ดำเนินการผ่าน 2C2P';

  @override
  String get payCard => 'บัตรเครดิต / เดบิต';

  @override
  String get payPromptPay => 'พร้อมเพย์';

  @override
  String get payCardBody =>
      'กรอกบัตรบนหน้าชำระเงินที่ปลอดภัยของ 2C2P แอปไม่เห็นเลขบัตร';

  @override
  String get payPromptPayBody => 'สแกน QR ด้วยแอปธนาคารใดก็ได้';

  @override
  String payAmount(String amount) {
    return 'ชำระ $amount';
  }

  @override
  String get payScanTitle => 'สแกนเพื่อชำระ';

  @override
  String get payScanBody => 'เปิดแอปธนาคาร แล้วสแกน QR พร้อมเพย์';

  @override
  String get payCardTitle => 'ชำระด้วยบัตร';

  @override
  String get payCardPending => 'ทำรายการบนหน้า 2C2P ให้เสร็จ แล้วกลับมาตรวจสอบ';

  @override
  String get payCheck => 'ตรวจสอบการชำระเงิน';

  @override
  String get payReopen => 'เปิดหน้า 2C2P อีกครั้ง';

  @override
  String get payOtherMethod => 'เปลี่ยนวิธีชำระ';

  @override
  String get payNotYet => 'ยังไม่ได้รับการชำระเงิน';

  @override
  String get backToPlan => 'กลับไปที่แผน';

  @override
  String get documentsTitle => 'เอกสารและข้อความ';

  @override
  String get filesTitle => 'ไฟล์';

  @override
  String get filesHelp => 'สำเนาบัตร ทะเบียนบ้าน โฉนด กรมธรรม์';

  @override
  String get filesEmpty => 'ยังไม่มีไฟล์\nกดอัปโหลดเพื่อเพิ่ม';

  @override
  String fileUploaded(String name) {
    return 'อัปโหลด $name แล้ว';
  }

  @override
  String get deleteFileTitle => 'ลบไฟล์นี้?';

  @override
  String get messagesTitle => 'ข้อความถึงคนที่รัก';

  @override
  String get messagesHelp => 'ส่งถึงผู้รับเมื่อถึงเวลา';

  @override
  String get messagesEmpty => 'ยังไม่มีข้อความ\nเขียนถึงใครสักคนได้เลย';

  @override
  String get messageNew => 'เขียนข้อความ';

  @override
  String get messageEdit => 'แก้ไขข้อความ';

  @override
  String messageTo(String recipients) {
    return 'ถึง $recipients';
  }

  @override
  String get messageRecipients => 'ถึงใคร';

  @override
  String get messageRecipientsHint => 'เช่น ลูก ๆ, คุณมาลี';

  @override
  String get messageBody => 'ข้อความ';

  @override
  String get messageSaved => 'บันทึกข้อความแล้ว';

  @override
  String get signOut => 'ออกจากระบบ';

  @override
  String get signOutTitle => 'ออกจากระบบ?';

  @override
  String get signOutBody => 'แผนของคุณยังอยู่ เข้าสู่ระบบอีกครั้งได้ทุกเมื่อ';

  @override
  String familyOf(String name) {
    return 'ครอบครัวของ $name';
  }

  @override
  String get familiesTitle => 'ครอบครัว';

  @override
  String get familiesSubtitle =>
      'เชิญครอบครัวให้เห็นสถานที่จัดงานและบริษัทที่ดูแลร่าง';

  @override
  String get manageFamily => 'จัดการครอบครัว';

  @override
  String get familyIntro =>
      'ครอบครัวที่เข้าร่วมจะเห็นเฉพาะสถานที่จัดงานและบริษัทที่ดูแลร่าง พร้อมปุ่มแจ้งทีมเมื่อคุณจากไป';

  @override
  String get familyAdd => 'เพิ่มสมาชิกครอบครัว';

  @override
  String get familyInvite => 'สร้างรหัสเชิญ';

  @override
  String get familyEmpty => 'ยังไม่มีสมาชิก\nเพิ่มคนที่คุณไว้ใจ';

  @override
  String familyCodeTitle(String name) {
    return 'รหัสเชิญของ $name';
  }

  @override
  String get familyCodeBody =>
      'ส่งรหัสนี้ให้เขา แล้วให้เลือก \"สมาชิกครอบครัว\" ตอนเปิดแอป';

  @override
  String get familyJoined => 'เข้าร่วมแล้ว';

  @override
  String get familyPending => 'รอสมัคร';

  @override
  String familyHomeTitle(String name) {
    return 'แผนของ $name';
  }

  @override
  String get familyHomeIntro => 'ข้อมูลที่ผู้ป่วยเลือกให้ครอบครัวรู้';

  @override
  String get familyPlace => 'สถานที่จัดงาน';

  @override
  String get familyCompany => 'บริษัทที่ดูแลร่าง';

  @override
  String get familyNotChosen => 'ยังไม่ได้เลือก';

  @override
  String get familyArea => 'พื้นที่';

  @override
  String get familyPhone => 'โทร';

  @override
  String get familyPaid => 'ผู้ป่วยชำระค่าใช้จ่ายไว้แล้ว';

  @override
  String get familyNotPaid => 'ยังไม่ได้ชำระค่าใช้จ่าย';

  @override
  String get passingTitle => 'แจ้งทีมเมื่อผู้ป่วยเสียชีวิต';

  @override
  String get passingBody =>
      'ทีมจะโทรยืนยันกับคุณก่อน แล้วจึงเริ่มสิ่งที่ผู้ป่วยเตรียมไว้';

  @override
  String get passingNotify => 'แจ้งทีม';

  @override
  String get passingConfirmTitle => 'ยืนยันการแจ้ง';

  @override
  String get passingConfirmBody =>
      'ทีมของเราจะโทรหาคุณเพื่อยืนยันและเริ่มดำเนินการ';

  @override
  String get passingSent => 'แจ้งทีมแล้ว';

  @override
  String get brandName => 'มิตร — Mitr';

  @override
  String get brandTagline => 'เพื่อนร่วมทางที่อบอุ่น';

  @override
  String get titleJoin => 'เข้าร่วม';

  @override
  String get titleForgot => 'ลืมรหัสผ่าน';

  @override
  String get chatTitle => 'มิตร';

  @override
  String get chatTypeHint => 'พิมพ์ข้อความ…';

  @override
  String get chatSend => 'ส่ง';

  @override
  String get chatNote =>
      'มิตรให้ข้อมูลทั่วไป ไม่ใช่คำแนะนำทางการแพทย์หรือกฎหมาย ปรึกษาแพทย์ก่อนตัดสินใจเรื่องการรักษา';

  @override
  String get chatStartOver => 'เริ่มคุยใหม่';

  @override
  String get chatStartOverBody =>
      'ลบบทสนทนานี้และเริ่มใหม่ แผนที่บันทึกไว้แล้วจะยังอยู่';

  @override
  String get chatAfterSignUp => 'ใช้ได้หลังสมัครใช้งาน';

  @override
  String get homeTalkTitle => 'คุยกับมิตร';

  @override
  String get homeTalkBody => 'เล่าเรื่องที่กังวล แล้วมิตรจะช่วยปรับแผนให้';

  @override
  String get homeTalkButton => 'เริ่มคุย';

  @override
  String get chatMic => 'พูด';

  @override
  String get chatMicStop => 'หยุดฟัง';

  @override
  String get chatListening => 'กำลังฟัง… พูดได้เลย';

  @override
  String get chatSpeakOn => 'อ่านคำตอบออกเสียง';

  @override
  String get chatSpeakOff => 'หยุดอ่านออกเสียง';

  @override
  String get chatVoiceUnavailable =>
      'อุปกรณ์นี้ใช้เสียงไม่ได้ หรือยังไม่ได้อนุญาตไมโครโฟน พิมพ์แทนได้เลยค่ะ';

  @override
  String get optParent => 'พ่อหรือแม่';

  @override
  String get therapyTitle => 'ดูแลใจคนที่คุณรัก';

  @override
  String get therapyIntro =>
      'นักบำบัดที่มีใบอนุญาต ช่วยคนที่คุณห่วงผ่านช่วงเวลาที่ยากที่สุด จองไว้ตอนนี้ หรือให้เริ่มหลังคุณจากไปก็ได้';

  @override
  String get therapyNone => 'ยังไม่มีการจอง\nหานักบำบัดให้คนที่คุณห่วงด้านล่าง';

  @override
  String get therapyFind => 'หานักบำบัด';

  @override
  String get therapyForWho => 'สำหรับใคร';

  @override
  String get fieldAge => 'อายุ (ปี)';

  @override
  String get errAge => 'ใส่อายุ 1–110';

  @override
  String get fieldHospital => 'โรงพยาบาลที่คุณรักษา';

  @override
  String get fieldDistance => 'อยู่ห่างจากโรงพยาบาลไม่เกิน';

  @override
  String kmValue(String km) {
    return '$km กม.';
  }

  @override
  String get fieldLanguage => 'ภาษาที่ใช้คุย';

  @override
  String get langThai => 'ไทย';

  @override
  String get langEnglish => 'อังกฤษ';

  @override
  String get griefFocus => 'เชี่ยวชาญการรับมือกับการสูญเสีย';

  @override
  String get therapySearch => 'ค้นหา';

  @override
  String therapyResults(String count) {
    return 'ตรงกับความต้องการ $count คน';
  }

  @override
  String get therapyNoResults =>
      'ไม่พบนักบำบัดในระยะนี้\nลองเพิ่มระยะทางหรือเปลี่ยนภาษา';

  @override
  String licenseLabel(String no) {
    return 'ใบอนุญาต $no';
  }

  @override
  String perSession(String price) {
    return '$price / ครั้ง';
  }

  @override
  String get specChild => 'เด็ก (ไม่เกิน 12 ปี)';

  @override
  String get specTeen => 'วัยรุ่น';

  @override
  String get specAdult => 'ผู้ใหญ่';

  @override
  String get specElderly => 'ผู้สูงอายุ';

  @override
  String get specGrief => 'การสูญเสีย';

  @override
  String get specFamily => 'ครอบครัว';

  @override
  String get therapyBookTitle => 'จองการบำบัด';

  @override
  String get therapySessions => 'จำนวนครั้ง';

  @override
  String sessionsCount(String n) {
    return '$n ครั้ง';
  }

  @override
  String get therapyWhen => 'เริ่มเมื่อไร';

  @override
  String get modeNow => 'จองวันตอนนี้';

  @override
  String get modeNowBody => 'ครั้งแรกวันที่เลือก แล้วต่อเนื่องทุกสัปดาห์';

  @override
  String get modeAfter => 'เริ่มหลังฉันจากไป';

  @override
  String modeAfterBody(String name) {
    return 'จองไว้ก่อน เมื่อครอบครัวแจ้งทีม นักบำบัดจะติดต่อ$nameเพื่อนัดครั้งแรก';
  }

  @override
  String get firstSession => 'ครั้งแรก';

  @override
  String get pickDate => 'เลือกวันครั้งแรก';

  @override
  String get therapySummary => 'สรุปการบำบัด';

  @override
  String get therapistLabel => 'นักบำบัด';

  @override
  String get therapyStatusDraft => 'ยังไม่ยืนยัน';

  @override
  String get therapyStatusScheduled => 'นัดแล้ว';

  @override
  String get therapyStatusWaiting => 'รอเริ่มหลังจากไป';

  @override
  String get therapyStatusActive => 'เริ่มแล้ว';

  @override
  String therapyFor(String name, String relation, String therapist) {
    return '$name ($relation) กับ $therapist';
  }

  @override
  String therapyDates(String dates) {
    return 'นัด: $dates';
  }

  @override
  String therapyWaitingBody(String name) {
    return 'เมื่อครอบครัวแจ้งทีม นักบำบัดจะติดต่อ$name';
  }

  @override
  String get therapyPaid => 'ดูการจองทั้งหมด';

  @override
  String get familyTherapyTitle => 'การดูแลใจที่ผู้ป่วยจองไว้ให้';

  @override
  String get funeralPrefsTitle => 'งานแบบที่คุณต้องการ';

  @override
  String get funeralPrefsIntro =>
      'บอกมิตรว่าอยากให้งานเป็นแบบไหน แล้วมิตรจะจับคู่ร้านที่ตรงใจให้';

  @override
  String get prefReligion => 'ศาสนา / พิธี';

  @override
  String get prefTheme => 'บรรยากาศงาน';

  @override
  String get themeTraditional => 'ตามประเพณี';

  @override
  String get themeSimple => 'เรียบง่าย';

  @override
  String get themeCelebration => 'เฉลิมฉลองชีวิต';

  @override
  String get prefSong => 'เพลงที่อยากให้เปิด';

  @override
  String get prefSongHint => 'เช่น ลาวดวงเดือน';

  @override
  String get prefFood => 'อาหารเลี้ยงแขก';

  @override
  String get foodThai => 'อาหารไทย';

  @override
  String get foodHalal => 'ฮาลาล';

  @override
  String get foodVegetarian => 'เจ / มังสวิรัติ';

  @override
  String get prefFlowers => 'ดอกไม้';

  @override
  String get flowersWhite => 'โทนขาว';

  @override
  String get flowersColourful => 'หลากสี';

  @override
  String get prefCoffin => 'โลงศพ';

  @override
  String get coffinSimple => 'เรียบ';

  @override
  String get coffinCarved => 'แกะสลัก';

  @override
  String get prefHospital => 'โรงพยาบาลที่รับร่าง';

  @override
  String get prefBudget => 'งบประมาณ';

  @override
  String get budgetLow => 'ประหยัด';

  @override
  String get budgetStandard => 'มาตรฐาน';

  @override
  String get budgetPremium => 'พิเศษ';

  @override
  String get prefBudgetLowNote =>
      'มิตรจะจัดแพ็กเกจที่ตรงใจในราคาต่ำสุดให้ ปรับเปลี่ยนเองได้ทุกรายการ';

  @override
  String get prefsSave => 'หาร้านที่ตรงใจ';

  @override
  String get prefsEdit => 'แก้ไข';

  @override
  String get packageTitle => 'แพ็กเกจประหยัด';

  @override
  String packageBody(String total) {
    return 'ร้านที่ตรงใจและราคาต่ำสุดใกล้คุณ รวม $total';
  }

  @override
  String get packageUse => 'ใช้แพ็กเกจนี้';

  @override
  String get bestFitFirst => 'ตรงใจที่สุดก่อน';

  @override
  String get fitsYou => 'ตรงใจ';

  @override
  String get titleTherapy => 'ดูแลใจ';

  @override
  String ratingReviews(String rating, String count) {
    return '$rating ($count รีวิว)';
  }

  @override
  String yearsExp(String n) {
    return 'ประสบการณ์ $n ปี';
  }

  @override
  String sessionsDone(String n) {
    return 'ให้คำปรึกษาแล้ว $n ครั้ง';
  }

  @override
  String get aboutTherapist => 'เกี่ยวกับ';

  @override
  String get currentWork => 'งานปัจจุบันและประสบการณ์';

  @override
  String currentWorkLine(String work, String years) {
    return '$work · ประสบการณ์ $years ปี';
  }

  @override
  String get education => 'การศึกษา';

  @override
  String get approaches => 'ความเชี่ยวชาญและแนวทาง';

  @override
  String get availability => 'วันเวลาและสถานที่';

  @override
  String get callClinic => 'โทรหาคลินิก';

  @override
  String get openMap => 'เปิดแผนที่';

  @override
  String get reviewsTitle => 'รีวิวจากครอบครัว';

  @override
  String get therapyWhoFirst => 'บอกก่อนว่าจองให้ใคร';

  @override
  String get reviewConfirm => 'ตรวจสอบและยืนยัน';

  @override
  String get confirmTitle => 'ยืนยัน';

  @override
  String get confirmBody =>
      'ทีมของเราจะโทรหาคุณภายใน 1 วันทำการเพื่อนัดเรื่องการชำระเงิน แอปไม่ตัดเงินใด ๆ';

  @override
  String get confirmButton => 'ยืนยัน';

  @override
  String get confirmDone => 'ยืนยันแล้ว ทีมของเราจะโทรหาคุณ';

  @override
  String get confirmedTitle => 'ยืนยันแล้ว';

  @override
  String confirmedBody(String date) {
    return 'ยืนยันเมื่อ $date ทีมของเราจะโทรหาคุณเรื่องการชำระเงิน';
  }

  @override
  String get familyConfirmed => 'ผู้ป่วยจัดการเรื่องนี้กับทีมของเราไว้แล้ว';

  @override
  String get navFamily => 'ครอบครัว';

  @override
  String get careTitle => 'ศูนย์ดูแลครอบครัว';

  @override
  String get careIntro =>
      'งานที่ครอบครัวทำร่วมกัน ใครดูแลอะไร และสิ่งที่คุณฝากไว้ให้เขา';

  @override
  String get careFamily => 'ครอบครัว';

  @override
  String get careNoCoordinator =>
      'ยังไม่มีผู้ประสานงาน เลือกหนึ่งคนให้ดูแลงานแทนครอบครัว';

  @override
  String careCoordinator(String name) {
    return 'ผู้ประสานงาน: $name';
  }

  @override
  String careMembers(String joined, String total) {
    return 'เข้าร่วมแล้ว $joined จาก $total คน';
  }

  @override
  String careTasksOpen(String count) {
    return 'งานค้าง $count รายการ';
  }

  @override
  String get tasksTitle => 'งานของครอบครัว';

  @override
  String get tasksIntro =>
      'แบ่งงานกัน ใครทำอะไร ภายในเมื่อไร ทุกคนที่มีสิทธิ์เห็นงานเดียวกัน';

  @override
  String get tasksOpen => 'ยังไม่เสร็จ';

  @override
  String get tasksMine => 'ของฉัน';

  @override
  String get tasksDone => 'เสร็จแล้ว';

  @override
  String get tasksEmpty => 'ไม่มีงานในรายการนี้';

  @override
  String get taskAdd => 'เพิ่มงาน';

  @override
  String get taskEdit => 'แก้ไขงาน';

  @override
  String get taskTitleLabel => 'ต้องทำอะไร';

  @override
  String get taskDetailLabel => 'รายละเอียด (ไม่บังคับ)';

  @override
  String get taskAssignee => 'ผู้รับผิดชอบ';

  @override
  String get taskUnassigned => 'ยังไม่มีผู้รับผิดชอบ';

  @override
  String get taskPatient => 'ฉันเอง';

  @override
  String get taskPickDue => 'กำหนดวัน';

  @override
  String taskDue(String date) {
    return 'ภายใน $date';
  }

  @override
  String taskDoneBy(String name) {
    return 'ทำโดย $name';
  }

  @override
  String get taskTake => 'รับงานนี้';

  @override
  String get taskTaken => 'รับงานแล้ว';

  @override
  String get checklistTitle => 'รายการสิ่งที่ต้องทำหลังการจากไป';

  @override
  String get checklistBody =>
      'แจ้งตาย ประกัน ธนาคาร มรดก และบัญชีออนไลน์ ครบในที่เดียว ระบบจะเพิ่มให้เองเมื่อทีมยืนยันการจากไป หรือเพิ่มตอนนี้ก็ได้';

  @override
  String get checklistAdd => 'เพิ่มรายการ';

  @override
  String get checklistAdded => 'เพิ่มรายการแล้ว';

  @override
  String get activityTitle => 'ความเคลื่อนไหว';

  @override
  String get activitySubtitle => 'ใครทำอะไร เมื่อไร';

  @override
  String get activityEmpty => 'ยังไม่มีความเคลื่อนไหว';

  @override
  String actTaskAdded(String title) {
    return 'เพิ่มงาน: $title';
  }

  @override
  String actTaskDone(String title) {
    return 'ทำเสร็จ: $title';
  }

  @override
  String actTaskReopened(String title) {
    return 'เปิดงานอีกครั้ง: $title';
  }

  @override
  String get actChecklist => 'เพิ่มรายการหลังการจากไป';

  @override
  String actInvited(String name) {
    return 'เชิญ $name';
  }

  @override
  String actCoordinator(String name) {
    return 'ให้ $name เป็นผู้ประสานงาน';
  }

  @override
  String get actPassingReported => 'แจ้งทีมมิตรว่าผู้ป่วยจากไป';

  @override
  String get actPassingVerified => 'ทีมมิตรยืนยันการจากไปแล้ว';

  @override
  String get actPassingCleared => 'ทีมมิตรล้างการแจ้งแล้ว';

  @override
  String actFileAdded(String name) {
    return 'เพิ่มเอกสาร: $name';
  }

  @override
  String actVaultAdded(String title) {
    return 'เพิ่มใน LifeVault: $title';
  }

  @override
  String get actWishes => 'ผู้ป่วยยืนยันความปรารถนา';

  @override
  String get actMemorial => 'เผยแพร่หน้ารำลึกแล้ว';

  @override
  String get actPartnerAccepted => 'ร้านค้ารับงานแล้ว';

  @override
  String get actPartnerDeclined => 'ร้านค้าปฏิเสธงาน ทีมกำลังหาร้านใหม่';

  @override
  String get actCaseStep => 'ทีมมิตรอัปเดตความคืบหน้า';

  @override
  String get actRequest => 'ส่งคำขอถึงทีมมิตร';

  @override
  String get briefTitle => 'สิ่งที่ควรทำต่อ';

  @override
  String get briefNote =>
      'สรุปจากข้อมูลที่คุณเห็นได้ เพื่อช่วยจัดลำดับ ไม่ใช่คำแนะนำทางการแพทย์หรือกฎหมาย';

  @override
  String get vaultTitle => 'LifeVault';

  @override
  String get vaultSubtitle => 'เอกสาร กรมธรรม์ บัญชี และข้อความ';

  @override
  String get vaultFamilySubtitle => 'เอกสารและข้อมูลที่ผู้ป่วยฝากไว้';

  @override
  String get vaultIntro =>
      'เก็บทุกอย่างที่ครอบครัวจะต้องใช้ไว้ในที่เดียว เข้ารหัสไว้ และเปิดให้คนที่คุณอนุญาตเมื่อถึงเวลาที่คุณเลือก';

  @override
  String get vaultFamilyIntro =>
      'สิ่งที่ผู้ป่วยแบ่งปันกับคุณ บางอย่างจะเปิดได้หลังทีมมิตรยืนยันการจากไป';

  @override
  String get filesNotYet => 'ยังไม่มีอะไรเปิดให้คุณตอนนี้';

  @override
  String get fileCategory => 'ประเภทเอกสาร';

  @override
  String get download => 'ดาวน์โหลด';

  @override
  String get catIdentity => 'บัตรและทะเบียน';

  @override
  String get catInsurance => 'ประกัน';

  @override
  String get catProperty => 'ทรัพย์สิน';

  @override
  String get catBank => 'ธนาคาร';

  @override
  String get catMedical => 'การแพทย์';

  @override
  String get catOther => 'อื่น ๆ';

  @override
  String get kindVehicle => 'รถ';

  @override
  String get kindInvestment => 'การลงทุน';

  @override
  String get kindDigital => 'บัญชีออนไลน์';

  @override
  String get releaseLabel => 'ครอบครัวเปิดดูได้เมื่อ';

  @override
  String get releaseNow => 'ตั้งแต่ตอนนี้';

  @override
  String get releaseAfter => 'หลังทีมยืนยันการจากไป';

  @override
  String get itemsTitle => 'กรมธรรม์ บัญชี และทรัพย์สิน';

  @override
  String get itemsHelp => 'ครอบครัวจะรู้ว่ามีอะไร อยู่ที่ไหน และต้องทำอย่างไร';

  @override
  String get itemsEmpty => 'ยังไม่มีรายการ';

  @override
  String get itemNew => 'เพิ่มรายการ';

  @override
  String get itemEdit => 'แก้ไขรายการ';

  @override
  String get itemKind => 'ประเภท';

  @override
  String get itemTitle => 'ชื่อรายการ';

  @override
  String get itemTitleHint => 'เช่น ประกันชีวิต, บัญชีออมทรัพย์';

  @override
  String get itemProvider => 'บริษัทหรือธนาคาร';

  @override
  String get itemReference => 'เลขกรมธรรม์หรือเลขบัญชี';

  @override
  String get itemReferenceHelp => 'เก็บแบบเข้ารหัส ไม่ต้องใส่รหัสผ่านหรือ PIN';

  @override
  String get itemInstructions => 'ครอบครัวควรทำอย่างไร';

  @override
  String get add => 'เพิ่ม';

  @override
  String get edit => 'แก้ไข';

  @override
  String get saved => 'บันทึกแล้ว';

  @override
  String get messageDeliverTo => 'ส่งถึงใครในครอบครัว';

  @override
  String get messageNoFamily => 'เชิญครอบครัวก่อน แล้วจึงเลือกผู้รับได้';

  @override
  String get messageAfterPassing => 'ส่งหลังทีมยืนยันการจากไป';

  @override
  String get messageOnADate => 'ส่งในวันที่เลือก';

  @override
  String messageOnDate(String date) {
    return 'ส่งวันที่ $date';
  }

  @override
  String get messageDateNote => 'ไม่ก่อนทีมยืนยันการจากไป';

  @override
  String get messageNotDelivered => 'ยังไม่ได้เลือกผู้รับในครอบครัว';

  @override
  String get wishesTitle => 'ความปรารถนาของฉัน';

  @override
  String get wishesSubtitle =>
      'เขียนด้วยคำของคุณเอง ครอบครัวจะรู้ว่าคุณต้องการอะไร';

  @override
  String get wishesFamilySubtitle => 'สิ่งที่ผู้ป่วยต้องการ';

  @override
  String get wishesIntro =>
      'ผู้ช่วยดูแลจะร่างจากบทสนทนาของคุณ แก้ไขได้ทุกบรรทัด บรรทัดละหนึ่งข้อ แล้วกดยืนยัน';

  @override
  String get wishesDraft => 'ร่างจากบทสนทนา';

  @override
  String get wishesDrafting => 'กำลังร่าง…';

  @override
  String get wishesFromAi => 'ร่างโดย AI จากคำพูดของคุณ ตรวจทานก่อนยืนยัน';

  @override
  String get wishesFromPlan => 'ร่างจากคำตอบในแผนของคุณ';

  @override
  String get wishesLineHint => 'บรรทัดละหนึ่งข้อ';

  @override
  String get wishesApprove => 'ยืนยันความปรารถนา';

  @override
  String get wishesApproved => 'ยืนยันแล้ว ครอบครัวที่มีสิทธิ์จะเห็น';

  @override
  String wishesApprovedOn(String date) {
    return 'ยืนยันเมื่อ $date';
  }

  @override
  String get wishesNone => 'ผู้ป่วยยังไม่ได้ยืนยันความปรารถนา';

  @override
  String get wishCare => 'การดูแลรักษา';

  @override
  String get wishFuneral => 'งานศพ';

  @override
  String get wishPeople => 'คนที่ฉันห่วง';

  @override
  String get wishPractical => 'เรื่องที่ต้องจัดการ';

  @override
  String get wishMessages => 'สิ่งที่อยากบอก';

  @override
  String get memorialTitle => 'หน้ารำลึก';

  @override
  String get memorialSubtitle => 'เรื่องราวและความทรงจำ';

  @override
  String get memorialIntro =>
      'หน้าส่วนตัวสำหรับครอบครัว เผยแพร่ได้หลังทีมยืนยันการจากไป และเฉพาะเมื่อครอบครัวเลือก';

  @override
  String get memorialPage => 'หน้ารำลึก';

  @override
  String get memorialName => 'ชื่อที่แสดง';

  @override
  String get memorialStory => 'เรื่องราวของเขา';

  @override
  String get memorialPublish => 'เผยแพร่ด้วยลิงก์';

  @override
  String get memorialUnpublish => 'หยุดเผยแพร่';

  @override
  String get memorialPublished => 'เผยแพร่แล้ว';

  @override
  String get memorialPublic => 'เผยแพร่อยู่';

  @override
  String get memorialPrivate => 'ส่วนตัว';

  @override
  String get memorialPublishLater => 'เผยแพร่ได้หลังทีมยืนยันการจากไป';

  @override
  String get memoriesTitle => 'ความทรงจำ';

  @override
  String get memoriesEmpty => 'ยังไม่มีใครเขียน';

  @override
  String get memoryHint => 'เล่าความทรงจำสักเรื่อง';

  @override
  String get memoryAdd => 'เพิ่มความทรงจำ';

  @override
  String get forYouTitle => 'ข้อความถึงคุณ';

  @override
  String get forYouSubtitle => 'สิ่งที่ผู้ป่วยฝากไว้ให้คุณ';

  @override
  String get forYouEmpty => 'ยังไม่มีข้อความ';

  @override
  String get forYouFrom => 'ข้อความที่ฝากไว้';

  @override
  String get familyCoordinatorIntro =>
      'คุณเป็นผู้ประสานงาน คุณเห็นทุกอย่าง และช่วยแบ่งงานให้ครอบครัวได้';

  @override
  String get familyNoTasks => 'ไม่มีงานที่ค้างอยู่กับคุณ';

  @override
  String familyMyTasks(String count) {
    return 'มีงานรอคุณ $count รายการ';
  }

  @override
  String get caseReportedTitle => 'ทีมมิตรกำลังตรวจสอบ';

  @override
  String get caseReportedBody =>
      'เราได้รับแจ้งแล้ว ทีมจะโทรหาผู้ประสานงานเพื่อยืนยันก่อนเริ่มทุกอย่าง';

  @override
  String get caseTitle => 'การดูแลหลังการจากไป';

  @override
  String caseProgress(String done, String total) {
    return 'เสร็จแล้ว $done จาก $total ขั้นตอน';
  }

  @override
  String get stepVerified => 'ทีมยืนยันการจากไป';

  @override
  String get stepTransport => 'รับร่างผู้เสียชีวิตแล้ว';

  @override
  String get stepVenue => 'ยืนยันสถานที่และวันพิธี';

  @override
  String get stepServices => 'ร้านค้ายืนยันครบ';

  @override
  String get stepPaperwork => 'แนะนำเรื่องเอกสารแล้ว';

  @override
  String get stepClosed => 'เสร็จสิ้น';

  @override
  String get passingNote => 'ข้อความถึงทีม (ไม่บังคับ)';

  @override
  String get passingUrgent => 'ต้องการความช่วยเหลือด่วน';

  @override
  String get passingUrgentBody => 'เช่น ต้องรับร่างภายในวันนี้';

  @override
  String get griefTitle => 'อยากมีคนคุยด้วยไหม';

  @override
  String get griefBody =>
      'ทีมมิตรช่วยหานักบำบัดหรือกลุ่มสนับสนุนให้ได้ เมื่อคุณพร้อม';

  @override
  String get griefAsk => 'ขอให้ทีมติดต่อกลับ';

  @override
  String get griefSent => 'ส่งแล้ว ทีมจะติดต่อกลับ';

  @override
  String get conciergeTitle => 'ผู้ดูแลส่วนตัว';

  @override
  String get coordinatorRole => 'ผู้ประสานงาน';

  @override
  String get coordinatorRoleBody =>
      'เห็นทุกอย่าง แบ่งงาน และเป็นคนที่ทีมมิตรติดต่อ มีได้คนเดียว';

  @override
  String get accessEdit => 'สิทธิ์การเข้าถึง';

  @override
  String accessTitle(String name) {
    return 'สิ่งที่ $name เห็นได้';
  }

  @override
  String get accessPick => 'เลือกสิ่งที่แบ่งปัน';

  @override
  String get accessEverything => 'เห็นทุกอย่าง (ผู้ประสานงาน)';

  @override
  String get accessNothing => 'ยังไม่ได้แบ่งปันอะไร';

  @override
  String accessSome(String list) {
    return 'เห็น: $list';
  }

  @override
  String get sharePlan => 'แผนและความปรารถนา';

  @override
  String get shareDocuments => 'เอกสาร';

  @override
  String get shareVault => 'กรมธรรม์และบัญชี';

  @override
  String get shareFuneral => 'งานศพ';

  @override
  String get shareTherapy => 'การบำบัด';

  @override
  String get shareTasks => 'งานของครอบครัว';

  @override
  String get shareLegacy => 'ข้อความและหน้ารำลึก';

  @override
  String get fieldOrgCode => 'รหัสองค์กร (ไม่บังคับ)';

  @override
  String get fieldOrgCodeHelp =>
      'ถ้าบริษัทประกัน โรงพยาบาล หรือนายจ้างให้รหัสมา';
}
