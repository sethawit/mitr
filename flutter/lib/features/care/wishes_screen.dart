import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

String wishesHeading(AppLocalizations tr, String key) => switch (key) {
  'care' => tr.wishCare,
  'funeral' => tr.wishFuneral,
  'people' => tr.wishPeople,
  'practical' => tr.wishPractical,
  _ => tr.wishMessages,
};

/// The patient's wishes in their own words. The AI care coordinator drafts
/// them from the conversation; the patient edits and approves. Family
/// members who may see the plan read the approved version.
class WishesScreen extends ConsumerWidget {
  const WishesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final isPatient = ref.watch(accountProvider)?.isPatient ?? false;
    return PageScaffold(
      title: tr.wishesTitle,
      children: [
        AsyncBody(
          value: ref.watch(wishesProvider),
          builder: (w) => isPatient
              ? _Editor(key: ValueKey(w.approvedAt), saved: w)
              : _Read(wishes: w),
        ),
      ],
    );
  }
}

class _Read extends StatelessWidget {
  const _Read({required this.wishes});

  final Wishes wishes;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    if (wishes.approvedAt == null || wishes.isEmpty) {
      return EmptyState(tr.wishesNone, icon: Icons.favorite_border);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr.wishesApprovedOn(fmtDate(wishes.approvedAt)),
          style: t.bodySmall,
        ),
        const SizedBox(height: 10),
        for (final k in Wishes.keys)
          if ((wishes.lists[k] ?? const []).isNotEmpty) ...[
            SectionCard(
              title: wishesHeading(tr, k),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in wishes.lists[k]!)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('•  $line', style: t.bodyMedium),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({super.key, required this.saved});

  final Wishes saved;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late Map<String, TextEditingController> _fields;
  String? _source;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _fill(widget.saved);
  }

  void _fill(Wishes w) {
    _fields = {
      for (final k in Wishes.keys)
        k: TextEditingController(text: (w.lists[k] ?? const []).join('\n')),
    };
  }

  Future<void> _draft() async {
    setState(() => _busy = true);
    final chat = ref.read(draftProvider).chat;
    final transcript = chat.messages.map((m) => m.toJson()).toList();
    final d = await runMutation(
      context,
      ref,
      (r) => r.care.draftWishes(transcript),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (d != null) {
        _fill(d);
        _source = d.source;
      }
    });
  }

  Future<void> _approve() async {
    final tr = context.l10n;
    final w = Wishes(
      lists: {
        for (final e in _fields.entries)
          e.key: e.value.text
              .split('\n')
              .map((l) => l.trim())
              .where((l) => l.isNotEmpty)
              .toList(),
      },
    );
    await runMutation(
      context,
      ref,
      (r) => r.care.approveWishes(w),
      success: tr.wishesApproved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr.wishesIntro,
          style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              key: const Key('wishes-draft'),
              onPressed: _busy ? null : _draft,
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: Text(_busy ? tr.wishesDrafting : tr.wishesDraft),
            ),
            if (widget.saved.approvedAt != null)
              Text(
                tr.wishesApprovedOn(fmtDate(widget.saved.approvedAt)),
                style: t.bodySmall,
              ),
          ],
        ),
        if (_source != null) ...[
          const SizedBox(height: 10),
          InfoBanner(
            _source == 'ai' ? tr.wishesFromAi : tr.wishesFromPlan,
            icon: Icons.info_outline,
          ),
        ],
        const SizedBox(height: 14),
        for (final k in Wishes.keys) ...[
          Text(wishesHeading(tr, k), style: t.titleSmall),
          const SizedBox(height: 6),
          TextField(
            key: Key('wishes-$k'),
            controller: _fields[k],
            minLines: 2,
            maxLines: 8,
            decoration: InputDecoration(hintText: tr.wishesLineHint),
          ),
          const SizedBox(height: 14),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const Key('wishes-approve'),
            onPressed: _approve,
            icon: const Icon(Icons.check),
            label: Text(tr.wishesApprove),
          ),
        ),
      ],
    );
  }
}
