import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/preparation.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// One question at a time; the backend picks the next one from the answers
/// so far. Answers live in [draftProvider], so leaving and coming back
/// resumes. [done] renders the finished plan.
class QuestionFlow extends ConsumerStatefulWidget {
  const QuestionFlow({super.key, required this.done});

  final Widget Function(PrepStep step, VoidCallback changeLast) done;

  @override
  ConsumerState<QuestionFlow> createState() => _QuestionFlowState();
}

class _QuestionFlowState extends ConsumerState<QuestionFlow> {
  /// Unsent selections, kept per question so Back shows the earlier answer.
  final _picks = <String, PrepAnswer>{};
  final _text = TextEditingController();
  String? _textFor;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send(List<PrepAnswer> answers) =>
      ref.read(draftProvider.notifier).setAnswers(answers);

  void _back(PrepStep step) {
    final last = step.answers.last;
    _picks[last.questionId] = last;
    _send(step.answers.sublist(0, step.answers.length - 1));
  }

  void _toggle(PrepQuestion q, PrepOption o) {
    final current = _picks[q.id]?.optionIds ?? const <String>[];
    final List<String> ids;
    if (q.type == PrepAnswerType.single) {
      ids = [o.id];
    } else if (current.contains(o.id)) {
      ids = [...current]..remove(o.id);
    } else if (o.exclusive) {
      ids = [o.id];
    } else {
      final exclusive = {
        for (final x in q.options)
          if (x.exclusive) x.id,
      };
      ids = [...current.where((c) => !exclusive.contains(c)), o.id];
    }
    setState(() => _picks[q.id] = PrepAnswer(questionId: q.id, optionIds: ids));
  }

  @override
  Widget build(BuildContext context) {
    final step = ref.watch(draftStepProvider);
    // Keep the last question on screen while the next one loads.
    final busy = step.isLoading;
    if (step.hasValue) {
      final s = step.requireValue;
      return s.isDone ? widget.done(s, () => _back(s)) : _questionCard(s, busy);
    }
    return AsyncBody(value: step, builder: (_) => const SizedBox.shrink());
  }

  Widget _questionCard(PrepStep s, bool busy) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final q = s.question!;
    if (q.type == PrepAnswerType.text && _textFor != q.id) {
      _textFor = q.id;
      _text.text = _picks[q.id]?.text ?? '';
    }
    final pick = _picks[q.id];
    final ready =
        q.type == PrepAnswerType.text || (pick?.optionIds.isNotEmpty ?? false);
    PrepAnswer answer() => q.type == PrepAnswerType.text
        ? PrepAnswer(questionId: q.id, text: _text.text.trim())
        : pick!;

    return Card(
      key: Key('q-${q.id}'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: s.progress),
            const SizedBox(height: 6),
            Text(
              tr.answeredCount('${s.answers.length}'),
              style: monoStyle(size: 12, color: AppColors.inkMuted),
            ),
            const SizedBox(height: 16),
            Text(q.text, style: t.titleLarge),
            if (q.help != null) ...[
              const SizedBox(height: 6),
              Text(q.help!, style: t.bodyMedium),
            ],
            const SizedBox(height: 16),
            if (q.type == PrepAnswerType.text)
              TextField(
                key: const Key('q-text'),
                controller: _text,
                minLines: 2,
                maxLines: 5,
                decoration: InputDecoration(hintText: tr.typeHere),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final o in q.options)
                    FilterChip(
                      key: Key('opt-${o.id}'),
                      label: Text(o.label),
                      selected: pick?.has(o.id) ?? false,
                      showCheckmark: q.type == PrepAnswerType.multi,
                      onSelected: busy ? null : (_) => _toggle(q, o),
                    ),
                ],
              ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (s.answers.isEmpty) const SizedBox.shrink(),
                if (s.answers.isNotEmpty)
                  TextButton.icon(
                    key: const Key('q-back'),
                    onPressed: busy ? null : () => _back(s),
                    icon: const Icon(Icons.arrow_back),
                    label: Text(tr.back),
                  ),
                FilledButton(
                  key: const Key('q-next'),
                  onPressed: busy || !ready
                      ? null
                      : () => _send([...s.answers, answer()]),
                  child: Text(
                    q.optional && q.type == PrepAnswerType.text
                        ? tr.nextOrSkip
                        : tr.next,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
