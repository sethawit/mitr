import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/mock/seed.dart';
import '../../theme/app_theme.dart';

/// Clearly separated demo controls. Not a clinical feature.
class DemoAdminScreen extends ConsumerWidget {
  const DemoAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(patientProvider(DemoIds.patient));
    final mode = ref.watch(apiModeProvider);
    final config = ref.watch(initialConfigProvider);

    return DemoScaffold(
      title: 'Demo Admin (สาธิตเท่านั้น)',
      children: [
        const InfoBanner(
          'หน้านี้ใช้ควบคุมสถานการณ์จำลองระหว่างการนำเสนอเท่านั้น ไม่ใช่ฟีเจอร์ทางคลินิก '
          'ไม่มีการแจ้งหน่วยงานราชการ หรือยืนยันทางการแพทย์จริง',
          icon: Icons.admin_panel_settings_outlined,
          color: AppColors.demo,
        ),
        AsyncBody(
          value: patient,
          builder: (p) => SectionCard(
            title: 'เหตุการณ์ยืนยันการเสียชีวิต (SIMULATED)',
            icon: Icons.event_note,
            subtitle:
                'ผู้ป่วย: ${p.displayName} • ผู้ได้รับมอบหมาย: คุณวิทยา ใจดี (DEMO)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  p.deathVerifiedAt == null
                      ? 'สถานะ: ยังไม่มีเหตุการณ์'
                      : 'สถานะ: จำลองเมื่อ ${fmtDateTime(p.deathVerifiedAt)}',
                ),
                const SizedBox(height: 12),
                if (p.deathVerifiedAt == null)
                  FilledButton.icon(
                    key: const Key('simulate-death'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.wishes,
                    ),
                    onPressed: () async {
                      final ok = await confirmDialog(
                        context,
                        title: 'Death verification received (SIMULATED)',
                        body:
                            'จำลองว่าระบบได้รับการยืนยันการเสียชีวิตของผู้ป่วยสมมติ\n'
                            '• ไม่ใช่การแจ้งจากผู้ดูแล ไม่ใช่การส่งข้อมูลถึงรัฐ ไม่ใช่การยืนยันทางการแพทย์\n'
                            '• ผู้ดูแลที่ได้รับมอบหมายจะเห็นรายการสิ่งที่ต้องทำ\n'
                            'เวลา: ${fmtDateTime(DateTime.now())}',
                        confirm: 'จำลองเหตุการณ์',
                      );
                      if (ok && context.mounted) {
                        await runMutation(
                          context,
                          ref,
                          (r) => r.demo.simulateVerifiedDeath(p.id),
                          success:
                              'จำลองเหตุการณ์แล้ว — สลับไปบทบาทผู้ดูแลเพื่อดูรายการ',
                        );
                      }
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text(
                      'Death verification received (SIMULATED)',
                    ),
                  )
                else
                  OutlinedButton.icon(
                    key: const Key('clear-death'),
                    onPressed: () => runMutation(
                      context,
                      ref,
                      (r) => r.demo.clearSimulatedDeath(p.id),
                      success: 'ยกเลิกเหตุการณ์จำลองแล้ว',
                    ),
                    icon: const Icon(Icons.undo),
                    label: const Text('ยกเลิกเหตุการณ์จำลอง'),
                  ),
              ],
            ),
          ),
        ),
        SectionCard(
          title: 'การเชื่อมต่อ API',
          icon: Icons.settings_ethernet,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeyValueRow('โหมด', mode.name),
              KeyValueRow('API_BASE_URL', config.apiBaseUrl),
              KeyValueRow(
                'Dev token',
                config.devAuthToken == null ? 'ไม่ได้ตั้ง' : 'ตั้งแล้ว',
              ),
              const SizedBox(height: 8),
              SegmentedButton<ApiMode>(
                segments: const [
                  ButtonSegment(value: ApiMode.mock, label: Text('mock')),
                  ButtonSegment(value: ApiMode.remote, label: Text('remote')),
                ],
                selected: {mode},
                onSelectionChanged: (s) =>
                    ref.read(apiModeProvider.notifier).set(s.first),
              ),
              const SizedBox(height: 4),
              const Text(
                'ข้อมูลจากสองโหมดไม่ถูกผสมกัน การสลับจะโหลดข้อมูลใหม่ทั้งหมด',
              ),
            ],
          ),
        ),
        SectionCard(
          title: 'รีเซ็ตข้อมูลสาธิต',
          icon: Icons.restart_alt,
          child: FilledButton.tonalIcon(
            key: const Key('reset-demo'),
            onPressed: () async {
              final ok = await confirmDialog(
                context,
                title: 'รีเซ็ตข้อมูลสาธิต?',
                body:
                    'ข้อมูลสมมติทั้งหมดจะกลับเป็นค่าเริ่มต้น (การแก้ไขทั้งหมดจะหายไป)',
                confirm: 'รีเซ็ต',
              );
              if (ok && context.mounted) {
                await runMutation(
                  context,
                  ref,
                  (r) => r.demo.resetDemo(),
                  success: 'รีเซ็ตข้อมูลแล้ว',
                );
              }
            },
            icon: const Icon(Icons.restart_alt),
            label: const Text('รีเซ็ตข้อมูลสาธิต'),
          ),
        ),
      ],
    );
  }
}
