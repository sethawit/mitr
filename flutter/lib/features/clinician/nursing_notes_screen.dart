import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/mock/seed.dart';
import '../../data/models/care.dart';
import '../symptoms/symptom_timeline.dart';

/// Draft from selected reports -> edit short SOAP -> SIMULATED sign ->
/// addendum. Not EHR attestation.
class NursingNotesScreen extends ConsumerStatefulWidget {
  const NursingNotesScreen({super.key, this.patientId});

  final String? patientId;

  @override
  ConsumerState<NursingNotesScreen> createState() => _NursingNotesScreenState();
}

class _NursingNotesScreenState extends ConsumerState<NursingNotesScreen> {
  late String _pid = widget.patientId ?? DemoIds.patient;
  final _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    final roster = ref.watch(rosterProvider);
    final reports = ref.watch(symptomsProvider((patientId: _pid, days: 30)));
    final notes = ref.watch(notesProvider(_pid));

    return DemoScaffold(
      title: 'บันทึกพยาบาล',
      maxWidth: 1000,
      children: [
        AsyncBody(
          value: roster,
          builder: (list) => DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _pid,
            decoration: const InputDecoration(labelText: 'ผู้ป่วย'),
            items: [
              for (final r in list)
                DropdownMenuItem(
                  value: r.patient.id,
                  child: Text(r.patient.displayName),
                ),
            ],
            onChanged: (v) => setState(() {
              _pid = v ?? _pid;
              _selected.clear();
            }),
          ),
        ),
        SectionCard(
          title: 'เลือกรายงานอาการเพื่อร่างบันทึก (30 วัน)',
          icon: Icons.checklist,
          child: AsyncBody(
            value: reports,
            builder: (list) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (list.isEmpty) const Text('ไม่มีรายงานอาการ'),
                SymptomTimeline(
                  reports: list,
                  selectable: true,
                  selected: _selected,
                  onToggle: (id) => setState(
                    () => _selected.contains(id)
                        ? _selected.remove(id)
                        : _selected.add(id),
                  ),
                ),
                FilledButton.icon(
                  key: const Key('create-draft-note'),
                  onPressed: _selected.isEmpty
                      ? null
                      : () async {
                          await runMutation(
                            context,
                            ref,
                            (r) => r.clinic.createDraftNote(
                              _pid,
                              me.id,
                              _selected.toList(),
                            ),
                            success: 'สร้างร่างบันทึกแล้ว',
                          );
                          if (mounted) setState(_selected.clear);
                        },
                  icon: const Icon(Icons.auto_fix_high),
                  label: Text('ร่างบันทึกจาก ${_selected.length} รายงาน'),
                ),
              ],
            ),
          ),
        ),
        AsyncBody(
          value: notes,
          builder: (list) => list.isEmpty
              ? const EmptyState('ยังไม่มีบันทึกพยาบาลสำหรับผู้ป่วยนี้')
              : Column(
                  children: [
                    for (final n in list)
                      _NoteEditor(
                        key: ValueKey('${n.id}-${n.updatedAt}'),
                        note: n,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _NoteEditor extends ConsumerStatefulWidget {
  const _NoteEditor({super.key, required this.note});

  final NursingNote note;

  @override
  ConsumerState<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends ConsumerState<_NoteEditor> {
  late final _s = TextEditingController(text: widget.note.subjective);
  late final _o = TextEditingController(text: widget.note.objective);
  late final _a = TextEditingController(text: widget.note.assessment);
  late final _p = TextEditingController(text: widget.note.plan);
  final _addendum = TextEditingController();

  @override
  void dispose() {
    for (final c in [_s, _o, _a, _p, _addendum]) {
      c.dispose();
    }
    super.dispose();
  }

  NursingNote get _edited => widget.note.copyWith(
    subjective: _s.text,
    objective: _o.text,
    assessment: _a.text,
    plan: _p.text,
  );

  Future<void> _sign() async {
    final ok = await confirmDialog(
      context,
      title: 'ลงนามจำลอง (SIMULATED)?',
      body:
          'การลงนามนี้เป็นการจำลองเท่านั้น ไม่ใช่การรับรองใน EHR และไม่ส่งข้อมูลไป HIS\n'
          'หลังลงนามจะแก้ไขไม่ได้ ต้องเพิ่ม addendum แทน',
      confirm: 'ลงนามจำลอง',
    );
    if (!ok || !mounted) return;
    final saved = await runMutation(
      context,
      ref,
      (r) => r.clinic.updateNote(_edited),
    );
    if (saved != null && mounted) {
      await runMutation(
        context,
        ref,
        (r) => r.clinic.signNote(saved.id),
        success: 'ลงนามจำลองแล้ว',
      );
    }
  }

  Widget _field(
    String label,
    TextEditingController c,
    String key, {
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: TextField(
      key: Key('note-$key-${widget.note.id}'),
      controller: c,
      readOnly: widget.note.isSigned,
      minLines: 2,
      maxLines: 8,
      decoration: InputDecoration(labelText: label, hintText: hint),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final n = widget.note;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SectionCard(
        title: 'บันทึก ${n.id}',
        icon: Icons.description_outlined,
        subtitle:
            'แหล่งข้อมูล: ${n.sourceIds.join(', ')} • อัปเดต ${fmtDateTime(n.updatedAt)}',
        trailing: StatusChip(
          n.isSigned ? 'ลงนามจำลองแล้ว ${fmtDateTime(n.signedAt)}' : 'ฉบับร่าง',
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!n.isSigned)
              const InfoBanner(
                'ร่างนี้ดึงเฉพาะข้อความที่ผู้ป่วย/ผู้ดูแลรายงาน ระบบไม่สร้างผลตรวจร่างกายหรือการให้ยา '
                'กรุณาตรวจทานและกรอกเอง',
              ),
            const SizedBox(height: 8),
            _field('S — Subjective', _s, 's'),
            _field(
              'O — Objective',
              _o,
              'o',
              hint: 'กรอกโดยพยาบาล — ระบบไม่สร้างผลตรวจ',
            ),
            _field('A — Assessment', _a, 'a'),
            _field('P — Plan', _p, 'p'),
            if (!n.isSigned)
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    key: Key('note-save-${n.id}'),
                    onPressed: () => runMutation(
                      context,
                      ref,
                      (r) => r.clinic.updateNote(_edited),
                      success: 'บันทึกร่างแล้ว',
                    ),
                    child: const Text('บันทึกร่าง'),
                  ),
                  FilledButton.icon(
                    key: Key('note-sign-${n.id}'),
                    onPressed: _sign,
                    icon: const Icon(Icons.draw_outlined),
                    label: const Text('ลงนาม (จำลอง)'),
                  ),
                ],
              )
            else ...[
              for (final a in n.addenda)
                Builder(
                  builder: (context) {
                    final parts = a.split('|');
                    final at = parts.length > 1
                        ? DateTime.tryParse(parts.first)
                        : null;
                    return InfoBanner(
                      'Addendum ${at == null ? '' : fmtDateTime(at)}: ${parts.length > 1 ? parts.sublist(1).join('|') : a}',
                    );
                  },
                ),
              const SizedBox(height: 8),
              TextField(
                key: Key('addendum-${n.id}'),
                controller: _addendum,
                decoration: const InputDecoration(labelText: 'เพิ่ม addendum'),
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                key: Key('addendum-save-${n.id}'),
                onPressed: () {
                  if (_addendum.text.trim().isEmpty) return;
                  runMutation(
                    context,
                    ref,
                    (r) => r.clinic.addAddendum(n.id, _addendum.text.trim()),
                    success: 'เพิ่ม addendum แล้ว',
                  );
                },
                child: const Text('บันทึก addendum'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
