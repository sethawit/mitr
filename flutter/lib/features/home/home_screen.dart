import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/preparation.dart';
import '../family/family_home_screen.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

enum _Stage { todo, started, done }

/// "Start here": the three things Mitr helps with, in order, each with one
/// button. The first one not done is the one to do next.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final account = ref.watch(accountProvider)!;
    final plan = ref.watch(planProvider).value;
    final order = ref.watch(orderProvider).value;
    final members = ref.watch(membersProvider).value;

    final lwItems = plan?.items.where((i) => i.action == 'living_will');
    final steps = [
      (
        key: 'wishes',
        title: tr.step1Title,
        body: tr.step1Body,
        route: plan == null ? '/plan/talk' : '/plan',
        stage: plan == null
            ? _Stage.todo
            : lwItems!.every((i) => plan.isDone(i.id))
            ? _Stage.done
            : _Stage.started,
      ),
      (
        key: 'funeral',
        title: tr.step2Title,
        body: tr.step2Body,
        route: '/plan/funeral',
        stage: order == null || order.picks.isEmpty
            ? _Stage.todo
            : order.isConfirmed
            ? _Stage.done
            : _Stage.started,
      ),
      (
        key: 'family',
        title: tr.step3Title,
        body: tr.step3Body,
        route: '/family',
        stage: members == null || members.isEmpty ? _Stage.todo : _Stage.done,
      ),
    ];
    final done = steps.where((s) => s.stage == _Stage.done).length;
    final next = steps.indexWhere((s) => s.stage != _Stage.done);

    return PageScaffold(
      title: tr.startTitle,
      planSwitcher: true,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.homeGreeting(account.name), style: t.headlineSmall),
            const SizedBox(height: 4),
            Text(
              tr.startIntro,
              style: t.bodyLarge?.copyWith(color: AppColors.inkMuted),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: done / steps.length,
                minHeight: 6,
                backgroundColor: AppColors.border,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tr.startProgress('$done', '${steps.length}'),
              key: const Key('start-progress'),
              style: monoStyle(size: 13, color: AppColors.inkMuted),
            ),
          ],
        ),
        if (ref.watch(planPersonProvider) == null)
          const PassingReportBanner()
        else
          const CaseSection(),
        if (plan != null && plan.renewDue(DateTime.now()))
          RenewBanner(plan: plan),
        for (final (i, s) in steps.indexed)
          Reveal(
            index: i,
            child: _StepCard(
              key: Key('step-${s.key}'),
              number: i + 1,
              title: s.title,
              body: s.body,
              stage: s.stage,
              isNext: i == next,
              onTap: () => context.go(s.route),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('open-guide'),
            onPressed: () => context.go('/guide'),
            icon: const Icon(Icons.help_outline),
            label: Text(tr.guideOpen),
          ),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    super.key,
    required this.number,
    required this.title,
    required this.body,
    required this.stage,
    required this.isNext,
    required this.onTap,
  });

  final int number;
  final String title;
  final String body;
  final _Stage stage;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final isDone = stage == _Stage.done;
    final label = switch (stage) {
      _Stage.todo => tr.stepStart,
      _Stage.started => tr.stepContinue,
      _Stage.done => tr.stepReview,
    };
    final button = isNext
        ? FilledButton(
            key: const Key('step-go'),
            onPressed: onTap,
            child: Text(label),
          )
        : OutlinedButton(
            key: const Key('step-go'),
            onPressed: onTap,
            child: Text(label),
          );
    return Pressable(
      borderRadius: 20,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isNext ? AppColors.accentSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isNext ? AppColors.accent : AppColors.border,
            width: isNext ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: isDone
                  ? AppColors.accent
                  : AppColors.surfaceSunken,
              child: isDone
                  ? const Icon(Icons.check, size: 20, color: AppColors.heroInk)
                  : Text(
                      '$number',
                      style: monoStyle(size: 15, color: AppColors.accent),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleMedium),
                  const SizedBox(height: 2),
                  Text(isDone ? tr.stepDoneLabel : body, style: t.bodySmall),
                  const SizedBox(height: 12),
                  button,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The plan is reviewed every five years.
class RenewBanner extends StatelessWidget {
  const RenewBanner({super.key, required this.plan});

  final CarePlan plan;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('renew-banner'),
      title: tr.renewTitle,
      icon: Icons.event_repeat,
      color: AppColors.peachSoft,
      subtitle: tr.renewBody(fmtDate(plan.createdAt)),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(
          key: const Key('renew-start'),
          onPressed: () => context.go('/plan/talk'),
          child: Text(tr.renewStart),
        ),
      ),
    );
  }
}

/// Someone in the family reported that this person passed away. They are
/// reading it, so they can say it was a mistake before staff act on it.
class PassingReportBanner extends ConsumerWidget {
  const PassingReportBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final report = ref.watch(passingReportProvider).value;
    if (report?.status == 'verified') {
      return SectionCard(
        key: const Key('passing-verified'),
        title: tr.passingVerifiedSelfTitle,
        icon: Icons.report_outlined,
        color: AppColors.dangerSoft,
        subtitle: tr.passingVerifiedSelfBody,
        child: const Align(
          alignment: Alignment.centerLeft,
          child: DisputePassingButton(filled: true),
        ),
      );
    }
    if (report?.status == 'disputed') {
      return SectionCard(
        key: const Key('passing-disputed'),
        title: tr.caseDisputedTitle,
        icon: Icons.pause_circle_outline,
        color: AppColors.peachSoft,
        subtitle: tr.caseDisputedBody,
        child: const TeamContact(),
      );
    }
    if (report?.status case null || 'none') return const SizedBox.shrink();
    return SectionCard(
      key: const Key('passing-report'),
      title: tr.passingReportTitle,
      icon: Icons.report_outlined,
      color: AppColors.dangerSoft,
      subtitle: tr.passingReportBody,
      child: Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(
          key: const Key('passing-withdraw'),
          onPressed: () => runMutation(
            context,
            ref,
            (r) => r.services.withdrawPassingReport(),
            success: tr.passingReportWithdrawn,
          ),
          child: Text(tr.passingReportWithdraw),
        ),
      ),
    );
  }
}
