import '../../data/models/care.dart';

/// DEMO-ONLY deterministic examples. Not a validated triage system and not
/// comprehensive. FastAPI will own clinical rule decisions in remote mode.
class RedFlag {
  const RedFlag({
    required this.ruleId,
    required this.severity,
    required this.instruction,
  });

  final String ruleId;
  final String severity;
  final String instruction;
}

const monitoringDisclaimer =
    'แอปนี้ไม่ได้มีเจ้าหน้าที่เฝ้าดูตลอด 24 ชั่วโมง หากฉุกเฉินให้โทร 1669 หรือไปห้องฉุกเฉินที่ใกล้ที่สุด '
    '(Not monitored 24/7. Seek urgent care in emergencies.)';

RedFlag? evaluateRedFlag(SymptomReport report, {required bool onChemotherapy}) {
  if (report.symptom == SymptomType.dyspnea && report.severity == 'severe') {
    return const RedFlag(
      ruleId: 'demo_severe_dyspnea',
      severity: 'emergency',
      instruction:
          'หายใจลำบากรุนแรง: โทร 1669 หรือไปห้องฉุกเฉินทันที (Seek emergency care now)',
    );
  }
  final t = report.temperatureC;
  if (t != null && t >= 38.0 && onChemotherapy) {
    return const RedFlag(
      ruleId: 'demo_fever_38_chemo',
      severity: 'high',
      instruction:
          'มีไข้ ≥ 38°C ระหว่างได้รับเคมีบำบัด: ติดต่อทีมรักษามะเร็งของคุณทันที (Contact your oncology team immediately)',
    );
  }
  return null;
}
