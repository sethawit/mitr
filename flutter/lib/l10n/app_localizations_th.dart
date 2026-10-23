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
  String get navSettings => 'ตั้งค่า';

  @override
  String get welcomeEyebrow => 'ยินดีต้อนรับ';

  @override
  String get welcomeTitle => 'ดูแลการคุ้มครองของคนที่คุณรัก ในที่เดียว';

  @override
  String get welcomeBody =>
      'ประกัน การแบ่งปันกับครอบครัว ความช่วยเหลือเรื่องเคลม และการเตรียมอนาคต ในที่เดียว';

  @override
  String get welcomeWho => 'คุณคือใคร';

  @override
  String get haveAccount => 'มีบัญชีแล้ว?';

  @override
  String get noAccount => 'ยังไม่มีบัญชี?';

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
  String inviteExpires(String date) {
    return 'ใช้ได้ถึง $date';
  }

  @override
  String get inviteExpired => 'รหัสนี้หมดอายุแล้ว';

  @override
  String get inviteNewCode => 'ขอรหัสใหม่';

  @override
  String get inviteNewCodeDone => 'ได้รหัสใหม่แล้ว รหัสเดิมใช้ไม่ได้อีก';

  @override
  String get fileTypeUnsupported =>
      'เก็บได้เฉพาะไฟล์ PDF และรูปภาพ (JPG, PNG, HEIC)';

  @override
  String get fileTooLarge => 'ไฟล์ใหญ่เกินไป ลองใช้ไฟล์ที่เล็กลง';

  @override
  String get storageFull =>
      'พื้นที่เก็บเอกสารเต็มแล้ว ลบไฟล์เดิมก่อนเพิ่มไฟล์ใหม่';

  @override
  String get navCircle => 'วงของฉัน';

  @override
  String get navSpace => 'พื้นที่ของฉัน';

  @override
  String get welcomeHowTitle => 'วันนี้ให้มิตรช่วยอะไรดี';

  @override
  String get welcomeHowBody => 'เลือกสิ่งที่ตรงกับตอนนี้ เปลี่ยนได้ทุกเมื่อ';

  @override
  String get sitNeedSupport => 'ฉันอยากมีคนช่วย';

  @override
  String get sitNeedSupportBody =>
      'คุณกำลังได้รับการดูแล หรือกำลังผ่านช่วงที่ไม่ง่าย';

  @override
  String get sitNeedSupportLead =>
      'คนที่คุณไว้ใจช่วยเรื่องในชีวิตประจำวันได้ และคุณเลือกเองว่าเขาจะเห็นอะไร';

  @override
  String get sitNeedSupportStep1 => 'นึกถึงคนหนึ่งหรือสองคนที่อยากให้อยู่ใกล้ๆ';

  @override
  String get sitNeedSupportStep2 =>
      'จดเรื่องเล็กๆ ที่จะช่วยได้ เช่น ไปส่ง หรือทำอาหารให้';

  @override
  String get sitNeedSupportStep3 => 'แบ่งปันเฉพาะสิ่งที่คุณสบายใจ';

  @override
  String get sitSupporting => 'ฉันอยู่ข้างใครบางคน';

  @override
  String get sitSupportingBody => 'คุณกำลังดูแลหรือช่วยเหลือใครสักคน';

  @override
  String get sitSupportingLead => 'คนที่ไว้ใจกัน ช่วยกันในเรื่องที่ทำได้จริง';

  @override
  String get sitSupportingStep1 => 'ถามเขาว่าอะไรจะช่วยได้ แทนการเดาเอง';

  @override
  String get sitSupportingStep2 =>
      'แบ่งงานกับคนอื่น จะได้ไม่มีใครแบกไว้คนเดียว';

  @override
  String get sitSupportingStep3 => 'ดูแลตัวเองด้วย';

  @override
  String get sitPreparing => 'ฉันอยากเตรียมตัวไว้';

  @override
  String get sitPreparingBody => 'จัดเก็บความต้องการ เอกสาร และคนที่ติดต่อได้';

  @override
  String get sitPreparingLead => 'เตรียมสิ่งสำคัญไว้ ตามจังหวะของคุณ';

  @override
  String get sitPreparingStep1 => 'เลือกคนที่ติดต่อได้เมื่อมีเหตุฉุกเฉิน';

  @override
  String get sitPreparingStep2 => 'เก็บเอกสารสำคัญสักฉบับไว้ในที่ที่หาเจอ';

  @override
  String get sitPreparingStep3 => 'จดสิ่งที่สำคัญกับคุณเรื่องการดูแล';

  @override
  String get sitBereaved => 'เราเพิ่งสูญเสียคนสำคัญ';

  @override
  String get sitBereavedBody =>
      'ช่วยเรื่องที่ต้องจัดการ และเป็นกำลังใจหลังการสูญเสีย';

  @override
  String get sitBereavedLead => 'คุณไม่ต้องจัดการทุกอย่างคนเดียว';

  @override
  String get sitBereavedStep1 => 'มีไม่กี่เรื่องที่เร่งด่วน เรื่องอื่นรอได้';

  @override
  String get sitBereavedStep2 => 'ให้คนที่ไว้ใจช่วยรับไปทำสักเรื่อง';

  @override
  String get sitBereavedStep3 => 'ได้คุยกับใครสักคนก็ช่วยได้ เมื่อคุณพร้อม';

  @override
  String get startFirstSteps => 'เริ่มจากตรงนี้';

  @override
  String get startNotSaved =>
      'หน้านี้ยังไม่บันทึกอะไร เมื่อมีบัญชีแล้ว เฉพาะคนที่คุณเลือกเท่านั้นที่เห็นสิ่งที่คุณเพิ่ม';

  @override
  String get startSave => 'สร้างบัญชีเพื่อบันทึกและแบ่งปัน';

  @override
  String get startOtherSituation => 'เรื่องอื่น';

  @override
  String get nextCircle => 'วงของคุณ';

  @override
  String get nextCircleBody => 'ดูว่าใครอยู่ข้างคุณ และชวนคนที่ไว้ใจ';

  @override
  String get nextAsk => 'ตอนนี้อะไรจะช่วยได้';

  @override
  String get nextAskBody => 'เพิ่มเรื่องเล็กๆ ที่มีคนรับไปช่วยได้';

  @override
  String get nextPrivacy => 'ใครเห็นอะไร';

  @override
  String get nextPrivacyBody => 'เลือกว่าแต่ละคนเห็นอะไรได้บ้าง';

  @override
  String get nextHelping => 'คนที่คุณช่วยอยู่';

  @override
  String get nextHelpingBody => 'ดูวงของเขา และเรื่องที่เขาขอให้ช่วย';

  @override
  String get nextGuidance => 'แนวทางที่ช่วยได้';

  @override
  String get nextGuidanceBody => 'วิธีง่ายๆ ในการอยู่ข้างใครสักคน';

  @override
  String get nextOwnCircle => 'คนที่ช่วยคุณได้';

  @override
  String get nextOwnCircleBody => 'การดูแลง่ายขึ้นเมื่อมีคนช่วยกัน';

  @override
  String get nextContact => 'เพิ่มคนที่ติดต่อได้';

  @override
  String get nextContactBody => 'คนที่โทรหาได้เมื่อมีอะไรเกิดขึ้น';

  @override
  String get nextDocument => 'เก็บเอกสารสำคัญ';

  @override
  String get nextDocumentBody => 'มีแค่คุณที่เห็น จนกว่าคุณจะแบ่งปัน';

  @override
  String get nextWishes => 'จดสิ่งที่สำคัญกับคุณ';

  @override
  String get nextWishesBody => 'ความต้องการเรื่องการดูแล ตามจังหวะของคุณ';

  @override
  String get nextAttention => 'เรื่องที่ต้องดูตอนนี้';

  @override
  String get nextAttentionBody => 'อะไรเร่งด่วน และอะไรรอได้';

  @override
  String get nextAskSomeone => 'ขอให้ใครสักคนช่วย';

  @override
  String get nextAskSomeoneBody => 'ให้คนที่ไว้ใจช่วยรับไปทำสักเรื่อง';

  @override
  String get nextSupport => 'กำลังใจสำหรับคุณ';

  @override
  String get nextSupportBody => 'คุยกับใครสักคน เมื่อคุณพร้อม';

  @override
  String get homeWhoSees =>
      'สิ่งที่คุณเพิ่มเป็นของคุณคนเดียว จนกว่าคุณจะแบ่งปันกับใคร';

  @override
  String get homeChangeSituation => 'ฉันมาด้วยเรื่องอื่น';

  @override
  String get spaceWhoSees => 'เฉพาะคนที่คุณเลือกเท่านั้นที่เห็นส่วนนี้';

  @override
  String get spaceContacts => 'คนที่ไว้ใจ และสิ่งที่แบ่งปัน';

  @override
  String get spaceLater => 'เมื่อคุณพร้อม';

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
  String get fieldRelation => 'ความสัมพันธ์';

  @override
  String get fieldRelationHint => 'เช่น ลูกสาว คู่ชีวิต';

  @override
  String get showPassword => 'แสดงรหัสผ่าน';

  @override
  String get hidePassword => 'ซ่อนรหัสผ่าน';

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
  String get authInvalidInvite => 'รหัสเชิญไม่ถูกต้องหรือถูกใช้ไปแล้ว';

  @override
  String get forgotPassword => 'ลืมรหัสผ่าน?';

  @override
  String get forgotTitle => 'ตั้งรหัสผ่านใหม่';

  @override
  String get forgotIntro => 'ใส่อีเมลที่ใช้สมัคร';

  @override
  String get resetSubmit => 'ตั้งรหัสผ่านใหม่';

  @override
  String get resetDone => 'ตั้งรหัสผ่านใหม่แล้ว เข้าสู่ระบบได้เลย';

  @override
  String get backToSignIn => 'กลับไปหน้าเข้าสู่ระบบ';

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
      'หนังสือแสดงเจตนาไม่รับการรักษาที่เพียงยืดการตาย (มาตรา 12 พ.ร.บ.สุขภาพแห่งชาติ พ.ศ. 2550)';

  @override
  String get lwPoint1 => 'อายุ 18 ปีขึ้นไป มีสติสัมปชัญญะสมบูรณ์';

  @override
  String get lwPoint2 => 'เลือกได้ว่าไม่รับการรักษาใด เช่น ท่อช่วยหายใจ';

  @override
  String get lwPoint3 => 'ยังได้รับการดูแลบรรเทาอาการ';

  @override
  String get lwPoint4 => 'แก้ไขได้ตลอด';

  @override
  String get lwNotLastWill => 'เป็นเรื่องการรักษา ไม่ใช่การแบ่งทรัพย์สิน';

  @override
  String get lwMakeTitle => 'ทำ e-Living Will ออนไลน์';

  @override
  String get lwMakeBody => 'ระบบทางการของ สช. ยืนยันตัวตนด้วย ThaiID';

  @override
  String get lwOpen => 'เปิด Thai e-Living Will';

  @override
  String get lwTellTitle => 'บอกคนที่รับผิดชอบดูแลคุณ';

  @override
  String get lwTellBody => 'จากนั้นทีมเราช่วยเรื่อง';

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
  String get lwMarkDoneNote => 'มิตรเชื่อตามที่คุณแจ้ง และไม่ได้ตรวจสอบ';

  @override
  String get lwStatusTitle => 'สถานะตอนนี้';

  @override
  String lwOpenedOn(String date) {
    return 'คุณเปิดเว็บไซต์ทางการเมื่อ $date มิตรไม่เห็นว่าคุณทำอะไรที่นั่น';
  }

  @override
  String get lwReported =>
      'คุณแจ้งว่าทำแล้ว มิตรไม่ได้ตรวจกับระบบทางการ จึงไม่ได้แสดงว่าเอกสารมีผลแล้ว';

  @override
  String get lwTellSomeone =>
      'ถ้าต้องการ บอกคนที่คุณไว้ใจว่าคุณทำไว้แล้ว และหาได้ที่ไหน';

  @override
  String get lwNotAdvice =>
      'มิตรให้ข้อมูลทั่วไป ไม่ใช่คำแนะนำทางการแพทย์หรือกฎหมาย';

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
  String get funeralPickNow => 'เลือกบริการ';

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
  String get manageFamily => 'จัดการครอบครัว';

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
  String get passingBody => 'ทีมจะโทรยืนยันก่อนเริ่มทุกอย่าง';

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
  String get careTitle => 'ศูนย์ดูแลครอบครัว';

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
  String taskHelpers(int taken, int needed) {
    return 'มีคนช่วยแล้ว $taken จาก $needed คน';
  }

  @override
  String get taskJoin => 'ฉันช่วยได้';

  @override
  String get taskHelpersNeeded => 'ต้องการกี่คน';

  @override
  String get taskHelpersSignUp => 'แต่ละคนกดรับเองได้คนละที่';

  @override
  String get helpTransport => 'รับส่ง';

  @override
  String get helpMeals => 'อาหาร';

  @override
  String get helpErrands => 'ธุระ';

  @override
  String get helpVisiting => 'ไปเยี่ยม';

  @override
  String get helpPaperwork => 'เอกสาร';

  @override
  String get taskKind => 'ต้องการความช่วยเหลือแบบไหน';

  @override
  String get taskPlaceLabel => 'สถานที่ (ไม่บังคับ)';

  @override
  String get taskPlaceHidden => 'จะเห็นสถานที่เมื่อมีคนรับงานนี้';

  @override
  String get taskWhoSees =>
      'ทุกคนในวงนี้ที่ดูงานได้จะเห็นคำขอนี้ สถานที่จะเห็นเฉพาะคนที่รับงานและผู้ดูแลวง';

  @override
  String get taskGiveBack => 'คืนงาน';

  @override
  String get taskGivenBack => 'คืนงานแล้ว คนอื่นรับต่อได้';

  @override
  String get checklistTitle => 'รายการสิ่งที่ต้องทำหลังการจากไป';

  @override
  String get checklistBody =>
      'แจ้งตาย ประกัน ธนาคาร และบัญชีต่าง ๆ เพิ่มให้เมื่อยืนยันการเสียชีวิตแล้ว';

  @override
  String get checklistAdd => 'เพิ่มรายการ';

  @override
  String get checklistAdded => 'เพิ่มรายการแล้ว';

  @override
  String get activityTitle => 'ความเคลื่อนไหว';

  @override
  String get activityEmpty => 'ยังไม่มีความเคลื่อนไหว';

  @override
  String actTaskAdded(String title) {
    return 'เพิ่มงาน: $title';
  }

  @override
  String actTaskClaimed(String title) {
    return 'รับทำ: $title';
  }

  @override
  String actTaskReleased(String title) {
    return 'คืนงาน: $title';
  }

  @override
  String actTaskCancelled(String title) {
    return 'ยกเลิก: $title';
  }

  @override
  String get changedMeanwhile =>
      'มีคนอื่นรับเรื่องนี้ไปก่อนแล้ว รายการอัปเดตแล้ว';

  @override
  String actTaskDone(String title) {
    return 'ทำเสร็จ: $title';
  }

  @override
  String actTaskReopened(String title) {
    return 'เปิดงานอีกครั้ง: $title';
  }

  @override
  String actTaskChanged(String title) {
    return 'เปลี่ยนเวลาหรือสถานที่: $title';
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
  String get vaultTitle => 'LifeVault';

  @override
  String get filesNotYet => 'ยังไม่มีอะไรเปิดให้คุณตอนนี้';

  @override
  String get fileShare => 'ใครเปิดไฟล์นี้ได้';

  @override
  String get audiencePrivate => 'เฉพาะฉัน';

  @override
  String get audienceSelected => 'คนที่ฉันเลือก';

  @override
  String get audienceCircle => 'ทุกคนที่ได้สิทธิ์ดูเอกสาร';

  @override
  String audienceCount(int count) {
    return 'แชร์กับ $count คน';
  }

  @override
  String get fileShareImpactNone => 'เปิดได้เฉพาะคุณ';

  @override
  String fileShareImpactPeople(String names) {
    return '$names จะเปิดไฟล์นี้ได้';
  }

  @override
  String get fileShareImpactLater => 'จะเปิดได้เมื่อยืนยันการเสียชีวิตแล้ว';

  @override
  String fileShareImpactLoses(String names) {
    return '$names จะเปิดไฟล์นี้ไม่ได้อีก';
  }

  @override
  String get fileShareNoMembers => 'ยังไม่มีใครเข้าร่วมวงของคุณ';

  @override
  String get fileStartsPrivate =>
      'ไฟล์ใหม่เป็นส่วนตัว คุณเลือกได้ว่าใครเปิดไฟล์ไหนได้';

  @override
  String fileShared(String name) {
    return 'บันทึกแล้วว่าใครเปิด $name ได้';
  }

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
  String get forYouEmpty => 'ยังไม่มีข้อความ';

  @override
  String get forYouFrom => 'ข้อความที่ฝากไว้';

  @override
  String get familyNoTasks => 'ไม่มีงานที่ค้างอยู่กับคุณ';

  @override
  String familyMyTasks(String count) {
    return 'มีงานรอคุณ $count รายการ';
  }

  @override
  String get caseReportedTitle => 'ทีมมิตรกำลังตรวจสอบ';

  @override
  String get caseReportedBody => 'ทีมจะโทรหาผู้ประสานงานเพื่อยืนยันก่อน';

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
  String get griefBody => 'เราช่วยหานักบำบัดหรือกลุ่มช่วยเหลือได้';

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
      'เห็นทุกอย่างและรับสายจากทีม ครอบครัวละหนึ่งคน';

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

  @override
  String get authWrongCode => 'รหัสไม่ถูกต้อง';

  @override
  String get authCodeExpired => 'รหัสหมดอายุหรือใช้ไปแล้ว ขอรหัสใหม่';

  @override
  String get consentRequired => 'กรุณายอมรับข้อตกลงและนโยบายความเป็นส่วนตัว';

  @override
  String get consentTerms =>
      'ฉันยอมรับข้อตกลงการใช้งานและนโยบายความเป็นส่วนตัว';

  @override
  String get consentTermsBody =>
      'มิตรเก็บข้อมูลเท่าที่จำเป็น เข้ารหัสไว้ และไม่ขายข้อมูลของคุณ';

  @override
  String get consentMarketing => 'รับข่าวสารจากมิตร (ไม่บังคับ)';

  @override
  String get errCode => 'ใส่รหัส 6 หลัก';

  @override
  String get fieldCode => 'รหัสจากอีเมล';

  @override
  String get forgotCodeIntro =>
      'ถ้ามีบัญชีกับอีเมลนี้ เราส่งรหัส 6 หลักไปแล้ว ใช้ได้ 10 นาที';

  @override
  String get sendCode => 'ส่งรหัส';

  @override
  String get privacyTitle => 'ความเป็นส่วนตัวและบัญชี';

  @override
  String get privacySubtitle =>
      'ความยินยอม ข้อมูลของคุณ และอุปกรณ์ที่เข้าสู่ระบบ';

  @override
  String get verifyPending => 'ยังไม่ได้ยืนยันอีเมล';

  @override
  String get consentsTitle => 'ความยินยอม';

  @override
  String get consentRequiredNote => 'จำเป็น';

  @override
  String get consentOptionalNote => 'ไม่บังคับ';

  @override
  String get consentKindTerms => 'ข้อตกลงการใช้งาน';

  @override
  String get consentKindPrivacy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get consentKindMarketing => 'ข่าวสารจากมิตร';

  @override
  String get consentKindPartners =>
      'แบ่งปันข้อมูลติดต่อกับพาร์ทเนอร์เมื่อฉันขอ';

  @override
  String get yourDataTitle => 'ข้อมูลของคุณ';

  @override
  String get exportData => 'ดาวน์โหลดข้อมูลของฉัน';

  @override
  String get sessionsTitle => 'อุปกรณ์ที่เข้าสู่ระบบ';

  @override
  String get signOutEverywhere => 'ออกจากระบบทุกเครื่อง';

  @override
  String get signOutEverywhereBody => 'คุณจะต้องเข้าสู่ระบบใหม่ในทุกเครื่อง';

  @override
  String get deleteAccountTitle => 'ลบบัญชี';

  @override
  String get deleteAccountBody => 'ลบทุกอย่างถาวร';

  @override
  String get deleteAccount => 'ลบบัญชีของฉัน';

  @override
  String get deleteAccountConfirm => 'ย้อนกลับไม่ได้ ใส่รหัสผ่านเพื่อยืนยัน';

  @override
  String get verifyTitle => 'ยืนยันอีเมล';

  @override
  String verifyBody(String email) {
    return 'เราส่งรหัส 6 หลักไปที่ $email';
  }

  @override
  String get verifySubmit => 'ยืนยัน';

  @override
  String get verifyDone => 'ยืนยันอีเมลแล้ว';

  @override
  String get resendCode => 'ส่งรหัสใหม่';

  @override
  String get codeSent => 'ส่งรหัสแล้ว';

  @override
  String get consentGateBody =>
      'ก่อนใช้งานต่อ กรุณาอ่านและยอมรับข้อตกลงการใช้งานและนโยบายความเป็นส่วนตัวของมิตร';

  @override
  String get continueLabel => 'ดำเนินการต่อ';

  @override
  String get notificationsTitle => 'การแจ้งเตือน';

  @override
  String get markAllRead => 'อ่านทั้งหมด';

  @override
  String get notificationsEmpty => 'ยังไม่มีการแจ้งเตือน';

  @override
  String get navProfile => 'โปรไฟล์';

  @override
  String get switchToIndividual => 'มุมมองของฉัน';

  @override
  String get switchToFamily => 'มุมมองครอบครัว';

  @override
  String get navProtection => 'การคุ้มครอง';

  @override
  String get navMarket => 'ประกัน';

  @override
  String get navLifePlanning => 'วางแผนชีวิต';

  @override
  String get navSupport => 'ช่วยเหลือ';

  @override
  String get navDashboard => 'ครอบครัว';

  @override
  String get navMembers => 'สมาชิก';

  @override
  String get navFamilyInsurance => 'ประกัน';

  @override
  String get navPlanning => 'งานครอบครัว';

  @override
  String get supportEmotional => 'ดูแลใจ';

  @override
  String get supportAfterLoss => 'ช่วยเหลือหลังการสูญเสีย';

  @override
  String get supportClaims => 'เคลมประกัน';

  @override
  String get supportPerson => 'คุยกับทีมมิตร';

  @override
  String get supportPersonBody => 'มีคนจริงช่วยประสานงานให้';

  @override
  String get supportAsk => 'ขอให้ทีมติดต่อกลับ';

  @override
  String get supportAsked => 'ส่งแล้ว ทีมจะติดต่อกลับ';

  @override
  String get crisisTitle => 'ต้องการความช่วยเหลือเร่งด่วน';

  @override
  String get crisisMental => 'สายด่วนสุขภาพจิต';

  @override
  String get crisisEmergency => 'เจ็บป่วยฉุกเฉิน';

  @override
  String get familyMine => 'ครอบครัวของฉัน';

  @override
  String get goalTitle => 'เริ่มต้น';

  @override
  String get goalQuestion => 'อยากเริ่มจากอะไร';

  @override
  String get goalMyself => 'คุ้มครองตัวเอง';

  @override
  String get goalMyselfBody => 'บันทึกประกันที่มี ผู้รับประโยชน์ และวันต่ออายุ';

  @override
  String get goalLoved => 'คุ้มครองคนที่รัก';

  @override
  String get goalLovedBody => 'ชวนครอบครัว แบ่งปันข้อมูลที่จำเป็น';

  @override
  String get goalOrganise => 'จัดระเบียบประกันที่มี';

  @override
  String get goalOrganiseBody => 'รวมกรมธรรม์ไว้ที่เดียว พร้อมวันต่ออายุ';

  @override
  String get goalFuture => 'เตรียมอนาคต';

  @override
  String get goalFutureBody => 'Living Will ความปรารถนา เอกสารสำคัญ';

  @override
  String get goalSupport => 'ขอความช่วยเหลือให้ครอบครัว';

  @override
  String get goalSupportBody => 'ดูแลใจ ช่วยหลังการสูญเสีย และเคลมประกัน';

  @override
  String get insLife => 'ประกันชีวิต';

  @override
  String get insHealth => 'ประกันสุขภาพ';

  @override
  String get insCritical => 'ประกันโรคร้ายแรง';

  @override
  String get insAccident => 'ประกันอุบัติเหตุ';

  @override
  String get marketDisclaimer =>
      'มิตรให้ข้อมูลและช่วยประสานงาน บริษัทประกันที่มีใบอนุญาตเป็นผู้พิจารณาอนุมัติและออกกรมธรรม์';

  @override
  String get policiesEmpty => 'ยังไม่มีกรมธรรม์';

  @override
  String get welcomeIndividual => 'สำหรับตัวฉันเอง';

  @override
  String get welcomeIndividualBody =>
      'จัดการประกัน ผู้รับประโยชน์ และแผนอนาคตของคุณ';

  @override
  String get welcomeFamilyStart => 'สำหรับครอบครัว';

  @override
  String get welcomeFamilyStartBody => 'ดูแลการคุ้มครองของคนที่คุณรักร่วมกัน';

  @override
  String get welcomeHaveCode => 'มีรหัสเชิญจากครอบครัว';

  @override
  String get prepareFuture => 'เตรียมอนาคตกับมิตร';

  @override
  String get lpTherapy => 'ดูแลใจคนที่รัก';

  @override
  String get exploreTitle => 'ดูก่อนสมัคร';

  @override
  String get exploreBody => 'ประกันแต่ละแบบช่วยครอบครัวอย่างไร สมัครเมื่อพร้อม';

  @override
  String get insOther => 'ประกันอื่น ๆ';

  @override
  String get freqMonthly => 'รายเดือน';

  @override
  String get freqQuarterly => 'ราย 3 เดือน';

  @override
  String get freqYearly => 'รายปี';

  @override
  String get freqSingle => 'จ่ายครั้งเดียว';

  @override
  String get policiesEmptyOwn =>
      'ยังไม่มีกรมธรรม์ เพิ่มกรมธรรม์แรกเพื่อเห็นความคุ้มครองทั้งหมดในที่เดียว';

  @override
  String get protectionSummary => 'ภาพรวมความคุ้มครอง';

  @override
  String get totalCoverage => 'ทุนประกันรวม';

  @override
  String get yearlyPremium => 'เบี้ยต่อปี';

  @override
  String get nextRenewal => 'ต่ออายุครั้งถัดไป';

  @override
  String renewsOn(String date) {
    return 'ต่ออายุ $date';
  }

  @override
  String get policyAdd => 'เพิ่มกรมธรรม์';

  @override
  String get policyTitle => 'กรมธรรม์';

  @override
  String get policySaved => 'บันทึกกรมธรรม์แล้ว';

  @override
  String get policyDelete => 'ลบกรมธรรม์';

  @override
  String get policyDeleteBody =>
      'ลบข้อมูลกรมธรรม์นี้ออกจากมิตร กรมธรรม์จริงไม่ถูกยกเลิก';

  @override
  String get policyMissing => 'ไม่พบกรมธรรม์นี้';

  @override
  String get policyKind => 'ประเภท';

  @override
  String get policyInsurer => 'บริษัทประกัน';

  @override
  String get policyInsurerOther => 'บริษัทอื่น';

  @override
  String get policyInsurerName => 'ชื่อบริษัทประกัน';

  @override
  String claimContact(String phone, String email) {
    return 'ติดต่อเคลม: $phone · $email';
  }

  @override
  String get policyProduct => 'ชื่อแผนประกัน';

  @override
  String get policyNumber => 'เลขกรมธรรม์';

  @override
  String get policyInsured => 'ผู้เอาประกัน';

  @override
  String get policyCoverage => 'ทุนประกัน (บาท)';

  @override
  String get policyPremium => 'เบี้ยประกัน (บาท)';

  @override
  String get policyFrequency => 'จ่ายทุก';

  @override
  String get policyRenewsPick => 'เลือกวันต่ออายุ';

  @override
  String get beneficiariesTitle => 'ผู้รับประโยชน์';

  @override
  String get beneficiaryAdd => 'เพิ่มผู้รับประโยชน์';

  @override
  String get sharesOver100 => 'สัดส่วนรวมเกิน 100%';

  @override
  String get policyClaimInstructions => 'วิธีเคลมสำหรับครอบครัว';

  @override
  String get policyNotes => 'บันทึก';

  @override
  String get errNumber => 'ใส่ตัวเลข';

  @override
  String get relationLabel => 'ความสัมพันธ์';

  @override
  String get lwMade => 'ทำแล้ว';

  @override
  String get lwToDo => 'ยังไม่ได้ทำ';

  @override
  String get lwNotStarted => 'ยังไม่เริ่ม';

  @override
  String get policiesRecorded => 'กรมธรรม์ที่บันทึก';

  @override
  String get lifeCover => 'ทุนประกันชีวิต';

  @override
  String get beneficiariesRecorded => 'มีผู้รับประโยชน์';

  @override
  String get nextStepsTitle => 'สิ่งที่ควรทำต่อ';

  @override
  String get sharePolicies => 'กรมธรรม์ประกัน';

  @override
  String get sharesBackNothing => 'ยังไม่ได้แบ่งปันอะไรกับคุณ';

  @override
  String sharesBackSome(String items) {
    return 'แบ่งปันกับคุณ: $items';
  }

  @override
  String get familyInsuranceEmpty => 'ยังไม่มีใครแบ่งปันกับคุณ';

  @override
  String policiesCount(int count) {
    return '$count กรมธรรม์';
  }

  @override
  String get noPolicyRecorded => 'ยังไม่มีกรมธรรม์ที่บันทึก';

  @override
  String get policiesNotShared => 'ไม่ได้แบ่งปัน';

  @override
  String get reviewPolicies => 'ดูกรมธรรม์';

  @override
  String get qaProtect => 'คุ้มครองคนที่รัก';

  @override
  String get qaInvite => 'ชวนสมาชิก';

  @override
  String get qaPolicies => 'ดูกรมธรรม์ที่แบ่งปัน';

  @override
  String get qaHelp => 'ขอความช่วยเหลือ';

  @override
  String get claimDeath => 'เคลมมรณกรรม';

  @override
  String get claimIllness => 'เคลมโรคร้ายแรง';

  @override
  String get claimAccident => 'เคลมอุบัติเหตุ';

  @override
  String get claimHospital => 'เคลมค่ารักษาพยาบาล';

  @override
  String get claimPreparing => 'กำลังเตรียม';

  @override
  String get claimSubmitted => 'ส่งแล้ว';

  @override
  String get claimMoreDocs => 'ขอเอกสารเพิ่ม';

  @override
  String get claimPaid => 'ได้รับเงินแล้ว';

  @override
  String get claimDeclined => 'ถูกปฏิเสธ';

  @override
  String get claimClosed => 'ปิดแล้ว';

  @override
  String get claimsEmpty => 'ยังไม่มีการเคลม';

  @override
  String get claimStart => 'เริ่มเคลม';

  @override
  String get claimNeedsPolicy => 'บันทึกกรมธรรม์ก่อนเริ่มเคลม';

  @override
  String get claimKind => 'ประเภทการเคลม';

  @override
  String get claimStarted => 'เริ่มเคลมแล้ว รายการเอกสารอยู่ในงานครอบครัว';

  @override
  String claimBy(String name, int done, int total) {
    return 'เริ่มโดย $name · เอกสาร $done/$total';
  }

  @override
  String get claimInsurerContact => 'ติดต่อบริษัทประกัน';

  @override
  String get claimStatus => 'สถานะ (บันทึกเอง)';

  @override
  String get claimAskHelp => 'ขอให้ทีมมิตรช่วย';

  @override
  String get claimHelpAsked => 'ทีมมิตรได้รับคำขอแล้ว';

  @override
  String get myInsuranceRequests => 'คำขอประกันของฉัน';

  @override
  String get myInsuranceRequestsBody => 'ติดตามสถานะคำขอที่ส่งถึงบริษัทประกัน';

  @override
  String consentsWaiting(int count) {
    return 'มี $count คำขอรอความยินยอมจากคุณ';
  }

  @override
  String get premiumRange => 'เบี้ยโดยประมาณ';

  @override
  String premiumRangeValue(String min, String max) {
    return '$min–$max ต่อปี';
  }

  @override
  String get illustrativeNote =>
      'ตัวเลขเพื่อประกอบความเข้าใจเท่านั้น ไม่ใช่ใบเสนอราคา บริษัทประกันเป็นผู้พิจารณา';

  @override
  String get benefitsTitle => 'ความคุ้มครอง';

  @override
  String get conditionsTitle => 'เงื่อนไข';

  @override
  String get exclusionsTitle => 'ข้อยกเว้น';

  @override
  String get signUpToAsk => 'สมัครสมาชิกเพื่อขอให้บริษัทประกันติดต่อ';

  @override
  String get askInsurerTitle => 'ขอให้บริษัทประกันติดต่อ';

  @override
  String get askFor => 'สำหรับ';

  @override
  String get askForMe => 'ตัวฉันเอง';

  @override
  String get askConsultation => 'ขอคำปรึกษา';

  @override
  String get askQuote => 'ขอใบเสนอราคา';

  @override
  String get askConsentMe =>
      'ฉันยินยอมให้ส่งชื่อและอีเมลของฉันให้บริษัทประกันนี้';

  @override
  String askConsentThem(String name) {
    return 'มิตรจะถาม$nameก่อน ข้อมูลจะถึงบริษัทประกันเมื่อเขายินยอมเท่านั้น';
  }

  @override
  String get askSend => 'ส่งคำขอ';

  @override
  String get askSent => 'ส่งถึงบริษัทประกันแล้ว';

  @override
  String get askSentForConsent => 'ส่งคำขอความยินยอมแล้ว';

  @override
  String get inquiriesEmpty => 'ยังไม่มีคำขอ';

  @override
  String inqForSomeone(String requester, String subject) {
    return '$requester ขอให้ $subject';
  }

  @override
  String get inqAwaitingConsent => 'รอความยินยอม';

  @override
  String get inqSent => 'ส่งแล้ว';

  @override
  String get inqContacted => 'บริษัทติดต่อแล้ว';

  @override
  String get inqApplying => 'กำลังสมัคร';

  @override
  String get inqIssued => 'ออกกรมธรรม์แล้ว';

  @override
  String get inqDeclined => 'ไม่รับประกัน';

  @override
  String get inqWithdrawn => 'ยกเลิกแล้ว';

  @override
  String get insurerNote => 'ข้อความจากบริษัทประกัน';

  @override
  String consentAsk(String requester, String insurer) {
    return '$requester อยากให้ $insurer ติดต่อคุณเรื่องประกันนี้ ยินยอมให้ส่งชื่อและอีเมลของคุณหรือไม่';
  }

  @override
  String get consentAgree => 'ยินยอม';

  @override
  String get consentDecline => 'ไม่ยินยอม';

  @override
  String get continueWithInsurer => 'ไปต่อกับบริษัทประกัน';

  @override
  String get reviewIssuedPolicy => 'ตรวจกรมธรรม์ที่ออกให้';

  @override
  String get withdraw => 'ยกเลิกคำขอ';

  @override
  String get needsReview => 'รอตรวจ';

  @override
  String get analysisReferral => 'ขอคุยกับผู้เชี่ยวชาญที่มีใบอนุญาต';

  @override
  String get goalDebts => 'หนี้ที่ไม่อยากทิ้งไว้ให้ครอบครัว';

  @override
  String get goalIncome => 'รายได้ที่ครอบครัวต้องใช้';

  @override
  String get goalEducation => 'ค่าการศึกษาของลูก';

  @override
  String get goalFuneral => 'ค่าใช้จ่ายงานศพ';

  @override
  String get goalMedical => 'ค่ารักษาพยาบาล';

  @override
  String get goalOther => 'อื่น ๆ';

  @override
  String get goalsSaved => 'บันทึกเป้าหมายแล้ว';

  @override
  String get analysisTitle => 'วิเคราะห์ความคุ้มครอง';

  @override
  String get analysisQuestion =>
      'ถ้ามีเรื่องไม่คาดคิดเกิดขึ้น คุณอยากคุ้มครองอะไร';

  @override
  String get goalsTitle => 'เป้าหมายของฉัน';

  @override
  String get bahtSuffix => 'บาท';

  @override
  String get coverRecorded => 'ความคุ้มครองที่บันทึกไว้';

  @override
  String get questionsTitle => 'คำถามสำหรับผู้เชี่ยวชาญ';

  @override
  String get questionsNote =>
      'มิตรไม่แนะนำผลิตภัณฑ์หรือจำนวนเงิน ลองนำคำถามเหล่านี้ไปถามผู้เชี่ยวชาญที่มีใบอนุญาต';

  @override
  String get renewalCalendar => 'ปฏิทินต่ออายุ 12 เดือน';

  @override
  String therapistConfirmed(String when) {
    return 'นัดแรกยืนยันแล้ว: $when';
  }

  @override
  String get therapistAccepted => 'นักบำบัดรับนัดแล้ว รอยืนยันวันเวลา';

  @override
  String get therapistDeclined =>
      'นักบำบัดรับนัดไม่ได้ ทีมมิตรจะช่วยหาท่านอื่น';

  @override
  String get therapistPending => 'รอนักบำบัดตอบรับ';

  @override
  String get optSelf => 'ตัวฉันเอง';

  @override
  String get assistantTitle => 'ถามมิตร';

  @override
  String get assistantNote =>
      'มิตรตอบจากบทความที่ทีมตรวจแล้วเท่านั้น ไม่อ่านข้อมูลส่วนตัวของคุณ และไม่ให้คำแนะนำทางการเงิน กฎหมาย หรือการแพทย์';

  @override
  String get assistantHint =>
      'ถามเรื่องประกัน การเคลม Living Will หรือสิ่งที่ต้องทำหลังการสูญเสีย';

  @override
  String get talkToPerson => 'คุยกับคน';

  @override
  String articleSource(String source, String reviewed) {
    return 'ที่มา: $source · ตรวจเมื่อ $reviewed';
  }

  @override
  String get demoNote =>
      'เดโมนี้ใช้ข้อมูลสมมติและไม่ต้องต่ออินเทอร์เน็ต สิ่งที่เปลี่ยนจะหายเมื่อปิดแอป';

  @override
  String get demoPick => 'ลองใช้มิตรในฐานะ';

  @override
  String get demoAlex =>
      'ดูแลการคุ้มครองของครอบครัว: กรมธรรม์ ผู้รับประโยชน์ การเคลม';

  @override
  String get demoPloy => 'คู่สมรสของอเล็กซ์ ผู้ประสานงานครอบครัว';

  @override
  String get demoPrasert => 'พ่อของอเล็กซ์ มีคำขอประกันรอความยินยอม';

  @override
  String get demoMali => 'วางแผนล่วงหน้า: Living Will งานศพ และครอบครัว';

  @override
  String get demoFah => 'ลูกสาวของคุณมะลิ ผู้ประสานงานครอบครัว';

  @override
  String get demoNamsai => 'หลังการสูญเสียแม่ กำลังเคลมประกันชีวิต';

  @override
  String get demoReadOnly =>
      'นี่คือเดโม ส่วนนี้ไม่ได้บันทึก ส่วนอื่นของเดโมใช้ได้ตามปกติ';

  @override
  String get demoNoData => 'ไม่มีข้อมูลส่วนนี้ในเดโม';

  @override
  String get demoOwnAccount => 'สร้างบัญชีเดโมของฉันเอง';

  @override
  String get noteShow => 'ดูหมายเหตุ';

  @override
  String get moreDetails => 'รายละเอียดเพิ่ม';

  @override
  String get rightsTitle => 'สิทธิการรักษาพยาบาล';

  @override
  String get rightsCheckTitle => 'ตรวจสิทธิของคุณ';

  @override
  String get rightsCheckBody =>
      'บัตรทอง ประกันสังคม หรือข้าราชการ เตรียมเลขบัตรประชาชนไว้';

  @override
  String get rightsNhso => 'บัตรทอง';

  @override
  String get rightsSso => 'ประกันสังคม';

  @override
  String get rightsSocial => 'ช่วยเหลือสังคม';

  @override
  String get rightsUcTitle => 'บัตรทอง (30 บาท)';

  @override
  String get rightsUc1 => 'สำหรับคนไทยที่ไม่มีประกันสังคมหรือสิทธิข้าราชการ';

  @override
  String get rightsUc2 =>
      'ใช้บัตรประชาชน ไปหน่วยบริการที่ลงทะเบียนหรือที่ร่วม 30 บาทรักษาทุกที่';

  @override
  String get rightsUc3 => 'ฉุกเฉินวิกฤต เข้าโรงพยาบาลที่ใกล้ที่สุดได้';

  @override
  String get rightsPalliativeTitle => 'ดูแลแบบประคับประคอง';

  @override
  String get rightsPal1 => 'ใช้สิทธิได้ทั้งที่โรงพยาบาลและที่บ้าน';

  @override
  String get rightsPal2 => 'ยาบรรเทาปวดและทีมสุขภาพเยี่ยมบ้าน';

  @override
  String get rightsPal3 => 'บางแห่งให้ยืมอุปกรณ์ เช่น เครื่องผลิตออกซิเจน';

  @override
  String get rightsAllowanceTitle => 'เบี้ยยังชีพผู้สูงอายุ';

  @override
  String rightsAge(String ages) {
    return 'อายุ $ages ปี';
  }

  @override
  String rightsPerMonth(int baht) {
    final intl.NumberFormat bahtNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String bahtString = bahtNumberFormat.format(baht);

    return '$bahtString บาท/เดือน';
  }

  @override
  String get rightsAllowanceHow =>
      'ลงทะเบียนที่ อบต. เทศบาล หรือสำนักงานเขต ตามทะเบียนบ้าน';

  @override
  String get rightsElderTitle => 'สิทธิผู้สูงอายุ';

  @override
  String get rightsElder1 => 'ช่องทางพิเศษในโรงพยาบาลรัฐ';

  @override
  String get rightsElder2 => 'ส่วนลดขนส่งสาธารณะบางประเภท แสดงบัตรประชาชน';

  @override
  String get rightsElder3 => 'ครอบครัวที่ยากจนขอเงินช่วยจัดการศพได้';

  @override
  String get rightsCheckNote =>
      'หลักเกณฑ์และจำนวนเงินอาจเปลี่ยน ตรวจกับหน่วยงานอีกครั้ง';

  @override
  String get rightsAsk => 'ถามมิตรเรื่องสิทธิ';

  @override
  String get back => 'ย้อนกลับ';

  @override
  String get next => 'ถัดไป';

  @override
  String get packageSkip => 'เลือกเอง';

  @override
  String get optionalStep => 'ไม่บังคับ ข้ามได้';

  @override
  String get therapyChangeSearch => 'เปลี่ยนการค้นหา';

  @override
  String get therapyAboutThem => 'เขาชื่ออะไร อายุเท่าไร';

  @override
  String get planGroupAhead => 'วางแผนล่วงหน้า';

  @override
  String get planGroupAfter => 'สำหรับวันข้างหน้า';

  @override
  String get navWishes => 'ความต้องการ';

  @override
  String get navFuneral => 'งานศพ';

  @override
  String get navFamily => 'ครอบครัว';

  @override
  String get backToStart => 'กลับหน้าแรก';

  @override
  String get startTitle => 'เริ่มที่นี่';

  @override
  String get startIntro => 'ทำทีละขั้น ไม่ต้องรีบ';

  @override
  String get step1Title => 'บอกความต้องการของคุณ';

  @override
  String get step1Body => 'คุยกับมิตร แล้วทำหนังสือแสดงเจตนา';

  @override
  String get step2Title => 'วางแผนงานศพ';

  @override
  String get step2Body => 'เลือกสถานที่และบริการ เห็นราคาก่อนจ่าย';

  @override
  String get step3Title => 'ชวนครอบครัว';

  @override
  String get step3Body => 'เชิญครอบครัวและแบ่งปันสิ่งที่จำเป็น';

  @override
  String get stepStart => 'เริ่ม';

  @override
  String get stepContinue => 'ทำต่อ';

  @override
  String get stepReview => 'ดูอีกครั้ง';

  @override
  String get stepDoneLabel => 'เสร็จแล้ว';

  @override
  String get guideOpen => 'วิธีใช้มิตร';

  @override
  String get guide1Title => 'ความต้องการของคุณ';

  @override
  String get guide1Body =>
      'เล่าให้มิตรฟังว่าคุณกังวลเรื่องอะไร มิตรจะช่วยทำหนังสือแสดงเจตนา ให้หมอรู้ว่าคุณเลือกอะไร';

  @override
  String get guide2Title => 'งานศพ';

  @override
  String get guide2Body => 'เลือกวัด โลงศพ ดอกไม้ และอาหาร เห็นราคารวมก่อนจ่าย';

  @override
  String get guide3Title => 'ครอบครัว';

  @override
  String get guide3Body =>
      'เชิญครอบครัว แบ่งปันเอกสาร และจัดคนดูแลใจให้คนที่คุณรัก';

  @override
  String get guideDone => 'เริ่มใช้งาน';

  @override
  String get guideSkip => 'ข้าม';

  @override
  String get wishesIntro => 'เล่าให้มิตรฟังว่าอะไรสำคัญกับคุณ';

  @override
  String get wishesCare => 'ความต้องการด้านการดูแล';

  @override
  String get familyIntro => 'ให้ครอบครัวรู้แผนของคุณ';

  @override
  String get familyInviteButton => 'เชิญครอบครัว';

  @override
  String get familyNone => 'ยังไม่ได้เชิญใคร';

  @override
  String get familySecWishes => 'ความต้องการ';

  @override
  String startProgress(String done, String total) {
    return 'เสร็จแล้ว $done จาก $total';
  }

  @override
  String guideStep(String n) {
    return 'ขั้นที่ $n';
  }

  @override
  String get passingReportTitle => 'มีคนแจ้งว่าคุณจากไปแล้ว';

  @override
  String get passingReportBody =>
      'ทีมมิตรยังไม่ได้ยืนยัน และยังไม่มีการส่งสิ่งใดออกไป หากคุณกำลังอ่านข้อความนี้ แปลว่าแจ้งผิด บอกเราได้เลย แล้วครอบครัวจะทราบ';

  @override
  String get passingReportWithdraw => 'ฉันยังอยู่ แจ้งผิด';

  @override
  String get passingReportWithdrawn =>
      'ขอบคุณค่ะ เราแจ้งครอบครัวแล้วว่าเป็นความผิดพลาด';

  @override
  String get caseUnderReviewTitle => 'ทีมมิตรกำลังตรวจสอบอยู่ตอนนี้';

  @override
  String get caseDisputedTitle => 'มีคนแจ้งว่าการยืนยันไม่ถูกต้อง';

  @override
  String get caseDisputedBody =>
      'ทีมมิตรกำลังตรวจสอบอีกครั้ง ระหว่างนี้จะยังไม่เปิดเผยสิ่งที่รอการยืนยันเพิ่ม';

  @override
  String get passingDispute => 'การยืนยันนี้ไม่ถูกต้อง';

  @override
  String get passingDisputeTitle => 'แจ้งทีมมิตรว่าไม่ถูกต้อง?';

  @override
  String get passingDisputeBody =>
      'ทีมจะตรวจสอบอีกครั้ง ระหว่างนี้เอกสารและข้อความที่รอการยืนยันจะถูกปิดอีกครั้ง สิ่งที่มีคนอ่านไปแล้วเรียกคืนไม่ได้';

  @override
  String get passingDisputeNote => 'เกิดอะไรขึ้น (ไม่บังคับ)';

  @override
  String get passingDisputeSent =>
      'ส่งแล้ว ทีมมิตรจะตรวจสอบอีกครั้งและแจ้งทุกคน';

  @override
  String get passingVerifiedSelfTitle => 'ทีมมิตรยืนยันว่าคุณเสียชีวิตแล้ว';

  @override
  String get passingVerifiedSelfBody =>
      'ถ้าคุณกำลังอ่านข้อความนี้ แปลว่าเป็นความผิดพลาด แจ้งเราตอนนี้ แล้วเราจะหยุดเปิดเผยข้อมูลเพิ่ม';

  @override
  String get inviteRevoke => 'ยกเลิกคำเชิญ';

  @override
  String get inviteRevoked => 'ยกเลิกคำเชิญแล้ว รหัสนี้ใช้ไม่ได้อีก';

  @override
  String get reauthTitle => 'ใส่รหัสผ่านอีกครั้ง';

  @override
  String get reauthBody =>
      'เราขอยืนยันว่าเป็นคุณก่อนให้ผู้อื่นเห็นข้อมูลมากขึ้น หรือก่อนดาวน์โหลดข้อมูล';

  @override
  String get reauthConfirm => 'ดำเนินการต่อ';
}
