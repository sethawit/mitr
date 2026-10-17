import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/people.dart';
import '../../data/models/wishes.dart';

class InsuranceScreen extends ConsumerWidget {
  const InsuranceScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref, String pid) async {
    final c = {
      for (final k in [
        'provider',
        'nickname',
        'number',
        'beneficiary',
        'contact',
      ])
        k: TextEditingController(),
    };
    const labels = {
      'provider': 'บริษัทประกัน (สมมติ)',
      'nickname': 'ชื่อเรียกกรมธรรม์',
      'number': 'เลขกรมธรรม์ (สมมติ)',
      'beneficiary': 'ผู้รับผลประโยชน์',
      'contact': 'ตัวแทน / ผู้ติดต่อ',
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('เพิ่มกรมธรรม์ (DEMO)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final e in c.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: e.value,
                    decoration: InputDecoration(labelText: labels[e.key]),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
    String? v(String k) => c[k]!.text.trim().isEmpty ? null : c[k]!.text.trim();
    if (ok == true && v('provider') != null && context.mounted) {
      await runMutation(
        context,
        ref,
        (r) => r.legacy.addInsurance(
          InsuranceRecord(
            id: '',
            patientId: pid,
            provider: v('provider')!,
            policyNickname: v('nickname'),
            policyNumber: v('number'),
            beneficiary: v('beneficiary'),
            contact: v('contact'),
          ),
        ),
        success: 'เพิ่มกรมธรรม์แล้ว',
      );
    }
    for (final x in c.values) {
      x.dispose();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final pid = user.patientId!;
    final list = ref.watch(insuranceProvider(pid));

    return DemoScaffold(
      title: 'ประกัน',
      floatingActionButton: user.role == UserRole.patient
          ? FloatingActionButton.extended(
              onPressed: () => _add(context, ref, pid),
              icon: const Icon(Icons.add),
              label: const Text('เพิ่มกรมธรรม์'),
            )
          : null,
      children: [
        const InfoBanner(
          'รายการนี้ช่วยให้ครอบครัวรู้ว่ามีกรมธรรม์อะไรบ้าง แอปไม่ได้เชื่อมต่อบริษัทประกัน '
          'ไม่คำนวณสินไหม และไม่ยื่นเคลมแทน',
        ),
        AsyncBody(
          value: list,
          builder: (items) => items.isEmpty
              ? const EmptyState('ยังไม่มีกรมธรรม์')
              : Column(
                  children: [
                    for (final i in items)
                      SectionCard(
                        title: i.policyNickname ?? i.provider,
                        icon: Icons.shield_outlined,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            KeyValueRow('บริษัท', i.provider),
                            KeyValueRow('เลขกรมธรรม์', i.policyNumber),
                            KeyValueRow('ผู้รับผลประโยชน์', i.beneficiary),
                            KeyValueRow('ผู้ติดต่อ', i.contact),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: i.claimStatus,
                              decoration: const InputDecoration(
                                labelText: 'สถานะเอกสารเคลม (ติดตามเอง)',
                              ),
                              items: [
                                for (final e
                                    in InsuranceRecord
                                        .claimStatusLabels
                                        .entries)
                                  DropdownMenuItem(
                                    value: e.key,
                                    child: Text(e.value),
                                  ),
                              ],
                              onChanged: (v) {
                                if (v == null) return;
                                runMutation(
                                  context,
                                  ref,
                                  (r) => r.legacy.updateInsuranceClaimStatus(
                                    pid,
                                    i.id,
                                    v,
                                  ),
                                  success: 'อัปเดตสถานะแล้ว',
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
