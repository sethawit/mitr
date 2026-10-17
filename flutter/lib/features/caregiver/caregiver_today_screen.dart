import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/demo/red_flag_rules.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/responsive_grid.dart';
import '../../theme/app_theme.dart';
import '../symptoms/symptom_timeline.dart';
import '../../l10n/l10n.dart';

/// Caregiver "Today" — also the responsive caregiver dashboard on Web.
class CaregiverTodayScreen extends ConsumerWidget {
  const CaregiverTodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    final checkIns = ref.watch(checkInsProvider(pid));
    final recent = ref.watch(symptomsProvider((patientId: pid, days: 7)));
    final tasks = ref.watch(tasksProvider(pid));
    final timeline = ref.watch(timelineProvider(pid));

    return DemoScaffold(
      title: tr.navToday,
      maxWidth: 1200,
      children: [
        AsyncBody(
          value: patient,
          builder: (p) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr.patientYouCareFor(p.displayName),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (p.deathVerifiedAt != null) ...[
                const SizedBox(height: 8),
                Card(
                  color: AppColors.wishesSoft,
                  child: ListTile(
                    key: const Key('after-death-banner'),
                    leading: const Icon(
                      Icons.volunteer_activism,
                      color: AppColors.wishes,
                    ),
                    title: Text(tr.deathBannerTitle),
                    subtitle: Text(
                      tr.deathBannerSubtitle(fmtDateTime(p.deathVerifiedAt)),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/caregiver/after-death'),
                  ),
                ),
              ],
            ],
          ),
        ),
        ResponsiveGrid(
          children: [
            SectionCard(
              title: tr.latestCheckIns,
              icon: Icons.wb_sunny_outlined,
              child: AsyncBody(
                value: checkIns,
                builder: (list) => list.isEmpty
                    ? Text(tr.noCheckIns)
                    : Column(
                        children: [
                          for (final c in list.take(3))
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(checkInLabel(tr, c.status)),
                              subtitle: Text(
                                '${fmtDateTime(c.recordedAt)} • ${tr.byRole(c.reporterRole.label(tr))}'
                                '${c.note == null ? '' : '\n${c.note}'}',
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            SectionCard(
              title: tr.symptomWarnings,
              icon: Icons.warning_amber,
              child: AsyncBody(
                value: patient,
                builder: (p) => AsyncBody(
                  value: recent,
                  builder: (list) {
                    final flagged = [
                      for (final r in list)
                        if (evaluateRedFlag(r, onChemotherapy: p.onChemotherapy)
                            case final f?)
                          (r, f),
                    ];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (flagged.isEmpty) Text(tr.noWarnings7d),
                        for (final (r, f) in flagged)
                          InfoBanner(
                            '${fmtDateTime(r.when)} ${r.symptom.label(tr)}: ${f.instruction(tr)}',
                            icon: Icons.warning,
                            color: AppColors.warning,
                          ),
                        const SizedBox(height: 8),
                        Text(
                          tr.monitoringDisclaimer,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            SectionCard(
              title: tr.homeCareToday,
              icon: Icons.checklist,
              trailing: TextButton(
                onPressed: () => context.go('/caregiver/tasks'),
                child: Text(tr.openList),
              ),
              child: AsyncBody(
                value: tasks,
                builder: (list) {
                  final daily = list
                      .where((t) => t.category == 'daily_care')
                      .toList();
                  final done = daily.where((t) => t.isComplete).length;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(tr.doneNofM('$done', '${daily.length}')),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: daily.isEmpty ? 0 : done / daily.length,
                      ),
                    ],
                  );
                },
              ),
            ),
            SectionCard(
              title: tr.upcomingTreatment,
              icon: Icons.event_outlined,
              child: AsyncBody(
                value: timeline,
                builder: (list) {
                  final next = list.where((e) => e.status == 'planned').toList()
                    ..sort((a, b) => a.when.compareTo(b.when));
                  return next.isEmpty
                      ? Text(tr.noPlannedVisits)
                      : Column(
                          children: [
                            for (final e in next.take(3))
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.schedule),
                                title: Text(e.title),
                                subtitle: Text(
                                  tr.plannedOn(
                                    fmtDate(e.plannedAt),
                                    relativeDays(e.when),
                                  ),
                                ),
                              ),
                          ],
                        );
                },
              ),
            ),
          ],
        ),
        SectionCard(
          title: tr.symptomTimeline7d,
          icon: Icons.timeline,
          child: AsyncBody(
            value: recent,
            builder: (list) => SymptomTimeline(reports: list),
          ),
        ),
      ],
    );
  }
}
