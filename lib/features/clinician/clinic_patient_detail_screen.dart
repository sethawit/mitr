import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/responsive_grid.dart';
import '../../data/models/care.dart';
import '../../theme/app_theme.dart';
import '../symptoms/symptom_timeline.dart';
import '../treatment/treatment_timeline_view.dart';
import '../wishes/what_matters_card.dart';

class ClinicPatientDetailScreen extends ConsumerStatefulWidget {
  const ClinicPatientDetailScreen({super.key, required this.patientId});

  final String patientId;

  @override
  ConsumerState<ClinicPatientDetailScreen> createState() =>
      _ClinicPatientDetailScreenState();
}

class _ClinicPatientDetailScreenState
    extends ConsumerState<ClinicPatientDetailScreen> {
  int _days = 90;
  bool _showTreatment = false;

  @override
  Widget build(BuildContext context) {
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
      title: 'ข้อมูลผู้ป่วย',
      maxWidth: 1200,
      actions: [
        IconButton(
          tooltip: 'ส่งออกสรุป',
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
            subtitle: '${p.demoHn} • อายุ ${p.age ?? '—'} ปี',
            child: Column(
              children: [
                KeyValueRow(
                  'การวินิจฉัย',
                  '${p.diagnosis ?? '—'} ${p.stage ?? ''}',
                ),
                KeyValueRow('สูตรการรักษา', p.regimen),
                KeyValueRow('นัดถัดไป', fmtDateTime(p.nextVisitAt)),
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
                  'แสดงเฉพาะความประสงค์การดูแลที่ผู้ป่วยอนุญาตให้ทีมรักษา '
                  'ความประสงค์งานศพ ประกัน และเอกสารมรดกถูกซ่อน',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            SectionCard(
              title: 'การแจ้งเตือนของผู้ป่วยนี้',
              icon: Icons.notifications_outlined,
              trailing: TextButton(
                onPressed: () => context.go('/clinic/alerts'),
                child: const Text('กล่องแจ้งเตือน'),
              ),
              child: AsyncBody(
                value: alerts,
                builder: (list) {
                  final open = list.where((a) => a.isOpen).toList();
                  return open.isEmpty
                      ? const Text('ไม่มีการแจ้งเตือนที่เปิดอยู่')
                      : Column(
                          children: [
                            for (final a in open)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.warning_amber,
                                  color: AppColors.warning,
                                ),
                                title: Text(a.message),
                                subtitle: Text(
                                  '${alertStatusLabels[a.status]} • ${fmtDateTime(a.createdAt)}',
                                ),
                              ),
                          ],
                        );
                },
              ),
            ),
            SectionCard(
              title: 'ติดตามยาและผลแล็บ',
              icon: Icons.fact_check_outlined,
              subtitle:
                  'รายการที่ถูกทำเครื่องหมายในอดีต — อ่านอย่างเดียว ไม่สั่งยา',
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
                          '• ${fmtDate(l.measuredAt)} ${l.name} ${l.value} ${l.unit} (${l.flag}) — รอทบทวน',
                        ),
                      if (next.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'ติดตามครั้งถัดไป: ${next.first.title} ${fmtDate(next.first.plannedAt)}',
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            SectionCard(
              key: const Key('visit-summary'),
              title: 'สรุปก่อนพบแพทย์',
              icon: Icons.summarize_outlined,
              child: AsyncBody(
                value: summary,
                builder: (s) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StatusChip(
                      s.source == 'ai'
                          ? 'ร่างจาก AI (FastAPI) — ต้องตรวจทาน'
                          : 'ร่างจากแม่แบบในเครื่อง — ไม่ใช่ AI',
                    ),
                    const SizedBox(height: 8),
                    SelectableText(s.text),
                    if (s.missing.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'ข้อมูลที่ขาด: ${s.missing.join(' • ')}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    Text(
                      'แหล่งข้อมูล: ${s.sourceIds.join(', ')}',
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
          title: 'ไทม์ไลน์อาการ $_days วัน + การรักษา',
          icon: Icons.timeline,
          trailing: FilledButton.tonalIcon(
            key: const Key('draft-note'),
            onPressed: () => context.go('/clinic/notes?patientId=$pid'),
            icon: const Icon(Icons.description_outlined),
            label: const Text('ร่างบันทึกพยาบาล'),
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
            _showTreatment
                ? 'ซ่อนไทม์ไลน์การรักษาเต็ม'
                : 'แสดงไทม์ไลน์การรักษาเต็ม (วางแผน vs ให้จริง)',
          ),
        ),
        if (_showTreatment) TreatmentTimelineView(patientId: pid),
      ],
    );
  }
}
