import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/responsive_grid.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

class ClinicPatientsScreen extends ConsumerWidget {
  const ClinicPatientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final roster = ref.watch(rosterProvider);
    return DemoScaffold(
      title: tr.rosterTitle,
      maxWidth: 1200,
      children: [
        InfoBanner(tr.monitoringDisclaimer, icon: Icons.schedule),
        AsyncBody(
          value: roster,
          builder: (list) => list.isEmpty
              ? EmptyState(tr.noPatients)
              : ResponsiveGrid(
                  children: [
                    for (final i in list)
                      Card(
                        child: InkWell(
                          key: Key('roster-${i.patient.id}'),
                          borderRadius: BorderRadius.circular(16),
                          onTap: () =>
                              context.go('/clinic/patients/${i.patient.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        i.patient.displayName,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                    ),
                                    if (i.openAlerts > 0)
                                      StatusChip(
                                        tr.alertsCount('${i.openAlerts}'),
                                        color: AppColors.warning,
                                      ),
                                  ],
                                ),
                                Text(
                                  '${i.patient.demoHn} • ${i.patient.diagnosis ?? ''}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 8),
                                KeyValueRow(
                                  tr.lastCheckIn,
                                  i.lastCheckInAt == null
                                      ? null
                                      : '${checkInLabel(tr, i.lastCheckInStatus)} • ${fmtDateTime(i.lastCheckInAt)}',
                                ),
                                KeyValueRow(
                                  tr.symptomReports7d,
                                  tr.itemsCount('${i.symptomReports7d}'),
                                ),
                                KeyValueRow(
                                  tr.lastTreatment,
                                  i.lastTreatment == null
                                      ? null
                                      : '${i.lastTreatment} • ${fmtDate(i.lastTreatmentAt)}',
                                ),
                                KeyValueRow(
                                  tr.nextVisit,
                                  fmtDate(i.patient.nextVisitAt),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
