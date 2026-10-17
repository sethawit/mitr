import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/demo/red_flag_rules.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../theme/app_theme.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  String? _status = 'open';

  @override
  Widget build(BuildContext context) {
    final alerts = ref.watch(alertsProvider(null));
    final roster = ref.watch(rosterProvider);
    final names = {
      for (final r in roster.value ?? const <RosterItem>[])
        r.patient.id: r.patient.displayName,
    };

    return DemoScaffold(
      title: 'กล่องแจ้งเตือน',
      maxWidth: 1000,
      children: [
        const InfoBanner(
          'การแจ้งเตือนเป็นกฎสาธิตอย่างง่าย ไม่ใช่ระบบคัดกรองทางคลินิกที่ผ่านการรับรอง\n$monitoringDisclaimer',
          icon: Icons.schedule,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in {
              'open': 'ยังไม่ปิด',
              null: 'ทั้งหมด',
              ...alertStatusLabels,
            }.entries)
              ChoiceChip(
                label: Text(e.value),
                selected: _status == e.key,
                onSelected: (_) => setState(() => _status = e.key),
              ),
          ],
        ),
        AsyncBody(
          value: alerts,
          builder: (list) {
            final shown = list.where((a) {
              if (_status == null) return true;
              if (_status == 'open') return a.isOpen;
              return a.status == _status;
            }).toList();
            if (shown.isEmpty) {
              return const EmptyState(
                'ไม่มีการแจ้งเตือน',
                icon: Icons.notifications_none,
              );
            }
            return Column(
              children: [
                for (final a in shown)
                  _AlertCard(
                    alert: a,
                    patientName: names[a.patientId] ?? a.patientId,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _AlertCard extends ConsumerWidget {
  const _AlertCard({required this.alert, required this.patientName});

  final Alert alert;
  final String patientName;

  Future<void> _followUp(BuildContext context, WidgetRef ref) async {
    final c = TextEditingController(text: alert.followUpNote);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('บันทึกการติดตาม'),
        content: TextField(
          key: const Key('followup-text'),
          controller: c,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'เช่น โทรสอบถามผู้ป่วยแล้ว นัดมาตรวจเลือดพรุ่งนี้',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            key: const Key('followup-save'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await runMutation(
        context,
        ref,
        (r) => r.clinic.updateAlert(alert.id, followUpNote: c.text.trim()),
        success: 'บันทึกการติดตามแล้ว',
      );
    }
    c.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    final color = switch (alert.severity) {
      'emergency' || 'high' => AppColors.warning,
      _ => AppColors.demo,
    };
    Future<void> set(String status) => runMutation(
      context,
      ref,
      (r) => r.clinic.updateAlert(
        alert.id,
        status: status,
        ownerId: alert.ownerId ?? me.id,
      ),
      success: 'เปลี่ยนสถานะเป็น "${alertStatusLabels[status]}" แล้ว',
    );

    return Card(
      key: Key('alert-${alert.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    patientName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                StatusChip(
                  alertStatusLabels[alert.status] ?? alert.status,
                  color: color,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(alert.message),
            const SizedBox(height: 4),
            Text(
              'สร้าง ${fmtDateTime(alert.createdAt)} • กฎ ${alert.ruleId}'
              '${alert.sourceReportId == null ? '' : ' • รายงาน ${alert.sourceReportId}'}'
              '${alert.ownerId == null ? '' : ' • ผู้รับผิดชอบ ${alert.ownerId}'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (alert.followUpNote != null &&
                alert.followUpNote!.isNotEmpty) ...[
              const SizedBox(height: 8),
              InfoBanner('การติดตาม: ${alert.followUpNote}'),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (alert.status == 'new')
                  FilledButton(
                    key: Key('ack-${alert.id}'),
                    onPressed: () => set('acknowledged'),
                    child: const Text('รับทราบ'),
                  ),
                if (alert.status == 'acknowledged')
                  FilledButton(
                    key: Key('review-${alert.id}'),
                    onPressed: () => set('reviewed'),
                    child: const Text('ทบทวนแล้ว'),
                  ),
                if (alert.isOpen)
                  OutlinedButton(
                    key: Key('close-${alert.id}'),
                    onPressed: () => set('closed'),
                    child: const Text('ปิด'),
                  ),
                OutlinedButton.icon(
                  key: Key('followup-${alert.id}'),
                  onPressed: () => _followUp(context, ref),
                  icon: const Icon(Icons.edit_note),
                  label: const Text('บันทึกการติดตาม'),
                ),
                if (alert.ownerId != me.id)
                  TextButton(
                    onPressed: () => runMutation(
                      context,
                      ref,
                      (r) => r.clinic.updateAlert(alert.id, ownerId: me.id),
                      success: 'มอบหมายให้คุณแล้ว',
                    ),
                    child: const Text('รับเป็นผู้รับผิดชอบ'),
                  ),
                TextButton(
                  onPressed: () =>
                      context.go('/clinic/patients/${alert.patientId}'),
                  child: const Text('ดูผู้ป่วย'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
