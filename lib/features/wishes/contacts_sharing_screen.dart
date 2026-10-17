import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/people.dart';
import '../../theme/app_theme.dart';

const _statusLabels = {
  'not_shared': 'ยังไม่แบ่งปัน',
  'shared': 'แบ่งปันแล้ว',
  'revoked': 'ถอนสิทธิ์แล้ว',
};

class ContactsSharingScreen extends ConsumerWidget {
  const ContactsSharingScreen({super.key});

  Future<void> _addContact(
    BuildContext context,
    WidgetRef ref,
    String pid,
  ) async {
    final name = TextEditingController();
    final relation = TextEditingController();
    final phone = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('เพิ่มผู้ติดต่อที่ไว้ใจ (DEMO)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'ชื่อ (สมมติ)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: relation,
              decoration: const InputDecoration(labelText: 'ความสัมพันธ์'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phone,
              decoration: const InputDecoration(
                labelText: 'เบอร์ติดต่อ (สมมติ)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('เพิ่ม'),
          ),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty && context.mounted) {
      await runMutation(
        context,
        ref,
        (r) => r.patients.addContact(
          pid,
          name.text.trim(),
          relation.text.trim(),
          phone.text.trim().isEmpty ? null : phone.text.trim(),
        ),
        success: 'เพิ่มผู้ติดต่อแล้ว — ยังไม่ได้แบ่งปันข้อมูลใด ๆ',
      );
    }
    name.dispose();
    relation.dispose();
    phone.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pid = ref.watch(currentUserProvider).patientId!;
    final access = ref.watch(accessProvider(pid));

    return DemoScaffold(
      title: 'ผู้ติดต่อและการแบ่งปัน',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addContact(context, ref, pid),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('เพิ่มผู้ติดต่อ'),
      ),
      children: [
        const InfoBanner(
          'เลือกแบ่งปันทีละหมวด และถอนได้ทุกเมื่อ ผู้ดูแลไม่ได้รับสิทธิ์โดยอัตโนมัติ '
          'ในโหมด DEMO การเปลี่ยนแปลงมีผลทันที (ในระบบจริง เซิร์ฟเวอร์ต้องบังคับใช้สิทธิ์เดียวกัน)',
        ),
        AsyncBody(
          value: access,
          builder: (grants) => grants.isEmpty
              ? const EmptyState('ยังไม่มีผู้ติดต่อ')
              : Column(
                  children: [
                    for (final g in grants)
                      _GrantCard(patientId: pid, grant: g),
                  ],
                ),
        ),
      ],
    );
  }
}

class _GrantCard extends ConsumerWidget {
  const _GrantCard({required this.patientId, required this.grant});

  final String patientId;
  final AccessGrant grant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scopes = grant.isCareTeam
        ? const [ShareScope.careWishes]
        : ShareScope.values;
    Future<void> setScopes(Set<ShareScope> s, String msg) => runMutation(
      context,
      ref,
      (r) => r.patients.updateAccess(patientId, grant.contactId, s),
      success: msg,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SectionCard(
        title: '${grant.contactName} • ${grant.relation}',
        icon: grant.isCareTeam
            ? Icons.medical_services_outlined
            : Icons.person_outline,
        subtitle: [
          if (grant.phone != null) grant.phone!,
          grant.hasAppAccount
              ? 'มีบัญชีในแอป (DEMO)'
              : 'ยังไม่มีบัญชีในแอป — แบ่งปันได้แต่ยังเข้าดูไม่ได้',
          if (grant.isCareTeam)
            'ข้อมูลอาการและการรักษาเป็นส่วนหนึ่งของเวชระเบียน ทีมรักษาเห็นอยู่แล้ว',
        ].join('\n'),
        trailing: StatusChip(
          _statusLabels[grant.status] ?? grant.status,
          color: grant.status == 'shared'
              ? AppColors.seed
              : (grant.status == 'revoked' ? AppColors.warning : null),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in scopes)
              SwitchListTile(
                key: Key('scope-${grant.contactId}-${s.code}'),
                contentPadding: EdgeInsets.zero,
                title: Text(s.labelTh),
                value: grant.allows(s),
                onChanged: (on) {
                  final next = {...grant.scopes};
                  on ? next.add(s) : next.remove(s);
                  setScopes(
                    next,
                    on
                        ? 'แบ่งปัน "${s.labelTh}" แล้ว'
                        : 'ถอนสิทธิ์ "${s.labelTh}" แล้ว',
                  );
                },
              ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'อัปเดต ${fmtDateTime(grant.updatedAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                if (grant.scopes.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => setScopes(
                      {},
                      'ถอนสิทธิ์ทั้งหมดของ ${grant.contactName} แล้ว',
                    ),
                    icon: const Icon(Icons.block, color: AppColors.warning),
                    label: const Text('ถอนทั้งหมด'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
