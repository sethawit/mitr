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
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'after_loss.dart';

enum _Stage { todo, started, done }

/// Who a step belongs to. Only the person whose plan it is can approve
/// their wishes, make their Living Will, write their messages and choose
/// what each person sees; the rest anyone helping them can do.
enum _Owner { patient, helper }

/// One checklist for the plan picked in the top bar. Each step says who
/// does it; the first not done that the viewer can do is the one to do
/// next. Once that person's passing is reported it gives way to
/// [AfterLossHome].
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final account = ref.watch(accountProvider)!;
    final person = ref.watch(planPersonProvider);
    if (person != null) {
      final view = ref.watch(familyViewProvider);
      if (view.value?.passing case final stage?) {
        return AfterLossHome(person: person, view: view.value!, stage: stage);
      }
      // Not the planning steps for a moment before the loss shows.
      if (!view.hasValue && view.isLoading) {
        return PageScaffold(
          title: tr.navHome,
          planSwitcher: true,
          children: const [Center(child: CircularProgressIndicator())],
        );
      }
    }
    final plan = ref.watch(planProvider).value;
    final wishes = ref.watch(wishesProvider).value;
    final order = ref.watch(orderProvider).value;
    final members = ref.watch(membersProvider).value ?? const [];
    final files = ref.watch(filesProvider).value ?? const [];
    final items = ref.watch(vaultItemsProvider).value ?? const [];
    final messages = ref.watch(messagesProvider).value ?? const [];
    final therapy = ref.watch(therapyPlansProvider).value ?? const [];

    _Stage doneIf(bool done) => done ? _Stage.done : _Stage.todo;
    final lwItems = plan?.items.where((i) => i.action == 'living_will');
    final steps = [
      (
        key: 'wishes',
        owner: _Owner.helper,
        title: tr.stepTalkTitle,
        body: tr.stepTalkBody,
        route: plan == null ? '/plan/talk' : '/plan',
        stage: doneIf(plan != null),
      ),
      (
        key: 'approve',
        owner: _Owner.patient,
        title: tr.stepApproveTitle,
        body: tr.stepApproveBody,
        route: '/plan/wishes',
        stage: doneIf(wishes?.approvedAt != null),
      ),
      (
        key: 'living-will',
        owner: _Owner.patient,
        title: tr.stepLivingWillTitle,
        body: tr.stepLivingWillBody,
        route: person == null ? '/plan/living-will' : '/plan',
        stage: doneIf(plan != null && lwItems!.every((i) => plan.isDone(i.id))),
      ),
      (
        key: 'funeral',
        owner: _Owner.helper,
        title: tr.stepFuneralTitle,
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
        owner: _Owner.helper,
        title: tr.stepInviteTitle,
        body: tr.stepInviteBody,
        route: '/family/members',
        stage: doneIf(members.isNotEmpty),
      ),
      (
        key: 'sharing',
        owner: _Owner.patient,
        title: tr.stepSharingTitle,
        body: tr.stepSharingBody,
        route: '/family/members',
        stage: doneIf(members.any((m) => m.permissions.isNotEmpty)),
      ),
      (
        key: 'documents',
        owner: _Owner.helper,
        title: tr.stepDocumentsTitle,
        body: tr.stepDocumentsBody,
        route: '/family/vault',
        stage: doneIf(files.isNotEmpty || items.isNotEmpty),
      ),
      (
        key: 'messages',
        owner: _Owner.patient,
        title: tr.stepMessagesTitle,
        body: tr.stepMessagesBody,
        route: '/family/vault',
        stage: doneIf(messages.isNotEmpty),
      ),
      (
        key: 'therapy',
        owner: _Owner.helper,
        title: tr.stepTherapyTitle,
        body: tr.stepTherapyBody,
        route: '/family/therapy',
        stage: doneIf(therapy.isNotEmpty),
      ),
    ];
    bool mine(_Owner o) => person == null || o == _Owner.helper;
    final done = steps.where((s) => s.stage == _Stage.done).length;
    final next = steps.indexWhere(
      (s) => s.stage != _Stage.done && mine(s.owner),
    );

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
        if (person == null) const PassingReportBanner(),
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
              owner: mine(s.owner) ? tr.ownerYou : person!.shortName,
              note: mine(s.owner) || s.stage == _Stage.done
                  ? null
                  : tr.ownerDoesThis(person!.shortName),
              stage: s.stage,
              isNext: i == next,
              onTap: () => context.go(s.route),
            ),
          ),
        if (person != null) const ReportPassingCard(),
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

/// One step: number or tick, who does it, and one button. The step to do
/// next is highlighted and says what it involves. A step that belongs to
/// someone else says so instead of offering a button.
class _StepCard extends StatelessWidget {
  const _StepCard({
    super.key,
    required this.number,
    required this.title,
    required this.body,
    required this.owner,
    required this.note,
    required this.stage,
    required this.isNext,
    required this.onTap,
  });

  final int number;
  final String title;
  final String body;
  final String owner;

  /// Set when the step is someone else's to do.
  final String? note;
  final _Stage stage;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final isDone = stage == _Stage.done;
    final open = note == null ? onTap : null;
    final label = switch (stage) {
      _Stage.todo => tr.stepStart,
      _Stage.started => tr.stepContinue,
      _Stage.done => tr.stepReview,
    };
    final button = isNext
        ? FilledButton(
            key: const Key('step-go'),
            onPressed: open,
            child: Text(label),
          )
        : OutlinedButton(
            key: const Key('step-go'),
            onPressed: open,
            child: Text(label),
          );
    return Pressable(
      borderRadius: 20,
      onTap: open,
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(title, style: t.titleMedium)),
                      const SizedBox(width: 8),
                      OwnerTag(owner),
                    ],
                  ),
                  if (isNext) ...[
                    const SizedBox(height: 2),
                    Text(body, style: t.bodySmall),
                  ],
                  const SizedBox(height: 12),
                  if (note != null)
                    Text(
                      note!,
                      key: const Key('step-owner-note'),
                      style: t.bodySmall?.copyWith(color: AppColors.inkMuted),
                    )
                  else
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

/// "You" or the name of the person who does the step.
class OwnerTag extends StatelessWidget {
  const OwnerTag(this.owner, {super.key});

  final String owner;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('step-owner'),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.surfaceSunken,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      owner,
      style: Theme.of(
        context,
      ).textTheme.labelSmall?.copyWith(color: AppColors.inkMuted),
    ),
  );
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
