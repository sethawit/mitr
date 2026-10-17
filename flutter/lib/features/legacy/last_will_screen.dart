import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/wishes.dart';
import 'documents_screen.dart';

class LastWillScreen extends ConsumerWidget {
  const LastWillScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pid = ref.watch(currentUserProvider).patientId!;
    final docs = ref.watch(documentsProvider(pid));

    return DemoScaffold(
      title: 'พินัยกรรม / มรดก',
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-last-will'),
        onPressed: () => showAddDocumentSheet(
          context,
          ref,
          pid,
          fixedType: DocumentType.lastWill,
        ),
        icon: const Icon(Icons.add),
        label: const Text('เพิ่มข้อมูลอ้างอิง'),
      ),
      children: [
        const InfoBanner(
          'พินัยกรรม (Last Will) เกี่ยวกับทรัพย์สินและมรดก แยกจาก Living Will ซึ่งเกี่ยวกับการรักษาพยาบาล\n'
          'แอปนี้บันทึกเฉพาะ "มีพินัยกรรมหรือไม่ เก็บที่ไหน และติดต่อใคร" '
          'ไม่ร่างพินัยกรรมให้ และไม่ใช่คำแนะนำทางกฎหมาย',
          icon: Icons.gavel_outlined,
        ),
        AsyncBody(
          value: docs,
          builder: (all) {
            final list = all
                .where((d) => d.type == DocumentType.lastWill)
                .toList();
            if (list.isEmpty) {
              return const EmptyState(
                'ยังไม่มีข้อมูลพินัยกรรม\nกด "เพิ่มข้อมูลอ้างอิง" เพื่อบันทึกที่เก็บและที่ปรึกษากฎหมาย',
              );
            }
            return Column(
              children: [
                for (final d in list)
                  SectionCard(
                    title: d.title,
                    icon: Icons.gavel_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        KeyValueRow('ที่เก็บ / อ้างอิง', d.reference),
                        KeyValueRow('ที่ปรึกษากฎหมาย', d.contact),
                        KeyValueRow('หมายเหตุ', d.note),
                        KeyValueRow('อัปเดต', fmtDate(d.updatedAt)),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
