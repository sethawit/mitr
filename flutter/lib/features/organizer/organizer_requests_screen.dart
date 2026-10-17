import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../theme/app_theme.dart';

class OrganizerRequestsScreen extends ConsumerWidget {
  const OrganizerRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    final requests = ref.watch(organizerRequestsProvider(me.id));

    return DemoScaffold(
      title: 'คำขอใบเสนอราคา',
      maxWidth: 1000,
      children: [
        Text(me.name, style: Theme.of(context).textTheme.titleLarge),
        const InfoBanner(
          'คุณเห็นเฉพาะรายละเอียดงานศพขั้นต่ำที่ครอบครัวอนุญาต ไม่มีข้อมูลทางการแพทย์ ประกัน หรือเอกสารส่วนตัว',
        ),
        const InfoBanner(
          'Partner referral fee (future): สมมติฐานทางธุรกิจในอนาคตเท่านั้น ไม่มีการเรียกเก็บเงินในต้นแบบนี้',
          icon: Icons.lightbulb_outline,
          color: AppColors.demo,
        ),
        AsyncBody(
          value: requests,
          builder: (list) => list.isEmpty
              ? const EmptyState('ยังไม่มีคำขอ', icon: Icons.inbox_outlined)
              : Column(
                  children: [
                    for (final r in list)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          key: Key('org-request-${r.id}'),
                          leading: const Icon(Icons.local_florist_outlined),
                          title: Text(
                            r.detailsWithheld
                                ? 'คำขอ ${r.id} (รายละเอียดถูกถอนสิทธิ์)'
                                : (r.minimalDetails['ครอบครัว'] ?? r.id),
                          ),
                          subtitle: Text('ได้รับ ${fmtDateTime(r.createdAt)}'),
                          trailing: StatusChip(
                            funeralRequestStatusLabels[r.status] ?? r.status,
                            color: AppColors.wishes,
                          ),
                          onTap: () =>
                              context.go('/organizer/requests/${r.id}'),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
