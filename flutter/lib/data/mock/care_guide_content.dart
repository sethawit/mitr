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
