import '../../l10n/l10n.dart';
import '../models/care.dart';

/// Curated local sample content. All text lives in `lib/l10n/app_*.arb`
/// (`guide*` keys); ids are stable across languages. Education, not
/// individualized advice.
List<CareGuideArticle> careGuideArticles(String lang) {
  final l = l10nFor(lang);
  List<String> kw(String csv) => csv.split(',').map((k) => k.trim()).toList();
  return [
    CareGuideArticle(
      id: 'cg-after-chemo',
      title: l.guideAfterChemoTitle,
      category: l.guideAfterChemoCategory,
      keywords: kw(l.guideAfterChemoKeywords),
      body: l.guideAfterChemoBody,
      source: l.guideSource,
    ),
    CareGuideArticle(
      id: 'cg-hydration',
      title: l.guideHydrationTitle,
      category: l.guideHydrationCategory,
      keywords: kw(l.guideHydrationKeywords),
      body: l.guideHydrationBody,
      source: l.guideSource,
    ),
    CareGuideArticle(
      id: 'cg-mouth',
      title: l.guideMouthTitle,
      category: l.guideMouthCategory,
      keywords: kw(l.guideMouthKeywords),
      body: l.guideMouthBody,
      source: l.guideSource,
    ),
    CareGuideArticle(
      id: 'cg-fatigue',
      title: l.guideFatigueTitle,
      category: l.guideFatigueCategory,
      keywords: kw(l.guideFatigueKeywords),
      body: l.guideFatigueBody,
      source: l.guideSource,
    ),
    CareGuideArticle(
      id: 'cg-fever',
      title: l.guideFeverTitle,
      category: l.guideFeverCategory,
      keywords: kw(l.guideFeverKeywords),
      body: l.guideFeverBody,
      source: l.guideSource,
    ),
    CareGuideArticle(
      id: 'cg-caregiver',
      title: l.guideCaregiverTitle,
      category: l.guideCaregiverCategory,
      keywords: kw(l.guideCaregiverKeywords),
      body: l.guideCaregiverBody,
      source: l.guideSource,
      audience: 'caregiver',
    ),
    CareGuideArticle(
      id: 'cg-palliative',
      title: l.guidePalliativeTitle,
      category: l.guidePalliativeCategory,
      keywords: kw(l.guidePalliativeKeywords),
      body: l.guidePalliativeBody,
      source: l.guideSource,
    ),
    CareGuideArticle(
      id: 'cg-living-will',
      title: l.guideLivingWillTitle,
      category: l.guideLivingWillCategory,
      keywords: kw(l.guideLivingWillKeywords),
      body: l.guideLivingWillBody,
      source: l.guideSource,
      link: 'https://e-livingwill.nationalhealth.or.th/',
    ),
    CareGuideArticle(
      id: 'cg-insurance-funeral',
      title: l.guideInsuranceFuneralTitle,
      category: l.guideInsuranceFuneralCategory,
      keywords: kw(l.guideInsuranceFuneralKeywords),
      body: l.guideInsuranceFuneralBody,
      source: l.guideSource,
    ),
  ];
}
