import '../data/models/account.dart';
import '../data/models/funeral.dart';
import '../data/models/therapy.dart';
import '../data/models/vault.dart';
import 'app_localizations.dart';

/// Display labels for model enums. Models stay locale-free; screens resolve
/// labels here.

extension SecurityQuestionLabel on SecurityQuestion {
  String label(AppLocalizations l) => switch (this) {
    SecurityQuestion.careMost => l.secCareMost,
    SecurityQuestion.birthPlace => l.secBirthPlace,
    SecurityQuestion.firstSchool => l.secFirstSchool,
  };
}

extension VendorKindLabel on VendorKind {
  String label(AppLocalizations l) => switch (this) {
    VendorKind.temple => l.kindTemple,
    VendorKind.coffin => l.kindCoffin,
    VendorKind.flower => l.kindFlower,
    VendorKind.food => l.kindFood,
  };
}

extension PaymentMethodLabel on PaymentMethod {
  String label(AppLocalizations l) => switch (this) {
    PaymentMethod.card => l.payCard,
    PaymentMethod.promptPay => l.payPromptPay,
  };
}

extension ServiceKindLabel on ServiceKind {
  String label(AppLocalizations l) => switch (this) {
    ServiceKind.lawyer => l.serviceLawyer,
    ServiceKind.cleaning => l.serviceCleaning,
    ServiceKind.organize => l.serviceOrganize,
    ServiceKind.passing => l.passingTitle,
    ServiceKind.grief => l.griefTitle,
    ServiceKind.concierge => l.conciergeTitle,
  };
}

extension TherapySpecialtyLabel on TherapySpecialty {
  String label(AppLocalizations l) => switch (this) {
    TherapySpecialty.child => l.specChild,
    TherapySpecialty.teen => l.specTeen,
    TherapySpecialty.adult => l.specAdult,
    TherapySpecialty.elderly => l.specElderly,
    TherapySpecialty.grief => l.specGrief,
    TherapySpecialty.family => l.specFamily,
  };
}

extension TherapyStatusLabel on TherapyStatus {
  String label(AppLocalizations l) => switch (this) {
    TherapyStatus.draft => l.therapyStatusDraft,
    TherapyStatus.scheduled => l.therapyStatusScheduled,
    TherapyStatus.waitingActivation => l.therapyStatusWaiting,
    TherapyStatus.active => l.therapyStatusActive,
  };
}

/// `child`, `parent`, ... as said in the UI.
String relationLabel(AppLocalizations l, String code) => switch (code) {
  'child' => l.optChild,
  'parent' => l.optParent,
  'spouse' => l.optSpouse,
  'sibling' => l.optSibling,
  _ => l.optOther,
};

String religionLabel(AppLocalizations l, String code) => switch (code) {
  'buddhist' => l.optBuddhist,
  'christian' => l.optChristian,
  'muslim' => l.optMuslim,
  'other' => l.optOther,
  _ => l.optNoReligion,
};

String themeLabel(AppLocalizations l, String code) => switch (code) {
  'simple' => l.themeSimple,
  'celebration' => l.themeCelebration,
  _ => l.themeTraditional,
};

String foodLabel(AppLocalizations l, String code) => switch (code) {
  'halal' => l.foodHalal,
  'vegetarian' => l.foodVegetarian,
  _ => l.foodThai,
};

String budgetLabel(AppLocalizations l, String code) => switch (code) {
  'low' => l.budgetLow,
  'premium' => l.budgetPremium,
  _ => l.budgetStandard,
};
