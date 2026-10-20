import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/insurance.dart';
import '../../data/models/preparation.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../plan/plan_widgets.dart';

/// The current plan at the top, then what is still left to do.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final account = ref.watch(accountProvider)!;
    return PageScaffold(
      title: tr.navHome,
      children: [
        Text(
          tr.homeGreeting(account.name),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        AsyncBody(
          value: ref.watch(summaryProvider),
          builder: (s) => _Protection(summary: s),
        ),
        SectionCard(
          key: const Key('home-talk'),
          title: tr.homeTalkTitle,
          icon: Icons.chat_bubble_outline,
          color: AppColors.accentSoft,
          subtitle: tr.homeTalkBody,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const Key('home-talk-open'),
              onPressed: () => context.go('/plan/talk'),
              icon: const Icon(Icons.mic_none),
              label: Text(tr.homeTalkButton),
            ),
          ),
        ),
        AsyncBody(
          value: ref.watch(planProvider),
          builder: (plan) => plan == null
              ? EmptyState(tr.noPlan, icon: Icons.checklist)
              : _HomeBody(plan: plan),
        ),
      ],
    );
  }
}

/// Where protection stands, and the next few things to do.
class _Protection extends StatelessWidget {
  const _Protection({required this.summary});

  final ProtectionSummary summary;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final lw = switch (summary.livingWill) {
      'made' => tr.lwMade,
      'to_do' => tr.lwToDo,
      _ => tr.lwNotStarted,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          key: const Key('home-protection'),
          title: tr.protectionSummary,
          icon: Icons.shield_outlined,
          child: Column(
            children: [
              KeyValueRow(tr.policiesRecorded, '${summary.policyCount}'),
              KeyValueRow(tr.lifeCover, fmtBaht(summary.lifeCover.toDouble())),
              KeyValueRow(
                tr.beneficiariesRecorded,
                '${summary.beneficiariesRecorded}/${summary.policyCount}',
              ),
              KeyValueRow(tr.livingWillTitle, lw),
            ],
          ),
        ),
        if (summary.nextSteps.isNotEmpty) ...[
          const SizedBox(height: 12),
          SectionCard(
            key: const Key('home-next'),
            title: tr.nextStepsTitle,
            icon: Icons.flag_outlined,
            color: AppColors.peachSoft,
            child: Column(
              children: [
                for (final s in summary.nextSteps)
                  ListTile(
                    key: Key('next-${s.kind}'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.text),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go(s.link),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.plan});

  final CarePlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final remaining = plan.remaining;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (plan.renewDue(DateTime.now())) ...[
          RenewBanner(plan: plan),
          const SizedBox(height: 14),
        ],
        _PlanHero(plan: plan),
        const SizedBox(height: 14),
        SectionCard(
          key: const Key('home-todo'),
          title: tr.homeTodoTitle,
          icon: Icons.task_alt,
          subtitle: remaining.isEmpty
              ? null
              : tr.homeTodoCount('${remaining.length}'),
          child: remaining.isEmpty
              ? EmptyState(tr.homeAllDone, icon: Icons.celebration_outlined)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in remaining)
                      PlanItemTile(
                        item: item,
                        onToggle: (v) => runMutation(
                          context,
                          ref,
                          (r) => r.plan.setItemDone(item.id, v),
                        ),
                        onOpen: () => openPlanItem(context, ref, item),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Dark card summarizing the plan; opens the Plan tab.
class _PlanHero extends StatelessWidget {
  const _PlanHero({required this.plan});

  final CarePlan plan;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final total = plan.items.length;
    final done = total - plan.remaining.length;
    return Pressable(
      key: const Key('home-plan'),
      borderRadius: 24,
      onTap: () => context.go('/plan'),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.hero,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Eyebrow(tr.homePlanEyebrow, color: AppColors.peach),
            const SizedBox(height: 8),
            Text(
              tr.planTitle,
              style: t.headlineSmall?.copyWith(color: AppColors.heroInk),
            ),
            if (plan.summary != null) ...[
              const SizedBox(height: 6),
              Text(
                plan.summary!,
                style: t.bodyMedium?.copyWith(color: AppColors.heroMuted),
              ),
            ],
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 6,
                backgroundColor: const Color(0x33FAF7F2),
                color: AppColors.peach,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  tr.planProgress('$done', '$total'),
                  style: monoStyle(size: 13, color: AppColors.heroInk),
                ),
                Text(
                  tr.planRenewOn(fmtDate(plan.renewAt)),
                  style: t.bodySmall?.copyWith(color: AppColors.heroMuted),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr.homeSeePlan,
                  style: t.labelLarge?.copyWith(color: AppColors.heroInk),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward,
                  size: 18,
                  color: AppColors.heroInk,
                ),
              ],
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
