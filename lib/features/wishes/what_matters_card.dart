import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../theme/app_theme.dart';

/// "What matters to me" summary. Shared with caregivers/clinicians only when
/// the patient grants `care_wishes`; others see a permission notice.
class WhatMattersCard extends ConsumerWidget {
  const WhatMattersCard({super.key, required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wish = ref.watch(wishProvider(patientId));
    return SectionCard(
      key: const Key('what-matters-card'),
      title: 'สิ่งที่สำคัญกับฉัน (What matters to me)',
      icon: Icons.favorite,
      color: AppColors.wishesSoft,
      child: AsyncBody(
        value: wish,
        builder: (w) {
          if (w == null || w.summary.isEmpty) {
            return const Text('ยังไม่มีสรุปที่ยืนยันแล้ว');
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(w.summary),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  StatusChip(
                    w.isConfirmed ? 'ยืนยันโดยผู้ป่วยแล้ว' : 'ฉบับร่าง',
                    color: AppColors.wishes,
                  ),
                  StatusChip('ฉบับที่ ${w.version}'),
                  StatusChip(
                    w.summarySource == 'ai' ? 'ร่างจาก AI' : 'สรุปจากแม่แบบ',
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'อัปเดต ${fmtDateTime(w.updatedAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }
}
