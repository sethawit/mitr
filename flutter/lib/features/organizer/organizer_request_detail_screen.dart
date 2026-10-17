import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../theme/app_theme.dart';

class OrganizerRequestDetailScreen extends ConsumerStatefulWidget {
  const OrganizerRequestDetailScreen({super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<OrganizerRequestDetailScreen> createState() =>
      _OrganizerRequestDetailScreenState();
}

class _OrganizerRequestDetailScreenState
    extends ConsumerState<OrganizerRequestDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _items = TextEditingController();
  final _note = TextEditingController();
  bool _prefilled = false;

  @override
  void dispose() {
    _amount.dispose();
    _items.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await runMutation(
      context,
      ref,
      (r) => r.funeral.submitQuote(
        widget.requestId,
        FuneralQuote(
          amountThb: double.parse(_amount.text.replaceAll(',', '').trim()),
          items: _items.text.trim(),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          submittedAt: DateTime.now(),
        ),
      ),
      success: 'ส่งใบเสนอราคาตัวอย่างแล้ว',
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    final requests = ref.watch(organizerRequestsProvider(me.id));

    return DemoScaffold(
      title: 'รายละเอียดคำขอ',
      children: [
        AsyncBody(
          value: requests,
          builder: (list) {
            final r = list.where((x) => x.id == widget.requestId).firstOrNull;
            if (r == null) return const EmptyState('ไม่พบคำขอนี้');
            final q = r.quote;
            if (!_prefilled && q != null) {
              _prefilled = true;
              _amount.text = q.amountThb.toStringAsFixed(0);
              _items.text = q.items;
              _note.text = q.note ?? '';
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionCard(
                  key: const Key('org-minimal-details'),
                  title: 'ข้อมูลที่ครอบครัวแบ่งปัน (ขั้นต่ำ)',
                  icon: Icons.local_florist_outlined,
                  trailing: StatusChip(
                    funeralRequestStatusLabels[r.status] ?? r.status,
                    color: AppColors.wishes,
                  ),
                  child: r.detailsWithheld
                      ? const InfoBanner(
                          'ผู้ป่วย/ครอบครัวถอนสิทธิ์การแบ่งปันความประสงค์งานศพแล้ว รายละเอียดจึงถูกซ่อน',
                          icon: Icons.lock_outline,
                        )
                      : Column(
                          children: [
                            for (final e in r.minimalDetails.entries)
                              KeyValueRow(e.key, e.value),
                          ],
                        ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: q == null
                      ? 'ส่งใบเสนอราคาตัวอย่าง'
                      : 'แก้ไขใบเสนอราคา',
                  icon: Icons.request_quote_outlined,
                  subtitle: q == null
                      ? null
                      : 'ส่งล่าสุด ${fmtDateTime(q.submittedAt)}',
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          key: const Key('quote-amount-field'),
                          controller: _amount,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'ราคารวมโดยประมาณ (บาท)',
                          ),
                          validator: (v) {
                            final n = double.tryParse(
                              (v ?? '').replaceAll(',', '').trim(),
                            );
                            return (n == null || n <= 0)
                                ? 'กรุณากรอกจำนวนเงิน'
                                : null;
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          key: const Key('quote-items-field'),
                          controller: _items,
                          minLines: 2,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            labelText: 'รายการ',
                            hintText: 'เช่น สวดอภิธรรม 3 คืน, ดอกไม้, รถ',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'กรุณากรอกรายการ'
                              : null,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _note,
                          decoration: const InputDecoration(
                            labelText: 'หมายเหตุ',
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'ใบเสนอราคาเป็นตัวอย่าง ไม่ใช่สัญญา ไม่มีการชำระเงิน',
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            FilledButton(
                              key: const Key('quote-submit'),
                              onPressed: r.detailsWithheld ? null : _submit,
                              child: Text(
                                q == null
                                    ? 'ส่งใบเสนอราคา'
                                    : 'อัปเดตใบเสนอราคา',
                              ),
                            ),
                            if (r.status == 'requested')
                              OutlinedButton(
                                onPressed: () => runMutation(
                                  context,
                                  ref,
                                  (repo) => repo.funeral.updateRequestStatus(
                                    r.id,
                                    'declined',
                                    me,
                                  ),
                                  success: 'ปฏิเสธคำขอแล้ว',
                                ),
                                child: const Text('ไม่สามารถรับงานได้'),
                              ),
                          ],
                        ),
                      ],
                    ),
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
