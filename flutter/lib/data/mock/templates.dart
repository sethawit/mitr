import '../../core/format.dart';
import '../models/care.dart';
import '../models/wishes.dart';
import 'care_guide_content.dart';

/// Local TEMPLATE summary (not AI). Only restates what the patient typed.
String templateWishSummary(Map<String, String> answers) {
  final lines = <String>[];
  for (final p in WishPrompt.all) {
    final a = answers[p.key]?.trim();
    if (a == null || a.isEmpty) continue;
    final label = switch (p.key) {
      'matters_most' => 'สิ่งที่สำคัญที่สุด',
      'comfort_beliefs' => 'ความสบายและความเชื่อ',
      'who_to_involve' => 'บุคคลที่อยากให้ติดต่อ/ร่วมตัดสินใจ',
      'questions_for_doctor' => 'คำถามที่อยากคุยกับแพทย์',
      'if_cannot_communicate' => 'ความประสงค์หากสื่อสารไม่ได้',
      _ => p.key,
    };
    lines.add('• $label: $a');
  }
  if (lines.isEmpty) return '';
  return 'สิ่งที่ฉันอยากให้คนสำคัญรู้\n${lines.join('\n')}';
}

/// Local draft visit summary assembled only from actual mock records.
VisitSummary templateVisitSummary({
  required String patientId,
  required int days,
  required List<SymptomReport> reports,
  required List<TreatmentEvent> events,
  required List<CheckIn> checkIns,
}) {
  final b = StringBuffer();
  final ids = <String>[];
  final missing = <String>[];
  b.writeln(
    'ร่างสรุปก่อนพบแพทย์ (TEMPLATE — ไม่ใช่ AI, ต้องตรวจทาน) ช่วง $days วัน',
  );
  if (reports.isEmpty) {
    missing.add('ไม่มีรายงานอาการในช่วงนี้');
  } else {
    b.writeln('\nอาการที่รายงาน (${reports.length} รายการ):');
    for (final r in reports) {
      ids.add(r.id);
      b.writeln(
        '- ${fmtDate(r.when)} ${r.symptom.labelTh}'
        '${r.severity != null ? ' (${severityLabels[r.severity]})' : ''}'
        '${r.temperatureC != null ? ' ${r.temperatureC}°C' : ''}'
        ' — ${reporterSourceLabels[r.reporterSource]} [${r.id}]',
      );
    }
  }
  final tx = events
      .where((e) => e.administeredAt != null || e.status == 'planned')
      .toList();
  if (tx.isEmpty) {
    missing.add('ไม่มีข้อมูลการรักษาในช่วงนี้');
  } else {
    b.writeln('\nการรักษา:');
    for (final e in tx) {
      ids.add(e.id);
      b.writeln(
        '- ${e.title}: วางแผน ${fmtDate(e.plannedAt)} / ให้จริง ${fmtDate(e.administeredAt)} [${e.id}]',
      );
    }
  }
  if (checkIns.isEmpty) missing.add('ไม่มีการเช็กอินรายวัน');
  missing.add('ไม่มีผลตรวจร่างกาย — ระบบไม่สร้างผลตรวจขึ้นเอง');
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
String draftSubjective(List<SymptomReport> reports) {
  if (reports.isEmpty) return 'ยังไม่ได้เลือกรายงานอาการ';
  return reports
      .map(
        (r) =>
            '${fmtDate(r.when)} [${r.id}] ${reporterSourceLabels[r.reporterSource]}: '
            '${r.symptom.labelTh} — "${r.freeText}"',
      )
      .join('\n');
}

GuideAnswer keywordGuideAnswer(String question) {
  final q = question.toLowerCase();
  CareGuideArticle? best;
  var bestScore = 0;
  for (final a in careGuideArticles) {
    final score = a.keywords.where((k) => q.contains(k.toLowerCase())).length;
    if (score > bestScore) {
      bestScore = score;
      best = a;
    }
  }
  if (best == null) {
    return const GuideAnswer(
      text:
          'ยังไม่พบเนื้อหาที่ตรงกับคำถามนี้ในคู่มือ กรุณาสอบถามทีมรักษาของคุณ (Please ask your care team.)',
    );
  }
  return GuideAnswer(
    text: best.body,
    sourceArticleId: best.id,
    sourceTitle: best.title,
  );
}
