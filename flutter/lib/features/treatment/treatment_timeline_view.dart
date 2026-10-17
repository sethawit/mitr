import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../data/models/people.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

Map<String, String> _filters(AppLocalizations tr) => {
  'all': tr.filterAll,
  'chemotherapy': tr.txChemotherapy,
  'radiotherapy': tr.txRadiotherapy,
  'targeted': tr.txTargeted,
  'symptoms': tr.navSymptoms,
  'labs': tr.labs,
};

/// One combined, READ-ONLY treatment timeline: administered/planned meds,
/// cycles, supportive meds, labs, symptoms, ADR labels, delays and dose
/// history. No dose calculation or treatment approval.
class TreatmentTimelineView extends ConsumerStatefulWidget {
  const TreatmentTimelineView({super.key, required this.patientId});

  final String patientId;

  @override
  ConsumerState<TreatmentTimelineView> createState() =>
      _TreatmentTimelineViewState();
}

class _TreatmentTimelineViewState extends ConsumerState<TreatmentTimelineView> {
  AppLocalizations get tr => context.l10n;

  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final pid = widget.patientId;
    final patient = ref.watch(patientProvider(pid));
    final events = ref.watch(timelineProvider(pid));
    final labs = ref.watch(labsProvider(pid));
    final symptoms = ref.watch(symptomsProvider((patientId: pid, days: null)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AsyncBody(
          value: patient,
          builder: (p) => AsyncBody(
            value: events,
            builder: (list) => _Overview(patient: p, events: list),
          ),
        ),
        const SizedBox(height: 12),
        AsyncBody(
          value: labs,
          builder: (l) => _LabPanel(labs: l),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in _filters(tr).entries)
              FilterChip(
                key: Key('tx-filter-${e.key}'),
                label: Text(e.value),
                selected: _filter == e.key,
                onSelected: (_) => setState(() => _filter = e.key),
              ),
          ],
        ),
        const SizedBox(height: 8),
        AsyncBody(
          value: events,
          builder: (list) {
            final labList = labs.value ?? const <LabResult>[];
            final symList = symptoms.value ?? const <SymptomReport>[];
            final rows = <(DateTime, Widget)>[];
            if (_filter != 'symptoms' && _filter != 'labs') {
              for (final e in list) {
                if (_filter != 'all' && e.type != _filter) continue;
                rows.add((e.when, _eventTile(context, e, labList, symList)));
              }
            }
            if (_filter == 'all' || _filter == 'labs') {
              for (final l in labList) {
                rows.add((
                  l.measuredAt,
                  ListTile(
                    leading: const Icon(Icons.science_outlined),
                    title: Text('${l.name} ${l.value} ${l.unit}'),
                    subtitle: Text(
                      '${fmtDate(l.measuredAt)} • ${tr.referenceRange(l.referenceRange ?? '—')}',
                    ),
                    trailing: l.flag == null
                        ? const StatusChip('Mock FHIR')
                        : StatusChip(
                            l.flag == 'low' ? tr.low : tr.high,
                            color: AppColors.warning,
                          ),
                  ),
                ));
              }
            }
            if (_filter == 'all' || _filter == 'symptoms') {
              for (final s in symList) {
                rows.add((
                  s.when,
                  ListTile(
                    leading: Icon(
                      s.reporterRole == UserRole.caregiver
                          ? Icons.family_restroom
                          : Icons.person,
                    ),
                    title: Text(tr.symptomValue(s.symptom.label(tr))),
                    subtitle: Text(
                      '${fmtDate(s.when)} • ${reporterSourceLabel(tr, s.reporterSource)}',
                    ),
                    trailing: StatusChip(
                      s.reporterRole == UserRole.caregiver
                          ? 'Caregiver reported'
                          : 'Patient reported',
                    ),
                  ),
                ));
              }
            }
            rows.sort((a, b) => b.$1.compareTo(a.$1));
            if (rows.isEmpty) {
              return EmptyState(tr.nothingForFilter);
            }
            return Card(child: Column(children: [for (final r in rows) r.$2]));
          },
        ),
      ],
    );
  }

  Widget _eventTile(
    BuildContext context,
    TreatmentEvent e,
    List<LabResult> labs,
    List<SymptomReport> symptoms,
  ) {
    final planned = e.status == 'planned';
    return ListTile(
      key: Key('tx-${e.id}'),
      leading: Icon(
        _icon(e.type),
        color: planned ? AppColors.inkFaint : AppColors.accent,
      ),
      title: Text(e.title),
      subtitle: Text(
        [
          treatmentTypeLabel(tr, e.type),
          if (e.plannedAt != null) tr.plannedDate(fmtDate(e.plannedAt)),
          if (e.administeredAt != null) tr.givenOn(fmtDate(e.administeredAt)),
        ].join(' • '),
      ),
      trailing: StatusChip(sourceLabels[e.source] ?? e.source),
      onTap: () => _showDetail(context, e, labs, symptoms),
    );
  }

  static IconData _icon(String type) => switch (type) {
    'chemotherapy' => Icons.vaccines_outlined,
    'radiotherapy' => Icons.flare_outlined,
    'targeted' => Icons.my_location,
    'supportive_med' => Icons.medication_outlined,
    'adr' => Icons.report_gmailerrorred,
    'delay' => Icons.pause_circle_outline,
    'dose_change' => Icons.tune,
    'visit' => Icons.local_hospital_outlined,
    _ => Icons.circle_outlined,
  };

  void _showDetail(
    BuildContext context,
    TreatmentEvent e,
    List<LabResult> labs,
    List<SymptomReport> symptoms,
  ) {
    bool near(DateTime d) => d.difference(e.when).inDays.abs() <= 7;
    final relLabs = labs.where((l) => near(l.measuredAt)).toList();
    final relSym = symptoms.where((s) => near(s.when)).toList();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(16),
          children: [
            Text(e.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                StatusChip(sourceLabels[e.source] ?? e.source),
                StatusChip(e.status),
              ],
            ),
            const SizedBox(height: 12),
            KeyValueRow(tr.type, treatmentTypeLabel(tr, e.type)),
            KeyValueRow(tr.cycle, e.cycle?.toString()),
            KeyValueRow(tr.plannedDateLabel, fmtDate(e.plannedAt)),
            KeyValueRow(tr.givenDateLabel, fmtDate(e.administeredAt)),
            if (e.plannedAt != null && e.administeredAt != null)
              KeyValueRow(
                tr.diffFromPlan,
                tr.daysN(
                  '${e.administeredAt!.difference(e.plannedAt!).inDays}',
                ),
              ),
            KeyValueRow(tr.dose, e.dose),
            KeyValueRow(tr.details, e.details),
            const Divider(),
            Text(tr.nearbyLabs, style: Theme.of(context).textTheme.titleSmall),
            if (relLabs.isEmpty) const Text('—'),
            for (final l in relLabs)
              Text(
                '${fmtDate(l.measuredAt)} ${l.name} ${l.value} ${l.unit}${l.flag != null ? ' (${l.flag})' : ''}',
              ),
            const SizedBox(height: 8),
            Text(
              tr.nearbySymptoms,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (relSym.isEmpty) const Text('—'),
            for (final s in relSym)
              Text(
                '${fmtDate(s.when)} ${s.symptom.label(tr)} — ${reporterSourceLabel(tr, s.reporterSource)}',
              ),
            const SizedBox(height: 12),
            InfoBanner(tr.readOnlyNoDose),
          ],
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.patient, required this.events});

  final PatientSummary patient;
  final List<TreatmentEvent> events;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final now = DateTime.now();
    const main = ['chemotherapy', 'radiotherapy', 'targeted'];
    final given =
        events
            .where(
              (e) =>
                  main.contains(e.type) &&
                  e.administeredAt != null &&
                  e.administeredAt!.isBefore(now),
            )
            .toList()
          ..sort((a, b) => b.administeredAt!.compareTo(a.administeredAt!));
    final next =
        events
            .where((e) => main.contains(e.type) && e.status == 'planned')
            .toList()
          ..sort((a, b) => a.when.compareTo(b.when));
    return SectionCard(
      title: tr.treatmentOverview,
      icon: Icons.medical_information_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeyValueRow(tr.diagnosis, patient.diagnosis),
          KeyValueRow(tr.stage, patient.stage ?? tr.unknown),
          KeyValueRow(
            tr.treatmentType,
            treatmentTypeLabel(tr, patient.treatmentType),
          ),
          KeyValueRow(tr.regimenCycle, patient.regimen),
          KeyValueRow(
            tr.lastGiven,
            given.isEmpty
                ? null
                : '${given.first.title} • ${fmtDate(given.first.administeredAt)}',
          ),
          KeyValueRow(
            tr.nextPlanned,
            next.isEmpty
                ? null
                : '${next.first.title} • ${fmtDate(next.first.plannedAt)}',
          ),
        ],
      ),
    );
  }
}

