import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../plan/plan_widgets.dart';
import '../plan/question_flow.dart';

/// Onboarding questions, then the personalized plan and the way to keep it.
class QuestionsScreen extends ConsumerWidget {
  const QuestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return DemoScaffold(
      title: tr.titleQuestions,
      showLanguage: true,
      children: [
        Text(tr.questionsTitle, style: t.headlineSmall),
        Text(
          tr.questionsIntro,
          style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        QuestionFlow(
          done: (step, changeLast) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PlanPreview(step: step),
              const SizedBox(height: 14),
              InfoBanner(tr.keepPlanNote, icon: Icons.lock_outline),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    key: const Key('keep-plan'),
                    onPressed: () {
                      ref.read(draftProvider.notifier).markPlanReady();
                      context.go('/signup');
                    },
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: Text(tr.keepPlan),
                  ),
                  OutlinedButton.icon(
                    key: const Key('change-last'),
                    onPressed: changeLast,
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(tr.changeLastAnswer),
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(draftProvider.notifier).markPlanReady();
                      context.go('/signin');
                    },
                    child: Text(tr.haveAccountSignIn),
                  ),
                ],
              ),
            ],
          ),
        ),
        Text(tr.questionsSourceNote, style: t.bodySmall),
      ],
    );
  }
}
