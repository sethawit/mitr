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

class ClinicPatientsScreen extends ConsumerWidget {
  const ClinicPatientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roster = ref.watch(rosterProvider);
    return DemoScaffold(
      title: 'รายชื่อผู้ป่วย (DEMO)',
      maxWidth: 1200,
      children: [
        const InfoBanner(monitoringDisclaimer, icon: Icons.schedule),
        AsyncBody(
          value: roster,
          builder: (list) => list.isEmpty
              ? const EmptyState('ไม่มีผู้ป่วย')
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
                                        'การแจ้งเตือน ${i.openAlerts}',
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
                                  'เช็กอินล่าสุด',
                                  i.lastCheckInAt == null
                                      ? null
                                      : '${checkInLabels[i.lastCheckInStatus]} • ${fmtDateTime(i.lastCheckInAt)}',
                                ),
                                KeyValueRow(
                                  'รายงานอาการ 7 วัน',
                                  '${i.symptomReports7d} รายการ',
                                ),
                                KeyValueRow(
                                  'การรักษาล่าสุด',
                                  i.lastTreatment == null
                                      ? null
                                      : '${i.lastTreatment} • ${fmtDate(i.lastTreatmentAt)}',
                                ),
                                KeyValueRow(
                                  'นัดครั้งถัดไป',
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
