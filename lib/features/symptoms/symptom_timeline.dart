import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/models/care.dart';
import '../../data/models/people.dart';
import '../../theme/app_theme.dart';

/// Repeated-symptom tracker with a very simple trend indicator.
class SymptomTrendSummary extends StatelessWidget {
  const SymptomTrendSummary({super.key, required this.reports});

  final List<SymptomReport> reports;

  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) return const SizedBox.shrink();
    final byType = <SymptomType, List<SymptomReport>>{};
    for (final r in reports) {
      byType.putIfAbsent(r.symptom, () => []).add(r);
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in byType.entries)
          Chip(
            avatar: Icon(_trendIcon(e.value.first.trend), size: 18),
            label: Text('${e.key.labelTh} ×${e.value.length}'),
          ),
      ],
    );
  }

  static IconData _trendIcon(String? t) => switch (t) {
    'worse' => Icons.trending_up,
    'better' => Icons.trending_down,
    _ => Icons.trending_flat,
  };
}

/// Symptom reports interleaved with treatment annotations, with reporter
/// attribution always visible.
class SymptomTimeline extends StatelessWidget {
  const SymptomTimeline({
    super.key,
    required this.reports,
    this.treatment = const [],
    this.selectable = false,
    this.selected = const {},
    this.onToggle,
  });

  final List<SymptomReport> reports;
  final List<TreatmentEvent> treatment;
  final bool selectable;
  final Set<String> selected;
  final ValueChanged<String>? onToggle;

  @override
  Widget build(BuildContext context) {
    final items = <(DateTime, Widget)>[
      for (final r in reports) (r.when, _reportTile(context, r)),
      for (final t in treatment)
        (
          t.when,
          ListTile(
            dense: true,
            leading: const Icon(Icons.medication, color: AppColors.seed),
            title: Text(t.title),
            subtitle: Text(
              '${treatmentTypeLabels[t.type] ?? t.type} • ${t.administeredAt != null ? 'ให้จริง ${fmtDate(t.administeredAt)}' : 'วางแผน ${fmtDate(t.plannedAt)}'}',
            ),
          ),
        ),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('ไม่มีรายการในช่วงเวลานี้', textAlign: TextAlign.center),
      );
    }
    return Column(children: [for (final i in items) i.$2]);
  }

  Widget _reportTile(BuildContext context, SymptomReport r) {
    final caregiver = r.reporterRole == UserRole.caregiver;
    final sub = [
      '${fmtDateTime(r.when)} • ${reporterSourceLabels[r.reporterSource]} (${r.reporterName})',
      if (r.severity != null) 'ความรุนแรง: ${severityLabels[r.severity]}',
      if (r.trend != null) 'แนวโน้ม: ${trendLabels[r.trend]}',
      if (r.temperatureC != null) 'อุณหภูมิ ${r.temperatureC}°C',
      '"${r.freeText}"',
    ].join('\n');
    final leading = Icon(
      caregiver ? Icons.family_restroom : Icons.person,
      color: caregiver ? AppColors.inkMuted : AppColors.accent,
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: selectable
          ? CheckboxListTile(
              key: Key('select-${r.id}'),
              value: selected.contains(r.id),
              onChanged: (_) => onToggle?.call(r.id),
              secondary: leading,
              title: Text('${r.symptom.labelTh}  [${r.id}]'),
              subtitle: Text(sub),
            )
          : ListTile(
              leading: leading,
              title: Text(r.symptom.labelTh),
              subtitle: Text(sub),
              isThreeLine: true,
              trailing: r.needHelp
                  ? const Icon(Icons.support_agent, color: AppColors.warning)
                  : null,
            ),
    );
  }
}
