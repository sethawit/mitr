import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/demo/red_flag_rules.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';

class PatientMoreScreen extends ConsumerWidget {
  const PatientMoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    final checkIns = ref.watch(checkInsProvider(pid));
    final questions = (checkIns.value ?? const [])
        .where((c) => c.note != null && c.note!.contains('?'))
        .toList();

    return DemoScaffold(
      title: 'เพิ่มเติม',
      children: [
        Card(
          child: ListTile(
            key: const Key('open-care-guide'),
            leading: const Icon(Icons.menu_book_outlined),
            title: const Text('คู่มือดูแลตัวเอง'),
            subtitle: const Text('บทความ ค้นหา และถามคำถาม'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/patient/guide/articles'),
          ),
        ),
        SectionCard(
          title: 'คำถามที่อยากถามทีมรักษา',
          icon: Icons.question_answer_outlined,
          child: Text(
            questions.isEmpty
                ? 'พิมพ์คำถามลงในบันทึกการเช็กอิน (ลงท้ายด้วย ?) แล้วจะแสดงที่นี่เพื่อนำไปถามในวันนัด'
                : questions.map((c) => '• ${c.note}').join('\n'),
          ),
        ),
        AsyncBody(
          value: patient,
          builder: (p) => SectionCard(
            title: 'โปรไฟล์ (DEMO)',
            icon: Icons.badge_outlined,
            child: Column(
              children: [
                KeyValueRow('ชื่อ', p.displayName),
                KeyValueRow('HN', p.demoHn),
                KeyValueRow('อายุ', p.age?.toString()),
                KeyValueRow('การวินิจฉัย', p.diagnosis),
              ],
            ),
          ),
        ),
        const SectionCard(
          title: 'ความยินยอมและความเป็นส่วนตัว',
          icon: Icons.privacy_tip_outlined,
          child: Text(
            '• ข้อมูลทั้งหมดในต้นแบบนี้เป็นข้อมูลสมมติ\n'
            '• คุณเลือกแบ่งปันทีละหมวดได้ในหน้า "ผู้ติดต่อและการแบ่งปัน"\n'
            '• ข้อมูลในโหมด DEMO เก็บในเครื่องนี้ (ไม่เข้ารหัส) ห้ามใส่ข้อมูลจริง\n'
            '• $monitoringDisclaimer',
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => context.go('/patient/wishes/contacts'),
              icon: const Icon(Icons.people_alt_outlined),
              label: const Text('จัดการการแบ่งปัน'),
            ),
            OutlinedButton.icon(
              key: const Key('replay-onboarding'),
              onPressed: () => context.go('/onboarding'),
              icon: const Icon(Icons.replay),
              label: const Text('ดูคำแนะนำการใช้งานอีกครั้ง'),
            ),
          ],
        ),
      ],
    );
  }
}
