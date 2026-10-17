import '../../core/format.dart';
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

/// Local draft visit summary assembled only from actual mock records.
VisitSummary templateVisitSummary({
  required String patientId,
  required int days,
  required List<SymptomReport> reports,
  required List<TreatmentEvent> events,
  required List<CheckIn> checkIns,
  required String lang,
}) {
  final l = l10nFor(lang);
  final b = StringBuffer();
  final ids = <String>[];
  final missing = <String>[];
  b.writeln(l.tplVisitHeading('$days'));
  if (reports.isEmpty) {
    missing.add(l.tplVisitNoReports);
  } else {
    b.writeln('\n${l.tplVisitReports('${reports.length}')}');
    for (final r in reports) {
      ids.add(r.id);
      b.writeln(
        '- ${fmtDate(r.when, lang: lang)} ${r.symptom.label(l)}'
        '${r.severity != null ? ' (${severityLabel(l, r.severity)})' : ''}'
        '${r.temperatureC != null ? ' ${r.temperatureC}°C' : ''}'
        ' — ${reporterSourceLabel(l, r.reporterSource)} [${r.id}]',
      );
    }
  }
  final tx = events
      .where((e) => e.administeredAt != null || e.status == 'planned')
      .toList();
  if (tx.isEmpty) {
    missing.add(l.tplVisitNoTreatment);
  } else {
    b.writeln('\n${l.tplVisitTreatment}');
    for (final e in tx) {
      ids.add(e.id);
      b.writeln(
        '- ${e.title}: ${l.tplPlannedGiven(fmtDate(e.plannedAt, lang: lang), fmtDate(e.administeredAt, lang: lang))} [${e.id}]',
      );
    }
  }
  if (checkIns.isEmpty) missing.add(l.tplVisitNoCheckIns);
  missing.add(l.tplVisitNoExam);
  return VisitSummary(
    patientId: patientId,
    days: days,
    text: b.toString().trim(),
    source: 'template',
    sourceIds: ids,
    missing: missing,
    generatedAt: DateTime.now(),
  );
}

/// Draft subjective section from selected reports. Never invents exam
/// findings or medication administration.
String draftSubjective(List<SymptomReport> reports, String lang) {
  final l = l10nFor(lang);
  if (reports.isEmpty) return l.tplNoReportsSelected;
  return reports
      .map(
        (r) =>
            '${fmtDate(r.when, lang: lang)} [${r.id}] ${reporterSourceLabel(l, r.reporterSource)}: '
            '${r.symptom.label(l)} — "${r.freeText}"',
      )
      .join('\n');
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
