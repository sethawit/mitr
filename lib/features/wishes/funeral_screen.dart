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

const dispositionLabels = {
  'cremation': 'ฌาปนกิจ (เผา)',
  'burial': 'ฝัง',
  'other': 'อื่น ๆ',
};

class FuneralScreen extends ConsumerStatefulWidget {
  const FuneralScreen({super.key});

  @override
  ConsumerState<FuneralScreen> createState() => _FuneralScreenState();
}

class _FuneralScreenState extends ConsumerState<FuneralScreen> {
  final _c = {
    for (final k in [
      'ceremonyType',
      'religion',
      'venue',
      'budgetRange',
      'flowersMusic',
      'notes',
      'contactPerson',
    ])
      k: TextEditingController(),
  };
  String? _disposition;
  String? _organizerId;
  String _status = 'draft';
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _prefill(FuneralPreference f) {
    if (_loaded) return;
    _loaded = true;
    final j = f.toJson();
    for (final e in _c.entries) {
      e.value.text = (j[e.key] as String?) ?? '';
    }
    _disposition = f.disposition;
    _organizerId = f.preferredOrganizerId;
    _status = f.status;
  }

  String? _v(String k) =>
      _c[k]!.text.trim().isEmpty ? null : _c[k]!.text.trim();

  Future<void> _save(String pid, String status) async {
    final saved = await runMutation(
      context,
      ref,
      (r) => r.wishes.saveFuneral(
        FuneralPreference(
          patientId: pid,
          ceremonyType: _v('ceremonyType'),
          disposition: _disposition,
          religion: _v('religion'),
          venue: _v('venue'),
          budgetRange: _v('budgetRange'),
          flowersMusic: _v('flowersMusic'),
          notes: _v('notes'),
          contactPerson: _v('contactPerson'),
          preferredOrganizerId: _organizerId,
          status: status,
        ),
      ),
      success: status == 'confirmed'
          ? 'ยืนยันความประสงค์งานศพแล้ว'
          : 'บันทึกฉบับร่างแล้ว',
    );
    if (saved != null && mounted) setState(() => _status = saved.status);
  }

  Widget _field(String key, String label, {String? hint, int lines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          key: Key('funeral-$key'),
          controller: _c[key],
          minLines: lines,
          maxLines: lines + 2,
          decoration: InputDecoration(labelText: label, hintText: hint),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final pid = ref.watch(currentUserProvider).patientId!;
    final funeral = ref.watch(funeralProvider(pid));
    final access = ref.watch(accessProvider(pid));
    final organizers = ref.watch(organizersProvider);
    if (funeral.hasValue) _prefill(funeral.value!);

    return DemoScaffold(
      title: 'ความประสงค์งานศพ',
      children: [
        const InfoBanner(
          'นี่คือความต้องการของคุณ ไม่ใช่สัญญาหรือการจองงานศพ ทุกข้อไม่บังคับ',
          icon: Icons.volunteer_activism_outlined,
          color: AppColors.wishes,
        ),
        AsyncBody(
          value: funeral,
          builder: (f) => Wrap(
            spacing: 8,
            children: [
              StatusChip(
                _status == 'confirmed' ? 'ยืนยันแล้ว' : 'ฉบับร่าง',
                color: AppColors.wishes,
              ),
              if (f.updatedAt != null)
                StatusChip('อัปเดต ${fmtDateTime(f.updatedAt)}'),
            ],
          ),
        ),
        SectionCard(
          title: 'รูปแบบพิธี',
          icon: Icons.local_florist_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(
                'ceremonyType',
                'รูปแบบพิธี',
                hint: 'เช่น สวดอภิธรรม 3 คืน / พิธีเรียบง่าย',
              ),
              const Text('การจัดการร่าง'),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  for (final e in dispositionLabels.entries)
                    ChoiceChip(
                      label: Text(e.value),
                      selected: _disposition == e.key,
                      onSelected: (s) =>
                          setState(() => _disposition = s ? e.key : null),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _field('religion', 'ศาสนา / วัฒนธรรม (ไม่บังคับ)'),
              _field('venue', 'สถานที่ / พื้นที่'),
              _field(
                'budgetRange',
                'ช่วงงบประมาณ',
                hint: 'เช่น 100,000–200,000 บาท',
              ),
              _field('flowersMusic', 'ดอกไม้ / ดนตรี'),
              _field('notes', 'ความประสงค์ส่วนตัวอื่น ๆ', lines: 2),
              _field('contactPerson', 'ผู้ที่อยากให้เป็นผู้ติดต่อหลัก'),
              AsyncBody(
                value: organizers,
                builder: (list) => DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: _organizerId,
                  decoration: const InputDecoration(
                    labelText: 'ผู้จัดงานที่สนใจ (ไม่บังคับ, DEMO)',
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('ยังไม่ระบุ'),
                    ),
                    for (final o in list)
                      DropdownMenuItem(value: o.id, child: Text(o.name)),
                  ],
                  onChanged: (v) => setState(() => _organizerId = v),
                ),
              ),
            ],
          ),
        ),
        AsyncBody(
          value: access,
          builder: (grants) {
            final viewers = grants
                .where((g) => g.allows(ShareScope.funeralWishes))
                .toList();
            return SectionCard(
              title: 'ใครเห็นข้อมูลนี้',
              icon: Icons.visibility_outlined,
              trailing: TextButton(
                onPressed: () => context.go('/patient/wishes/contacts'),
                child: const Text('จัดการการแบ่งปัน'),
              ),
              child: Text(
                viewers.isEmpty
                    ? 'ยังไม่ได้แบ่งปันกับใคร — มีเพียงคุณที่เห็น'
                    : viewers
                          .map(
                            (g) =>
                                '${g.contactName} (ตั้งแต่ ${fmtDateTime(g.updatedAt)})',
                          )
                          .join('\n'),
              ),
            );
          },
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              key: const Key('funeral-save-draft'),
              onPressed: () => _save(pid, 'draft'),
              child: const Text('บันทึกฉบับร่าง'),
            ),
            FilledButton.icon(
              key: const Key('funeral-confirm'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.wishes),
              onPressed: () => _save(pid, 'confirmed'),
              icon: const Icon(Icons.check),
              label: const Text('ยืนยันความประสงค์'),
            ),
          ],
        ),
      ],
    );
  }
}
