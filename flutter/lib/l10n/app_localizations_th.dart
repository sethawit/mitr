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
  String get switchToMock => 'สลับไปใช้ข้อมูล DEMO (mock)';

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
      'คำถามและแผนมาจากระบบของทีม (โหมด DEMO ใช้ชุดคำถามในเครื่อง) เป็นข้อมูลทั่วไป ไม่ใช่คำแนะนำทางกฎหมายหรือการแพทย์';

  @override
  String get keepPlan => 'เก็บแผนนี้ไว้ สมัครใช้งาน';

  @override
  String get startQuestions => 'เริ่มตอบคำถาม';

  @override
  String get qReadiness => 'ตอนนี้คุณรู้สึกว่าเตรียมตัวไว้แค่ไหน';

  @override
  String get qReadinessHelp => 'ไม่มีคำตอบที่ถูกหรือผิด';

  @override
  String get optNotStarted => 'ยังไม่ได้เริ่มเลย';

  @override
  String get optThought => 'เคยคิดไว้บ้าง';

  @override
  String get optStarted => 'เริ่มทำไปบางส่วน';

  @override
  String get optMostly => 'เกือบพร้อมแล้ว';

  @override
  String get qTopics => 'เรื่องไหนที่คุณอยากเตรียมไว้';

  @override
  String get qTopicsHelp => 'เลือกได้หลายข้อ';

  @override
  String get optTopicLivingWill => 'ทำ Living Will';

  @override
  String get optTopicLovedOne => 'มีคนที่ห่วงใยอยากให้รู้เรื่อง';

  @override
  String get optTopicAssets => 'จัดการทรัพย์สิน';

  @override
  String get optTopicFuneral => 'เตรียมงานศพ';

  @override
  String get optTopicLawyer => 'ให้ทนายช่วยทำพินัยกรรม';

  @override
  String get optTopicHouse => 'ทำความสะอาดบ้าน / ย้ายของที่ไม่ใช้';

  @override
  String get optTopicMessage => 'ฝากข้อความถึงคนที่รัก';

  @override
  String get optTopicDigital => 'บัญชีโซเชียลและออนไลน์ที่ต้องปิด';

  @override
  String get optTopicUnsure => 'ยังไม่แน่ใจ ช่วยแนะนำ';

  @override
  String get qLivingWill => 'คุณรู้จัก Living Will หรือยัง';

  @override
  String get qLivingWillHelp =>
      'หนังสือแสดงเจตนาเรื่องการรักษาในวาระสุดท้าย ตามมาตรา 12 พ.ร.บ.สุขภาพแห่งชาติ';

  @override
  String get optNeverHeard => 'ไม่เคยได้ยิน';

  @override
  String get optNotMade => 'รู้จัก แต่ยังไม่ได้ทำ';

  @override
  String get optMade => 'ทำไว้แล้ว';

  @override
  String get qReligion => 'งานศพควรเป็นพิธีแบบใด';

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
  String get qLovedOne => 'คนที่คุณห่วงใยที่สุดคือใคร';

  @override
  String get optSpouse => 'คู่ชีวิต';

  @override
  String get optChild => 'ลูก';

  @override
  String get optSibling => 'พี่น้อง';

  @override
  String get optFriend => 'เพื่อน';

  @override
  String get qAssets => 'มีทรัพย์สินประเภทใดบ้างที่ต้องจัดการ';

  @override
  String get qPickAny => 'เลือกได้หลายข้อ';

  @override
  String get optProperty => 'บ้าน / ที่ดิน';

  @override
  String get optBank => 'บัญชีธนาคาร';

  @override
  String get optVehicle => 'รถยนต์';

  @override
  String get optInvestment => 'หุ้น / กองทุน / ประกัน';

  @override
  String get qWill => 'ตอนนี้มีพินัยกรรมหรือยัง';

  @override
  String get optHasWill => 'มีแล้ว';

  @override
  String get optNeedLawyer => 'ยังไม่มี อยากให้ทนายช่วย';

  @override
  String get optUnsure => 'ไม่แน่ใจ';

  @override
  String get qHouse => 'อยากให้ช่วยเรื่องบ้านแบบไหน';

  @override
  String get optCleaning => 'ทำความสะอาดบ้าน';

  @override
  String get optMoveItems => 'ขนย้ายของที่ไม่ใช้';

  @override
  String get optDonateItems => 'บริจาคของ';

  @override
  String get qDigital => 'มีบัญชีออนไลน์แบบไหนบ้าง';

  @override
  String get optSocial => 'โซเชียลมีเดีย';

  @override
  String get optEmail => 'อีเมล';

  @override
  String get optBanking => 'แอปธนาคาร / e-wallet';

  @override
  String get optSubscriptions => 'บริการรายเดือน';

  @override
  String get qMessage => 'อยากฝากข้อความถึงใครบ้าง';

  @override
  String get qMessageHelp =>
      'พิมพ์ชื่อไว้ก่อน เขียนข้อความเต็มได้ภายหลังในเอกสาร (ข้ามได้)';

  @override
  String get summaryNotStarted =>
      'เริ่มจากสองเรื่องแรกก่อน ที่เหลือค่อย ๆ ทำได้';

  @override
  String get summaryThought =>
      'คุณคิดไว้แล้ว ถึงเวลาเขียนให้คนอื่นเข้าใจตรงกัน';

  @override
  String get summaryStarted => 'คุณเริ่มไปแล้ว นี่คือสิ่งที่เหลือ';

  @override
  String get summaryMostly => 'ใกล้พร้อมแล้ว ตรวจสิ่งสุดท้ายเหล่านี้';

  @override
  String get itemLivingWill => 'ทำ Living Will';

  @override
  String get itemLivingWillDetail =>
      'ทำออนไลน์ผ่านระบบ e-Living Will ของ สช. แล้วบอกคนที่รับผิดชอบ';

  @override
  String get itemShareLivingWill => 'บอกครอบครัวว่า Living Will อยู่ที่ไหน';

  @override
  String get itemShareLivingWillDetail =>
      'ให้คนที่รับผิดชอบรู้วิธีเปิดดู และติดต่อทีมเราเมื่อถึงเวลา';

  @override
  String get itemFuneral => 'เลือกสถานที่ โลงศพ ดอกไม้ และอาหาร';

  @override
  String get itemFuneralDetail =>
      'เลือกจากร้านใกล้บ้าน ดูราคารวม และชำระล่วงหน้าได้';

  @override
  String get itemFuneralChristianDetail =>
      'เลือกโบสถ์และร้านใกล้บ้าน ดูราคารวม และชำระล่วงหน้าได้';

  @override
  String get itemFuneralMuslimDetail =>
      'พิธีอิสลามจัดภายใน 24 ชั่วโมง เลือกมัสยิดและบริการไว้ล่วงหน้าช่วยครอบครัวได้มาก';

  @override
  String get itemFamily => 'เชิญคนที่คุณห่วงใยเข้ามาในแอป';

  @override
  String get itemFamilyDetail =>
      'เขาจะเห็นเฉพาะสถานที่จัดงานและบริษัทที่ดูแลร่าง';

  @override
  String get itemAssets => 'ทำรายการทรัพย์สินและอัปโหลดเอกสาร';

  @override
  String get itemAssetsDetail => 'โฉนด สมุดบัญชี เล่มทะเบียนรถ กรมธรรม์';

  @override
  String get itemKeepWill => 'เก็บสำเนาพินัยกรรมไว้ในเอกสาร';

  @override
  String get itemKeepWillDetail =>
      'บอกว่าต้นฉบับเก็บไว้ที่ใด และใครเป็นผู้จัดการมรดก';

  @override
  String get itemLawyer => 'ให้ทีมหาทนายช่วยทำพินัยกรรม';

  @override
  String get itemLawyerDetail => 'เราจะโทรกลับเพื่อนัดทนาย';

  @override
  String get itemHouse => 'นัดทำความสะอาดบ้านและจัดการของ';

  @override
  String get itemHouseDetail => 'ทำความสะอาด ขนย้าย หรือบริจาคของที่ไม่ใช้';

  @override
  String get itemDigital => 'ทำรายการบัญชีออนไลน์ที่ต้องปิด';

  @override
  String get itemDigitalDetail =>
      'จดชื่อบัญชีและสิ่งที่อยากให้ทำ (ห้ามจดรหัสผ่าน)';

  @override
  String get itemMessage => 'เขียนข้อความถึงคนที่รัก';

  @override
  String get itemMessageDetail => 'ส่งถึงพวกเขาเมื่อถึงเวลา';

  @override
  String get itemIdDocs => 'อัปโหลดสำเนาบัตรประชาชนและทะเบียนบ้าน';

  @override
  String get itemIdDocsDetail => 'ครอบครัวต้องใช้เมื่อแจ้งเสียชีวิตและจัดงาน';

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
  String get demoLoginsTitle => 'บัญชีทดลอง';

  @override
  String demoLoginsBody(String password) {
    return 'รหัสผ่านของทั้งสองบัญชีคือ $password';
  }

  @override
  String get demoFillPatient => 'ผู้ป่วย: คุณสมศรี';

  @override
  String get demoFillFamily => 'ครอบครัว: คุณวิทยา';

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
      'ทีมของเราจะโทรกลับภายใน 1 วันทำการเพื่อคุยรายละเอียดและค่าใช้จ่าย (DEMO ไม่มีการโทรจริง)';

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
  String get payQrDemo => 'QR ตัวอย่าง';

  @override
  String get payCheck => 'ตรวจสอบการชำระเงิน';

  @override
  String get payReopen => 'เปิดหน้า 2C2P อีกครั้ง';

  @override
  String get payOtherMethod => 'เปลี่ยนวิธีชำระ';

  @override
  String get payNotYet => 'ยังไม่ได้รับการชำระเงิน';

  @override
  String get payDemoNote =>
      'โหมด DEMO: ไม่มีการตัดเงินจริง กดปุ่มด้านล่างเพื่อจำลองว่า 2C2P ยืนยันแล้ว';

  @override
  String get paySimulate => 'จำลองการชำระสำเร็จ';

  @override
  String get paySuccess => 'ชำระเงินสำเร็จ';

  @override
  String get backToPlan => 'กลับไปที่แผน';

  @override
  String get documentsTitle => 'เอกสารและข้อความ';

  @override
  String get documentsIntro =>
      'เก็บไฟล์ที่ครอบครัวต้องใช้ และเขียนข้อความถึงคนที่คุณรัก';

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
  String get documentsDemoNote =>
      'โหมด DEMO เก็บเพียงชื่อและขนาดไฟล์ในเครื่องนี้ อย่าอัปโหลดเอกสารจริง';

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
  String get demoTitle => 'เครื่องมือสาธิต';

  @override
  String get demoBody => 'ใช้ระหว่างนำเสนอเท่านั้น';

  @override
  String get demoAgePlan => 'จำลองว่าผ่านไป 5 ปี';

  @override
  String get demoAgePlanDone => 'ย้อนวันที่แผนไป 5 ปีแล้ว';

  @override
  String get demoReset => 'รีเซ็ตข้อมูลสาธิต';

  @override
  String get demoResetTitle => 'รีเซ็ตข้อมูลสาธิต?';

  @override
  String get demoResetBody =>
      'ลบทุกอย่างที่เปลี่ยนในเครื่องนี้ กลับเป็นข้อมูลตัวอย่าง และออกจากระบบ';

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
  String get familyJoinedBody => 'เห็นสถานที่จัดงานและบริษัทที่ดูแลร่าง';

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
  String get passingBody => 'เราจะโทรกลับเพื่อเริ่มจัดงานตามที่ผู้ป่วยเลือกไว้';

  @override
  String passingReported(String date) {
    return 'แจ้งแล้วเมื่อ $date ทีมจะติดต่อกลับ';
  }

  @override
  String get passingNotify => 'แจ้งทีม';

  @override
  String get passingConfirmTitle => 'ยืนยันการแจ้ง';

  @override
  String get passingConfirmBody =>
      'ทีมของเราจะโทรหาคุณเพื่อยืนยันและเริ่มดำเนินการ (DEMO ไม่มีการแจ้งหน่วยงานใด)';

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
  String get titleDocuments => 'เอกสาร';

  @override
  String get chatTitle => 'มิตร';

  @override
  String get chatGreeting =>
      'สวัสดีค่ะ มิตรอยู่ตรงนี้เพื่อช่วยเตรียมสิ่งที่สำคัญ ในจังหวะของคุณเอง';

  @override
  String get chatAskWorry =>
      'ตอนนี้มีเรื่องไหนที่กังวลใจที่สุดคะ พิมพ์เล่าได้เลย หรือเลือกจากด้านล่าง';

  @override
  String get chatNotSure =>
      'ไม่เป็นไรเลยค่ะ หลายคนไม่รู้จะเริ่มตรงไหน นี่คือเรื่องที่คนส่วนใหญ่เตรียมไว้ เลือกได้หลายข้อ';

  @override
  String get chatAnythingElse => 'มีเรื่องอื่นที่อยากเตรียมอีกไหมคะ';

  @override
  String get chatLeadLivingWill =>
      'ถ้ากังวลว่าอาการจะทรมานขึ้น หรือไม่อยากได้การรักษาบางอย่างในวาระสุดท้าย Living Will ช่วยให้คุณเลือกไว้ล่วงหน้าได้ค่ะ คุณรู้จัก Living Will ไหมคะ';

  @override
  String get chatLeadLovedOne =>
      'คนที่คุณห่วงจะไม่ต้องเผชิญเรื่องนี้ลำพังค่ะ คนที่คุณห่วงที่สุดคือใครคะ';

  @override
  String get chatLeadFuneral =>
      'เรามาวางแผนงานให้เป็นแบบที่คุณต้องการกันค่ะ อยากให้เป็นพิธีแบบใดคะ';

  @override
  String get chatLeadAssets => 'ทรัพย์สินที่ต้องจัดการมีแบบไหนบ้างคะ';

  @override
  String get chatLeadLawyer => 'เรื่องพินัยกรรม ตอนนี้มีแล้วหรือยังคะ';

  @override
  String get chatLeadHouse => 'อยากให้ช่วยเรื่องบ้านและข้าวของแบบไหนคะ';

  @override
  String get chatLeadDigital => 'มีบัญชีออนไลน์แบบไหนบ้างที่ต้องจัดการคะ';

  @override
  String get chatLeadMessage =>
      'อยากฝากข้อความถึงใครบ้างคะ พิมพ์ชื่อไว้ก่อนได้ค่ะ';

  @override
  String get chatLwExplain =>
      'Living Will คือหนังสือแสดงเจตนาว่าคุณไม่ต้องการการรักษาที่เพียงยื้อการตาย เช่น การใส่ท่อช่วยหายใจ คุณยังได้รับการดูแลให้สบายตามปกติ ทำออนไลน์ได้ที่ระบบทางการ เมื่อกลับมา มิตรจะถามต่อค่ะ';

  @override
  String get chatAskLwDone => 'กลับมาแล้ว ทำ e-Living Will เสร็จไหมคะ';

  @override
  String get optDoneYes => 'เสร็จแล้ว';

  @override
  String get optDoneNotYet => 'ยังไม่เสร็จ';

  @override
  String get chatLwDoneYes => 'ดีมากค่ะ ครอบครัวจะรู้ว่าคุณต้องการอะไร';

  @override
  String get chatLwDoneNotYet =>
      'ไม่เป็นไรค่ะ ทำต่อเมื่อพร้อม มิตรเก็บไว้ในแผนให้แล้ว';

  @override
  String get chatTherapistLead =>
      'มิตรหานักบำบัดที่มีใบอนุญาตให้ได้ค่ะ จองไว้ตอนนี้ หรือให้เริ่มหลังคุณจากไปก็ได้';

  @override
  String chatTherapistCard(String who) {
    return 'หานักบำบัดให้$who';
  }

  @override
  String get chatTherapistBody =>
      'เชี่ยวชาญตามวัย มีใบอนุญาต และอยู่ใกล้โรงพยาบาลของคุณ';

  @override
  String get chatFuneralLead =>
      'มิตรช่วยจับคู่สถานที่ อาหาร ดอกไม้ และงบประมาณให้ตรงกับที่คุณต้องการค่ะ';

  @override
  String get chatFuneralCard => 'วางแผนงานศพ';

  @override
  String get chatFuneralBody =>
      'เลือกศาสนสถาน ธีม เพลง อาหาร ดอกไม้ และงบประมาณ มีแพ็กเกจประหยัด';

  @override
  String get chatDocsLead => 'เก็บเอกสารไว้ที่เดียว ครอบครัวจะไม่ต้องตามหาค่ะ';

  @override
  String get chatDocsCard => 'เก็บเอกสารทรัพย์สิน';

  @override
  String get chatDocsBody => 'โฉนด สมุดบัญชี เล่มทะเบียนรถ กรมธรรม์';

  @override
  String get chatAskReadiness =>
      'คำถามสุดท้ายค่ะ ตอนนี้รู้สึกว่าเตรียมตัวไว้แค่ไหน';

  @override
  String get chatPlanReady =>
      'นี่คือแผนของคุณค่ะ เรียงสิ่งที่สำคัญที่สุดไว้ก่อน';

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
    return 'ชำระไว้ก่อน เมื่อครอบครัวแจ้งทีม นักบำบัดจะติดต่อ$nameเพื่อนัดครั้งแรก';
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
  String get therapyStatusDraft => 'ยังไม่ชำระ';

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
  String get therapyNote =>
      'โหมด DEMO: นักบำบัด ใบอนุญาต และรีวิวเป็นข้อมูลสมมติ';

  @override
  String get itemTherapy => 'จองนักบำบัดให้คนที่คุณห่วง';

  @override
  String get itemTherapyDetail => 'จองไว้ตอนนี้ หรือให้เริ่มหลังคุณจากไป';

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
  String get chatAnswerLivingWill =>
      'ทีมแพทย์ช่วยดูแลเรื่องความเจ็บปวดได้ค่ะ ส่วน Living Will จะบันทึกว่าคุณต้องการการรักษาแบบไหน มิตรช่วยคุณเตรียมได้ค่ะ';

  @override
  String get chatAnswerTherapyShe =>
      'ได้ค่ะ คุณจองการบำบัดกับนักบำบัดที่มีประสบการณ์ดูแลเด็กที่สูญเสียไว้ล่วงหน้าได้ เพื่อให้ลูกสาวมีคนดูแลใจเมื่อเธอพร้อม';

  @override
  String get chatAnswerTherapyHe =>
      'ได้ค่ะ คุณจองการบำบัดกับนักบำบัดที่มีประสบการณ์ดูแลเด็กที่สูญเสียไว้ล่วงหน้าได้ เพื่อให้ลูกชายมีคนดูแลใจเมื่อเขาพร้อม';

  @override
  String get chatAnswerTherapyChild =>
      'ได้ค่ะ คุณจองการบำบัดกับนักบำบัดที่มีประสบการณ์ดูแลเด็กที่สูญเสียไว้ล่วงหน้าได้ เพื่อให้ลูกมีคนดูแลใจเมื่อพร้อม';

  @override
  String get chatAnswerTherapyAdult =>
      'ได้ค่ะ คุณจองการบำบัดกับนักบำบัดที่มีประสบการณ์เรื่องการสูญเสียไว้ล่วงหน้าได้ เพื่อให้เขามีคนดูแลใจเมื่อพร้อม';

  @override
  String get chatTherapistCardChild => 'หานักบำบัดเด็กที่ดูแลเรื่องการสูญเสีย';

  @override
  String get chatTherapistCardAdult => 'หานักบำบัดเรื่องการสูญเสีย';

  @override
  String get chatAnswerFuneral =>
      'ได้เลยค่ะ มิตรจะช่วยหาผู้ให้บริการงานศพที่เหมาะกับคุณ';

  @override
  String get demoFillMali => 'ผู้ป่วย: คุณมะลิ (แม่เลี้ยงเดี่ยว)';
}
