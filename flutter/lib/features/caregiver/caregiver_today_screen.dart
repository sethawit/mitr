import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/demo/red_flag_rules.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/responsive_grid.dart';
import '../../data/models/care.dart';
import '../../theme/app_theme.dart';
import '../symptoms/symptom_timeline.dart';

/// Caregiver "Today" — also the responsive caregiver dashboard on Web.
class CaregiverTodayScreen extends ConsumerWidget {
  const CaregiverTodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    final checkIns = ref.watch(checkInsProvider(pid));
    final recent = ref.watch(symptomsProvider((patientId: pid, days: 7)));
    final tasks = ref.watch(tasksProvider(pid));
    final timeline = ref.watch(timelineProvider(pid));

    return DemoScaffold(
      title: 'วันนี้',
      maxWidth: 1200,
      children: [
        AsyncBody(
          value: patient,
          builder: (p) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'ผู้ป่วยที่คุณดูแล: ${p.displayName}',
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
                    title: const Text(
                      'ได้รับการยืนยันการเสียชีวิต (SIMULATED)',
                    ),
                    subtitle: Text(
                      '${fmtDateTime(p.deathVerifiedAt)} — ดูรายการสิ่งที่ต้องทำสำหรับครอบครัว',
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
              title: 'การเช็กอินล่าสุด',
              icon: Icons.wb_sunny_outlined,
              child: AsyncBody(
                value: checkIns,
                builder: (list) => list.isEmpty
                    ? const Text('ยังไม่มีการเช็กอิน')
                    : Column(
                        children: [
                          for (final c in list.take(3))
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(checkInLabels[c.status] ?? c.status),
                              subtitle: Text(
                                '${fmtDateTime(c.recordedAt)} • โดย${c.reporterRole.labelTh}'
                                '${c.note == null ? '' : '\n${c.note}'}',
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            SectionCard(
              title: 'คำเตือนจากอาการ (DEMO)',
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
                        if (flagged.isEmpty)
                          const Text(
                            'ไม่มีอาการที่เข้าเงื่อนไขเตือนใน 7 วันที่ผ่านมา',
                          ),
                        for (final (r, f) in flagged)
                          InfoBanner(
                            '${fmtDateTime(r.when)} ${r.symptom.labelTh}: ${f.instruction}',
                            icon: Icons.warning,
                            color: AppColors.warning,
                          ),
                        const SizedBox(height: 8),
                        Text(
                          monitoringDisclaimer,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            SectionCard(
              title: 'งานดูแลที่บ้านวันนี้',
              icon: Icons.checklist,
              trailing: TextButton(
                onPressed: () => context.go('/caregiver/tasks'),
                child: const Text('เปิดรายการ'),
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
                      Text('เสร็จแล้ว $done จาก ${daily.length} รายการ'),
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
              title: 'การรักษาที่จะถึง',
              icon: Icons.event_outlined,
              child: AsyncBody(
                value: timeline,
                builder: (list) {
                  final next = list.where((e) => e.status == 'planned').toList()
                    ..sort((a, b) => a.when.compareTo(b.when));
                  return next.isEmpty
                      ? const Text('ไม่มีนัดที่วางแผนไว้')
                      : Column(
                          children: [
                            for (final e in next.take(3))
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.schedule),
                                title: Text(e.title),
                                subtitle: Text(
                                  'วางแผน ${fmtDate(e.plannedAt)} (${relativeDays(e.when)})',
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
          title: 'ไทม์ไลน์อาการ 7 วัน',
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
