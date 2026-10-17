import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/people.dart';
import '../../data/models/wishes.dart';
import '../../theme/app_theme.dart';
import '../wishes/funeral_screen.dart';
import '../wishes/what_matters_card.dart';

/// Only what the patient explicitly shared with this caregiver.
class SharedWishesScreen extends ConsumerWidget {
  const SharedWishesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final pid = user.patientId!;
    final access = ref.watch(accessProvider(pid));
    final lw = ref.watch(livingWillProvider(pid));
    final funeral = ref.watch(funeralProvider(pid));

    return DemoScaffold(
      title: 'ความประสงค์ที่ได้รับแบ่งปัน',
      children: [
        AsyncBody(
          value: access,
          builder: (grants) {
            final mine = grants
                .where((g) => g.contactId == user.contactId)
                .firstOrNull;
            final scopes = mine?.scopes ?? const <ShareScope>{};
            return SectionCard(
              title: 'สิทธิ์ที่คุณได้รับ',
              icon: Icons.key_outlined,
              subtitle: mine == null
                  ? null
                  : 'อัปเดตโดยผู้ป่วย ${fmtDateTime(mine.updatedAt)}',
              child: scopes.isEmpty
                  ? const Text('ผู้ป่วยยังไม่ได้แบ่งปันข้อมูลใดกับคุณ')
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in scopes)
                          StatusChip(s.labelTh, key: Key('my-scope-${s.code}')),
                      ],
                    ),
            );
          },
        ),
        WhatMattersCard(patientId: pid),
        SectionCard(
          title: 'Living Will',
          icon: Icons.description_outlined,
          child: AsyncBody(
            value: lw,
            builder: (l) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KeyValueRow('สถานะ', l.status.labelTh),
                if (l.documentRef != null) ...[
                  KeyValueRow('เอกสาร', l.documentRef!.title),
                  KeyValueRow('อ้างอิง', l.documentRef!.reference),
                ],
              ],
            ),
          ),
        ),
        SectionCard(
          key: const Key('shared-funeral'),
          title: 'ความประสงค์งานศพ',
          icon: Icons.local_florist_outlined,
          color: AppColors.wishesSoft,
          child: AsyncBody(
            value: funeral,
            builder: (f) => _FuneralReadOnly(pref: f),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => context.go('/caregiver/shared-wishes/documents'),
              icon: const Icon(Icons.folder_outlined),
              label: const Text('เอกสารที่แบ่งปัน'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.go('/caregiver/shared-wishes/insurance'),
              icon: const Icon(Icons.shield_outlined),
              label: const Text('ประกัน'),
            ),
          ],
        ),
      ],
    );
  }
}

class _FuneralReadOnly extends StatelessWidget {
  const _FuneralReadOnly({required this.pref});

  final FuneralPreference pref;

  @override
  Widget build(BuildContext context) {
    if (pref.isEmpty) {
      return const Text('ผู้ป่วยยังไม่ได้บันทึกความประสงค์งานศพ');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatusChip(
          pref.status == 'confirmed' ? 'ผู้ป่วยยืนยันแล้ว' : 'ฉบับร่าง',
          color: AppColors.wishes,
        ),
        const SizedBox(height: 8),
        KeyValueRow('รูปแบบพิธี', pref.ceremonyType),
        KeyValueRow('การจัดการร่าง', dispositionLabels[pref.disposition]),
        KeyValueRow('ศาสนา/วัฒนธรรม', pref.religion),
        KeyValueRow('สถานที่', pref.venue),
        KeyValueRow('งบประมาณ', pref.budgetRange),
        KeyValueRow('ดอกไม้/ดนตรี', pref.flowersMusic),
        KeyValueRow('ความประสงค์อื่น', pref.notes),
        KeyValueRow('ผู้ติดต่อหลัก', pref.contactPerson),
        const SizedBox(height: 8),
        const Text('เป็นความต้องการของผู้ป่วย ไม่ใช่สัญญาหรือการจอง'),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          key: const Key('go-request-quote'),
          onPressed: () => context.go('/caregiver/tasks/funeral'),
          icon: const Icon(Icons.request_quote_outlined),
          label: const Text('ขอใบเสนอราคาจากผู้จัดงาน'),
        ),
      ],
    );
  }
}
