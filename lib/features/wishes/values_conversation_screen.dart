import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/wishes.dart';
import '../../theme/app_theme.dart';

/// Text-guided "What matters to me" conversation -> editable summary ->
/// patient approval -> versioned record.
class ValuesConversationScreen extends ConsumerStatefulWidget {
  const ValuesConversationScreen({super.key});

  @override
  ConsumerState<ValuesConversationScreen> createState() =>
      _ValuesConversationScreenState();
}

class _ValuesConversationScreenState
    extends ConsumerState<ValuesConversationScreen> {
  final _answers = {
    for (final p in WishPrompt.all) p.key: TextEditingController(),
  };
  final _summary = TextEditingController();
  String _summarySource = 'template';
  int _step = 0;
  bool _loaded = false;
  bool _busy = false;

  bool get _reviewing => _step >= WishPrompt.all.length;

  @override
  void dispose() {
    for (final c in _answers.values) {
      c.dispose();
    }
    _summary.dispose();
    super.dispose();
  }

  void _prefill(Wish? w) {
    if (_loaded) return;
    _loaded = true;
    if (w == null) return;
    for (final e in w.rawAnswers.entries) {
      _answers[e.key]?.text = e.value;
    }
    _summary.text = w.summary;
    _summarySource = w.summarySource;
  }

  Map<String, String> get _raw => {
    for (final e in _answers.entries)
      if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
  };

  Future<void> _generate() async {
    setState(() => _busy = true);
    final result = await runMutation(
      context,
      ref,
      (r) => r.wishes.generateSummary(_raw),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result != null) {
        _summary.text = result.text;
        _summarySource = result.source;
      }
    });
  }

  Future<Wish?> _saveDraft(String pid, {String? success}) => runMutation(
    context,
    ref,
    (r) =>
        r.wishes.saveWishDraft(pid, _raw, _summary.text.trim(), _summarySource),
    success: success,
  );

  Future<void> _confirm(String pid) async {
    if (_summary.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาสร้างหรือเขียนสรุปก่อนยืนยัน')),
      );
      return;
    }
    final ok = await confirmDialog(
      context,
      title: 'ยืนยันสรุปนี้?',
      body:
          'สรุปนี้จะถูกบันทึกเป็นฉบับยืนยัน คุณยังแก้ไขได้ภายหลัง (จะเกิดฉบับใหม่) '
          'นี่ไม่ใช่เอกสาร Living Will ทางกฎหมาย',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final draft = await _saveDraft(pid);
    if (draft != null && mounted) {
      await runMutation(
        context,
        ref,
        (r) => r.wishes.confirmWish(draft.id),
        success: 'ยืนยันแล้ว — ฉบับที่ ${draft.version}',
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final pid = ref.watch(currentUserProvider).patientId!;
    final wish = ref.watch(wishProvider(pid));
    final history = ref.watch(wishHistoryProvider(pid));

    if (!_loaded && wish.hasValue) _prefill(wish.value);
    if (!_loaded) {
      return DemoScaffold(
        title: 'สิ่งที่สำคัญกับฉัน',
        children: [AsyncBody(value: wish, builder: (_) => const SizedBox())],
      );
    }

    return DemoScaffold(
      title: 'สิ่งที่สำคัญกับฉัน',
      children: [
        LinearProgressIndicator(
          value: (_step + 1) / (WishPrompt.all.length + 1),
        ),
        if (!_reviewing)
          _promptStep(WishPrompt.all[_step])
        else
          ..._review(pid),
        AsyncBody(
          value: wish,
          builder: (w) => w == null
              ? const SizedBox.shrink()
              : InfoBanner(
                  'ฉบับปัจจุบัน: ฉบับที่ ${w.version} • ${w.isConfirmed ? 'ยืนยันแล้ว ${fmtDateTime(w.confirmedAt)}' : 'ฉบับร่าง'}'
                  ' • อัปเดต ${fmtDateTime(w.updatedAt)}',
                ),
        ),
        AsyncBody(
          value: history,
          builder: (list) => list.length < 2
              ? const SizedBox.shrink()
              : SectionCard(
                  title: 'ประวัติฉบับ',
                  icon: Icons.history,
                  child: Column(
                    children: [
                      for (final w in list)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'ฉบับที่ ${w.version} — ${w.isConfirmed ? 'ยืนยันแล้ว' : 'ฉบับร่าง'}',
                          ),
                          subtitle: Text(fmtDateTime(w.updatedAt)),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _promptStep(WishPrompt p) {
    return SectionCard(
      title: 'คำถามที่ ${_step + 1} จาก ${WishPrompt.all.length}',
      icon: Icons.chat_bubble_outline,
      color: AppColors.wishesSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(p.question, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            key: Key('wish-answer-${p.key}'),
            controller: _answers[p.key],
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(hintText: p.hint),
          ),
          const SizedBox(height: 12),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 8,
            overflowAlignment: OverflowBarAlignment.end,
            children: [
              if (_step > 0)
                TextButton(
                  onPressed: () => setState(() => _step--),
                  child: const Text('ย้อนกลับ'),
                ),
              TextButton(
                onPressed: () => setState(() => _step++),
                child: const Text('ข้ามข้อนี้'),
              ),
              FilledButton(
                key: const Key('wish-next'),
                onPressed: () => setState(() => _step++),
                child: const Text('ถัดไป'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _review(String pid) => [
    SectionCard(
      title: 'คำตอบเดิมของคุณ (เก็บไว้ตามที่พิมพ์)',
      icon: Icons.notes,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in WishPrompt.all)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.question,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    _answers[p.key]!.text.trim().isEmpty
                        ? '(ข้าม)'
                        : _answers[p.key]!.text,
                  ),
                ],
              ),
            ),
          TextButton.icon(
            onPressed: () => setState(() => _step = 0),
            icon: const Icon(Icons.edit),
            label: const Text('แก้ไขคำตอบ'),
          ),
        ],
      ),
    ),
    SectionCard(
      title: 'สรุปภาษาง่าย (แก้ไขได้)',
      icon: Icons.auto_awesome_outlined,
      trailing: StatusChip(
        _summarySource == 'ai'
            ? 'ร่างจาก AI (FastAPI) — ต้องตรวจทาน'
            : 'สรุปจากแม่แบบ — ไม่ใช่ AI',
        color: AppColors.wishes,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            key: const Key('wish-generate'),
            onPressed: _busy ? null : _generate,
            icon: const Icon(Icons.refresh),
            label: const Text('สร้างสรุปจากคำตอบ'),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('wish-summary'),
            controller: _summary,
            minLines: 4,
            maxLines: 12,
            decoration: const InputDecoration(
              labelText: 'สรุป',
              hintText: 'กด "สร้างสรุป" หรือพิมพ์เอง',
            ),
          ),
          const SizedBox(height: 12),
          const InfoBanner(
            'สรุปเป็นเพียงฉบับร่างจนกว่าคุณจะยืนยัน และไม่ใช่เอกสารทางกฎหมาย',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                key: const Key('wish-save-draft'),
                onPressed: _busy
                    ? null
                    : () => _saveDraft(pid, success: 'บันทึกฉบับร่างแล้ว'),
                child: const Text('บันทึกฉบับร่าง'),
              ),
              FilledButton.icon(
                key: const Key('wish-confirm'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.wishes,
                ),
                onPressed: _busy ? null : () => _confirm(pid),
                icon: const Icon(Icons.check),
                label: const Text('ฉันอนุมัติสรุปนี้'),
              ),
            ],
          ),
        ],
      ),
    ),
  ];
}
