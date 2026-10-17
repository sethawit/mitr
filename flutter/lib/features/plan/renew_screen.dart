import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/preparation.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'plan_widgets.dart';
import 'question_flow.dart';

/// Answer the questions again (every five years, or any time) and replace
/// the plan. Items already done stay done when they are still in the plan.
class RenewScreen extends ConsumerStatefulWidget {
  const RenewScreen({super.key});

  @override
  ConsumerState<RenewScreen> createState() => _RenewScreenState();
}

class _RenewScreenState extends ConsumerState<RenewScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Start from a blank set of answers.
    Future.microtask(() => ref.read(draftProvider.notifier).clear());
  }

  Future<void> _save(List<PrepAnswer> answers) async {
    setState(() => _busy = true);
    final router = GoRouter.of(context);
    final saved = await runMutation(
      context,
      ref,
      (r) => r.plan.savePlan(answers),
      success: context.l10n.renewSaved,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (saved == null) return;
    ref.read(draftProvider.notifier).clear();
    router.go('/plan');
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return DemoScaffold(
      title: tr.titleRenew,
      children: [
        Text(tr.renewTitle, style: Theme.of(context).textTheme.headlineSmall),
        Text(
          tr.renewIntro,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        QuestionFlow(
          done: (step, changeLast) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PlanPreview(step: step),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    key: const Key('renew-save'),
                    onPressed: _busy ? null : () => _save(step.answers),
                    icon: const Icon(Icons.save_outlined),
                    label: Text(tr.renewSave),
                  ),
                  OutlinedButton.icon(
                    onPressed: changeLast,
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(tr.changeLastAnswer),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
