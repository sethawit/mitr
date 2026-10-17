import '../../l10n/l10n.dart';
import '../models/care.dart';
import '../models/wishes.dart';
import 'care_guide_content.dart';

/// Local TEMPLATE summary (not AI). Only restates what the patient typed.
String templateWishSummary(Map<String, String> answers, String lang) {
  final l = l10nFor(lang);
  final lines = <String>[];
  for (final p in WishPrompt.all) {
    final a = answers[p.key]?.trim();
    if (a == null || a.isEmpty) continue;
    lines.add('• ${p.summaryLabel(l)}: $a');
  }
  if (lines.isEmpty) return '';
  return '${l.tplWishHeading}\n${lines.join('\n')}';
}

/// Keyword match over both languages' keywords, so a question in either
/// language finds the article; the answer is returned in [lang].
GuideAnswer keywordGuideAnswer(String question, String lang) {
  final q = question.toLowerCase();
  String? bestId;
  var bestScore = 0;
  for (final a in [...careGuideArticles('th'), ...careGuideArticles('en')]) {
    final score = a.keywords.where((k) => q.contains(k.toLowerCase())).length;
    if (score > bestScore) {
      bestScore = score;
      bestId = a.id;
    }
  }
  if (bestId == null) return GuideAnswer(text: l10nFor(lang).guideFallback);
  final best = careGuideArticles(lang).firstWhere((a) => a.id == bestId);
  return GuideAnswer(
    text: best.body,
    sourceArticleId: best.id,
    sourceTitle: best.title,
  );
}
