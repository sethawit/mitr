import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../data/models/people.dart';
import '../../theme/app_theme.dart';

/// Caregiver picks a fictional organizer, requests an estimate, reads the
/// quote and marks interested / declined. No booking or payment.
class CaregiverFuneralScreen extends ConsumerStatefulWidget {
  const CaregiverFuneralScreen({super.key});

  @override
  ConsumerState<CaregiverFuneralScreen> createState() =>
      _CaregiverFuneralScreenState();
}

class _CaregiverFuneralScreenState
    extends ConsumerState<CaregiverFuneralScreen> {
  String? _organizerId;

  Future<void> _request(String pid, DemoUser user, FuneralOrganizer org) async {
    final ok = await confirmDialog(
      context,
      title: 'ส่งคำขอใบเสนอราคา?',
      body:
          'ผู้จัดงาน "${org.name}" จะเห็นเฉพาะ: ชื่อครอบครัว ผู้ติดต่อ (คุณ) และความประสงค์งานศพที่ผู้ป่วยแบ่งปัน\n'
          'จะไม่เห็นการวินิจฉัย อาการ ยา ประกัน หรือเอกสารส่วนตัว\n\n'
          'นี่เป็นการสอบถามราคา ไม่ใช่การจองหรือชำระเงิน (DEMO)',
      confirm: 'ส่งคำขอ',
    );
    if (!ok || !mounted) return;
    await runMutation(
      context,
      ref,
      (r) => r.funeral.createRequest(pid, org.id, user),
      success: 'ส่งคำขอถึง ${org.name} แล้ว',
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final pid = user.patientId!;
    final organizers = ref.watch(organizersProvider);
    final requests = ref.watch(patientRequestsProvider(pid));

    return DemoScaffold(
      title: 'ผู้จัดงานศพ (DEMO)',
      children: [
        const InfoBanner(
          'รายชื่อผู้จัดงานเป็นข้อมูลสมมติ ไม่มีการจองหรือชำระเงินจริง',
        ),
        AsyncBody(
          value: requests,
          builder: (list) => SectionCard(
            title: 'คำขอของคุณ',
            icon: Icons.request_quote_outlined,
            child: list.isEmpty
                ? const Text('ยังไม่มีคำขอ')
                : Column(
                    children: [
                      for (final r in list)
                        _RequestCard(request: r, user: user),
                    ],
                  ),
          ),
        ),
        AsyncBody(
          value: organizers,
          builder: (list) => SectionCard(
            title: 'เลือกผู้จัดงาน',
            icon: Icons.storefront_outlined,
            child: RadioGroup<String>(
              groupValue: _organizerId,
              onChanged: (v) => setState(() => _organizerId = v),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final o in list)
                    RadioListTile<String>(
                      key: Key('organizer-${o.id}'),
                      value: o.id,
                      contentPadding: EdgeInsets.zero,
                      title: Text(o.name),
                      subtitle: Text('${o.area}\n${o.services}'),
                      isThreeLine: true,
                    ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    key: const Key('send-funeral-request'),
                    onPressed: _organizerId == null
                        ? null
                        : () => _request(
                            pid,
                            user,
                            list.firstWhere((o) => o.id == _organizerId),
                          ),
                    icon: const Icon(Icons.send),
                    label: const Text('ส่งคำขอใบเสนอราคา'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({required this.request, required this.user});

  final FuneralRequest request;
  final DemoUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = request.quote;
    Future<void> setStatus(String s) => runMutation(
      context,
      ref,
      (r) => r.funeral.updateRequestStatus(request.id, s, user),
      success: s == 'interested' ? 'แจ้งว่าสนใจแล้ว' : 'ปฏิเสธใบเสนอราคาแล้ว',
    );
    return Card(
      key: Key('request-${request.id}'),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    request.organizerName,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                StatusChip(
                  funeralRequestStatusLabels[request.status] ?? request.status,
                  color: AppColors.wishes,
                ),
              ],
            ),
            Text(
              'ส่งเมื่อ ${fmtDateTime(request.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (q == null)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('รอผู้จัดงานส่งใบเสนอราคา'),
              )
            else ...[
              const Divider(),
              Text(
                'ใบเสนอราคาตัวอย่าง: ${fmtBaht(q.amountThb)}',
                key: const Key('quote-amount'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(q.items),
              if (q.note != null) Text('หมายเหตุ: ${q.note}'),
              Text(
                'ได้รับเมื่อ ${fmtDateTime(q.submittedAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    key: Key('interested-${request.id}'),
                    onPressed: request.status == 'interested'
                        ? null
                        : () => setStatus('interested'),
                    child: const Text('สนใจ'),
                  ),
                  OutlinedButton(
                    key: Key('decline-${request.id}'),
                    onPressed: request.status == 'declined'
                        ? null
                        : () => setStatus('declined'),
                    child: const Text('ปฏิเสธ'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
