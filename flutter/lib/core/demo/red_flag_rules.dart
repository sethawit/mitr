import '../../data/models/care.dart';
import '../../l10n/app_localizations.dart';

/// DEMO-ONLY deterministic examples. Not a validated triage system and not
/// comprehensive. FastAPI will own clinical rule decisions in remote mode.
class RedFlag {
  const RedFlag({required this.ruleId, required this.severity});

  final String ruleId;
  final String severity;

  String instruction(AppLocalizations l) =>
      redFlagInstruction(l, ruleId) ?? ruleId;
}

/// Localized instruction for a known demo rule, or null for unknown rules
/// (e.g. ones created by FastAPI).
String? redFlagInstruction(AppLocalizations l, String ruleId) =>
    switch (ruleId) {
      'demo_severe_dyspnea' => l.redFlagDyspnea,
      'demo_fever_38_chemo' => l.redFlagFever,
      'checkin_need_help' => l.redFlagNeedHelp,
      _ => null,
    };

/// Alert headline in the viewer's language for known demo rules; falls back
/// to the stored message (e.g. alerts created by FastAPI).
String alertText(AppLocalizations l, Alert a) =>
    redFlagInstruction(l, a.ruleId) ?? a.message;

RedFlag? evaluateRedFlag(SymptomReport report, {required bool onChemotherapy}) {
  if (report.symptom == SymptomType.dyspnea && report.severity == 'severe') {
    return const RedFlag(ruleId: 'demo_severe_dyspnea', severity: 'emergency');
  }
  final t = report.temperatureC;
  if (t != null && t >= 38.0 && onChemotherapy) {
    return const RedFlag(ruleId: 'demo_fever_38_chemo', severity: 'high');
  }
  return null;
}