class _LabPanel extends StatelessWidget {
  const _LabPanel({required this.labs});

  final List<LabResult> labs;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final anc = labs.where((l) => l.name == 'ANC').toList();
    if (anc.isEmpty) return const SizedBox.shrink();
    final max = anc.map((l) => l.value).reduce((a, b) => a > b ? a : b);
    return SectionCard(
      title: tr.ancTrend,
      icon: Icons.bar_chart,
      subtitle: tr.referenceRange(
        '${anc.first.referenceRange} ${anc.first.unit}',
      ),
      child: SizedBox(
        height: 136,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final l in anc)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${l.value}', style: const TextStyle(fontSize: 11)),
                      Container(
                        height: 70 * l.value / max,
                        decoration: BoxDecoration(
                          color: l.flag == 'low'
                              ? AppColors.warning
                              : AppColors.seed,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        fmtDate(l.measuredAt).split(' ').take(2).join(' '),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Builds a readable plain-text summary and offers copy-to-clipboard.
Future<void> showTreatmentExport(
  BuildContext context,
  WidgetRef ref,
  String patientId,
) async {
  final patient = ref.read(patientProvider(patientId)).value;
  final events = ref.read(timelineProvider(patientId)).value ?? const [];
  final symptoms =
      ref.read(symptomsProvider((patientId: patientId, days: 90))).value ??
      const [];
  final tr = context.l10n;
  final b = StringBuffer()
    ..writeln(tr.exportHeading)
    ..writeln(tr.generatedAt(fmtDateTime(DateTime.now())))
    ..writeln();
  if (patient != null) {
    b.writeln(tr.exportPatient(patient.displayName, '${patient.demoHn}'));
    b.writeln(
      tr.exportDiagnosis('${patient.diagnosis ?? '—'} ${patient.stage ?? ''}'),
    );
    b.writeln(tr.exportRegimen(patient.regimen ?? '—'));
    b.writeln();
  }
  b.writeln(tr.exportTimeline);
  for (final e in [...events]..sort((a, b) => a.when.compareTo(b.when))) {
    b.writeln(
      '- ${e.title} | ${tr.plannedDate(fmtDate(e.plannedAt))} | ${tr.givenOn(fmtDate(e.administeredAt))} | ${sourceLabels[e.source] ?? e.source}',
    );
  }
  b.writeln();
  b.writeln(tr.exportSymptoms90);
  for (final s in symptoms) {
    b.writeln(
      '- ${fmtDate(s.when)} ${s.symptom.label(tr)} (${reporterSourceLabel(tr, s.reporterSource)}): ${s.freeText}',
    );
  }
  final text = b.toString();
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tr.exportTitle),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(child: SelectableText(text)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr.close),
        ),
        FilledButton.icon(
          key: const Key('export-copy'),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: text));
            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(tr.copiedSummary)));
            }
          },
          icon: const Icon(Icons.copy),
          label: Text(tr.copyToShare),
        ),
      ],
    ),
  );
}
