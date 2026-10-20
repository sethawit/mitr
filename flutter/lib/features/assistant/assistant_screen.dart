import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../hub/hubs.dart';

/// Ask Mitr: answers from reviewed articles only, with the sources shown.
/// It does not read your records or give personal advice.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _input = TextEditingController();
  final _turns = <AssistantTurn>[];
  bool _busy = false;

  Future<void> _ask() async {
    final q = _input.text.trim();
    if (q.length < 2 || _busy) return;
    setState(() => _busy = true);
    final turn = await runMutation(context, ref, (r) => r.care.askAssistant(q));
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (turn != null) {
        _turns.add(turn);
        _input.clear();
      }
    });
  }

  Future<void> _openSource(Source s) async {
    final a = await runMutation(context, ref, (r) => r.care.article(s.id));
    if (a == null || !mounted) return;
    final t = Theme.of(context).textTheme;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.title, style: t.titleLarge),
              const SizedBox(height: 12),
              Text(a.body, style: t.bodyLarge),
              const SizedBox(height: 12),
              Text(
                context.l10n.articleSource(a.source, a.reviewed),
                style: t.bodySmall?.copyWith(color: AppColors.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return PageScaffold(
      title: tr.assistantTitle,
      children: [
        InfoBanner(tr.assistantNote, icon: Icons.info_outline),
        for (final turn in _turns) ...[
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.accentSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(turn.question, style: t.bodyMedium),
            ),
          ),
          Container(
            key: Key('answer-${_turns.indexOf(turn)}'),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: turn.refused ? AppColors.peachSoft : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(turn.answer, style: t.bodyMedium),
                if (turn.sources.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final s in turn.sources)
                        ActionChip(
                          key: Key('source-${s.id}'),
                          avatar: const Icon(
                            Icons.menu_book_outlined,
                            size: 16,
                          ),
                          label: Text(s.title),
                          onPressed: () => _openSource(s),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        TextField(
          key: const Key('assistant-input'),
          controller: _input,
          minLines: 1,
          maxLines: 4,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _ask(),
          decoration: InputDecoration(
            hintText: tr.assistantHint,
            suffixIcon: IconButton(
              key: const Key('assistant-send'),
              tooltip: tr.askSend,
              onPressed: _busy ? null : _ask,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: const Key('assistant-person'),
            icon: const Icon(Icons.support_agent),
            label: Text(tr.talkToPerson),
            onPressed: () => runMutation(context, ref, (r) async {
              await r.care.escalate(
                _turns.isEmpty ? tr.assistantTitle : _turns.last.question,
              );
              return true;
            }, success: tr.supportAsked),
          ),
        ),
        const CrisisCard(),
      ],
    );
  }
}
