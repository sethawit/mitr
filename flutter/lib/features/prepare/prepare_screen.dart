import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/preparation.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// App screens a plan item can open, keyed by the backend's `action` code.
const prepActionRoutes = {
  'values': '/patient/wishes/values',
  'living_will': '/patient/wishes/living-will',
  'funeral': '/patient/wishes/funeral',
  'contacts': '/patient/wishes/contacts',
  'documents': '/patient/wishes/documents',
  'insurance': '/patient/wishes/insurance',
  'last_will': '/patient/wishes/last-will',
};

/// One question at a time; the backend picks the next one from the answers
/// so far, then returns the plan of things to prepare.
class PrepareScreen extends ConsumerStatefulWidget {
  const PrepareScreen({super.key});

  @override
  ConsumerState<PrepareScreen> createState() => _PrepareScreenState();
}

class _PrepareScreenState extends ConsumerState<PrepareScreen> {
  /// Unsent selections, kept per question so Back shows the earlier answer.
  final _drafts = <String, PrepAnswer>{};
  final _text = TextEditingController();
  String? _textFor;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send(String pid, List<PrepAnswer> answers) async {
    setState(() => _busy = true);
    await runMutation(context, ref, (r) => r.preparation.next(pid, answers));
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _back(String pid, PrepStep step) {
    final last = step.answers.last;
    _drafts[last.questionId] = last;
    return _send(pid, step.answers.sublist(0, step.answers.length - 1));
  }

  Future<void> _startOver(String pid) async {
    final tr = context.l10n;
    final ok = await confirmDialog(
      context,
      title: tr.prepStartOverTitle,
      body: tr.prepStartOverBody,
      confirm: tr.prepStartOver,
    );
    if (!ok) return;
    _drafts.clear();
    await _send(pid, const []);
  }

  void _toggle(PrepQuestion q, PrepOption o) {
    final current = _drafts[q.id]?.optionIds ?? const <String>[];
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
    setState(
      () => _drafts[q.id] = PrepAnswer(questionId: q.id, optionIds: ids),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final step = ref.watch(preparationProvider(pid));

    return DemoScaffold(
      title: tr.navPrepare,
      children: [
        Text(tr.prepTitle, style: Theme.of(context).textTheme.headlineSmall),
        Text(tr.prepIntro),
        AsyncBody(
          value: step,
          builder: (s) => s.isDone
              ? _PlanView(
                  step: s,
                  busy: _busy,
                  onBack: () => _back(pid, s),
                  onStartOver: () => _startOver(pid),
                )
              : _questionCard(pid, s),
        ),
        Text(tr.prepSourceNote, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _questionCard(String pid, PrepStep s) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final q = s.question!;
    if (q.type == PrepAnswerType.text && _textFor != q.id) {
      _textFor = q.id;
      _text.text = _drafts[q.id]?.text ?? '';
    }
    final draft = _drafts[q.id];
    final ready = switch (q.type) {
      PrepAnswerType.text => true,
      _ => draft != null && draft.optionIds.isNotEmpty,
    };
    PrepAnswer answer() => q.type == PrepAnswerType.text
        ? PrepAnswer(questionId: q.id, text: _text.text.trim())
        : draft!;

    return Card(
      key: Key('prep-q-${q.id}'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: s.progress),
            const SizedBox(height: 6),
            Text(
              tr.prepAnswered('${s.answers.length}'),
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
                key: const Key('prep-text'),
                controller: _text,
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(hintText: tr.prepTypeHint),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final o in q.options)
                    FilterChip(
                      key: Key('prep-opt-${o.id}'),
                      label: Text(o.label),
                      selected: draft?.has(o.id) ?? false,
                      showCheckmark: q.type == PrepAnswerType.multi,
                      onSelected: _busy ? null : (_) => _toggle(q, o),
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
                    key: const Key('prep-back'),
                    onPressed: _busy ? null : () => _back(pid, s),
                    icon: const Icon(Icons.arrow_back),
                    label: Text(tr.prepBack),
                  ),
                FilledButton(
                  key: const Key('prep-next'),
                  onPressed: _busy || !ready
                      ? null
                      : () => _send(pid, [...s.answers, answer()]),
                  child: Text(
                    q.optional && q.type == PrepAnswerType.text
                        ? '${tr.prepNext} / ${tr.prepSkip}'
                        : tr.prepNext,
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

class _PlanView extends StatelessWidget {
  const _PlanView({
    required this.step,
    required this.busy,
    required this.onBack,
    required this.onStartOver,
  });

  final PrepStep step;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onStartOver;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('prep-plan'),
      title: tr.prepPlanTitle,
      icon: Icons.checklist,
      color: AppColors.wishesSoft,
      subtitle: tr.prepPlanIntro,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in step.plan)
            ListTile(
              key: Key('prep-item-${item.id}'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle_outline),
              title: Text(item.title),
              subtitle: Text(item.detail),
              trailing: switch (prepActionRoutes[item.action]) {
                final route? => TextButton(
                  onPressed: () => context.go(route),
                  child: Text(tr.prepOpen),
                ),
                null => null,
              },
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: const Key('prep-change-last'),
                onPressed: busy ? null : onBack,
                icon: const Icon(Icons.edit_outlined),
                label: Text(tr.prepChangeLast),
              ),
              TextButton.icon(
                key: const Key('prep-start-over'),
                onPressed: busy ? null : onStartOver,
                icon: const Icon(Icons.restart_alt),
                label: Text(tr.prepStartOver),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
