import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/red_flag_rules.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/responsive_grid.dart';
import '../../data/models/care.dart';
import '../../theme/app_theme.dart';
import '../symptoms/symptom_timeline.dart';
import '../treatment/treatment_timeline_view.dart';
import '../wishes/what_matters_card.dart';
import '../../l10n/l10n.dart';

class ClinicPatientDetailScreen extends ConsumerStatefulWidget {
  const ClinicPatientDetailScreen({super.key, required this.patientId});

  final String patientId;

  @override
  ConsumerState<ClinicPatientDetailScreen> createState() =>
      _ClinicPatientDetailScreenState();
}

class _ClinicPatientDetailScreenState
    extends ConsumerState<ClinicPatientDetailScreen> {
  AppLocalizations get tr => context.l10n;

  int _days = 90;
  bool _showTreatment = false;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final pid = widget.patientId;
    final patient = ref.watch(patientProvider(pid));
    final reports = ref.watch(symptomsProvider((patientId: pid, days: _days)));
    final timeline = ref.watch(timelineProvider(pid));
    final labs = ref.watch(labsProvider(pid));
    final alerts = ref.watch(alertsProvider(pid));
    final summary = ref.watch(
      visitSummaryProvider((patientId: pid, days: _days)),
    );
    final from = DateTime.now().subtract(Duration(days: _days));

    return DemoScaffold(
      title: tr.patientDetail,
      maxWidth: 1200,
      actions: [
        IconButton(
          tooltip: tr.exportSummary,
          icon: const Icon(Icons.ios_share),
          onPressed: () => showTreatmentExport(context, ref, pid),
        ),
      ],
      children: [
        AsyncBody(
          value: patient,
          builder: (p) => SectionCard(
            title: p.displayName,
            icon: Icons.person_outline,
            subtitle: '${p.demoHn} • ${tr.ageYears('${p.age ?? '—'}')}',
            child: Column(
              children: [
                KeyValueRow(
                  tr.diagnosis,
                  '${p.diagnosis ?? '—'} ${p.stage ?? ''}',
                ),
                KeyValueRow(tr.regimen, p.regimen),
                KeyValueRow(tr.nextVisitShort, fmtDateTime(p.nextVisitAt)),
              ],
            ),
          ),
        ),
        ResponsiveGrid(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WhatMattersCard(patientId: pid),
                const SizedBox(height: 4),
                Text(
                  tr.clinicWishesNote,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            SectionCard(
              title: tr.patientAlerts,
              icon: Icons.notifications_outlined,
              trailing: TextButton(
                onPressed: () => context.go('/clinic/alerts'),
                child: Text(tr.alertInbox),
              ),
              child: AsyncBody(
                value: alerts,
                builder: (list) {
                  final open = list.where((a) => a.isOpen).toList();
                  return open.isEmpty
                      ? Text(tr.noOpenAlerts)
                      : Column(
                          children: [
                            for (final a in open)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.warning_amber,
                                  color: AppColors.warning,
                                ),
                                title: Text(alertText(tr, a)),
                                subtitle: Text(
                                  '${alertStatusLabel(tr, a.status)} • ${fmtDateTime(a.createdAt)}',
                                ),
                              ),
                          ],
                        );
                },
              ),
            ),
            SectionCard(
              title: tr.medLabMonitoring,
              icon: Icons.fact_check_outlined,
              subtitle: tr.medLabMonitoringSubtitle,
              child: AsyncBody(
                value: timeline,
                builder: (events) {
                  final flagged = events
                      .where(
                        (e) => ['adr', 'delay', 'dose_change'].contains(e.type),
                      )
                      .toList();
                  final lowLabs = (labs.value ?? const <LabResult>[])
                      .where((l) => l.flag != null)
                      .toList();
                  final next =
                      events.where((e) => e.status == 'planned').toList()
                        ..sort((a, b) => a.when.compareTo(b.when));
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final e in flagged)
                        Text(
                          '• ${fmtDate(e.when)} ${e.title} [${sourceLabels[e.source]}]',
                        ),
                      for (final l in lowLabs)
                        Text(
                          '• ${fmtDate(l.measuredAt)} ${l.name} ${l.value} ${l.unit} (${l.flag}) — ${tr.pendingReview}',
                        ),
                      if (next.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          tr.nextFollowUp(
                            next.first.title,
                            fmtDate(next.first.plannedAt),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            SectionCard(
              key: const Key('visit-summary'),
              title: tr.visitSummary,
              icon: Icons.summarize_outlined,
              child: AsyncBody(
                value: summary,
                builder: (s) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StatusChip(
                      s.source == 'ai'
                          ? tr.summaryFromAi
                          : tr.localTemplateDraft,
                    ),
                    const SizedBox(height: 8),
                    SelectableText(s.text),
                    if (s.missing.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        tr.missingData(s.missing.join(' • ')),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    Text(
                      tr.sources(s.sourceIds.join(', ')),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        RangeSelector(days: _days, onChanged: (d) => setState(() => _days = d)),
        SectionCard(
          title: tr.symptomTimelineWithTx('$_days'),
          icon: Icons.timeline,
          trailing: FilledButton.tonalIcon(
            key: const Key('draft-note'),
            onPressed: () => context.go('/clinic/notes?patientId=$pid'),
            icon: const Icon(Icons.description_outlined),
            label: Text(tr.draftNursingNote),
          ),
          child: AsyncBody(
            value: reports,
            builder: (list) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SymptomTrendSummary(reports: list),
                const SizedBox(height: 8),
                SymptomTimeline(
                  reports: list,
                  treatment: (timeline.value ?? const [])
                      .where(
                        (e) =>
                            e.when.isAfter(from) &&
                            [
                              'chemotherapy',
                              'radiotherapy',
                              'targeted',
                            ].contains(e.type),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => setState(() => _showTreatment = !_showTreatment),
          icon: Icon(_showTreatment ? Icons.expand_less : Icons.expand_more),
          label: Text(
            _showTreatment ? tr.hideFullTimeline : tr.showFullTimeline,
          ),
        ),
        if (_showTreatment) TreatmentTimelineView(patientId: pid),
      ],
    );
  }
}
