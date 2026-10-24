import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../home/home_screen.dart';
import 'plan_widgets.dart';

/// The Plan tab: wishes, the Living Will and the funeral, for the plan
/// picked in the top bar. The list the talk made stays folded away.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final person = ref.watch(planPersonProvider);
    final plan = ref.watch(planProvider).value;
    final order = ref.watch(orderProvider).value;
    final lw = plan?.items.where((i) => i.action == 'living_will').toList();
    final lwDone = lw != null && lw.every((i) => plan!.isDone(i.id));

    Widget go(String key, String label, String route, {bool filled = false}) {
      final child = Text(label);
      void open() => context.go(route);
      return filled
          ? FilledButton(key: Key(key), onPressed: open, child: child)
          : OutlinedButton(key: Key(key), onPressed: open, child: child);
    }

    return PageScaffold(
      title: tr.navPlan,
      planSwitcher: true,
      children: [
        if (plan != null && plan.renewDue(DateTime.now()))
          RenewBanner(plan: plan),
        SectionCard(
          key: const Key('plan-wishes'),
          title: tr.planWishes,
          subtitle: person == null ? tr.wishesIntro : null,
          icon: Icons.chat_bubble_outline,
          color: AppColors.accentSoft,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              go(
                'wishes-talk-open',
                plan == null ? tr.homeTalkButton : tr.stepContinue,
                '/plan/talk',
                filled: true,
              ),
              go('lp-wishes', tr.wishesCare, '/plan/wishes'),
              go('lp-rights', tr.rightsTitle, '/plan/rights'),
            ],
          ),
        ),
        SectionCard(
          key: const Key('plan-living-will'),
          title: tr.livingWillTitle,
          subtitle: plan == null
              ? null
              : lwDone
              ? tr.lwMade
              : tr.lwToDo,
          icon: Icons.description_outlined,
          child: person != null
              ? Text(
                  tr.ownerDoesThis(person.shortName),
                  key: const Key('plan-living-will-owner'),
                  style: Theme.of(context).textTheme.bodySmall,
                )
              : Align(
                  alignment: Alignment.centerLeft,
                  child: go('lp-lw', tr.open, '/plan/living-will'),
                ),
        ),
        SectionCard(
          key: const Key('plan-funeral'),
          title: tr.funeralTitle,
          subtitle: order == null || order.picks.isEmpty
              ? tr.familyNotChosen
              : order.isConfirmed
              ? tr.planFuneralDone
              : tr.planFuneralStarted,
          icon: Icons.local_florist_outlined,
          child: Align(
            alignment: Alignment.centerLeft,
            child: go('lp-funeral', tr.open, '/plan/funeral'),
          ),
        ),
        if (plan != null)
          Material(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              key: const Key('plan-list'),
              leading: const IconTile(Icons.checklist),
              title: Text(tr.planTitle),
              subtitle: Text(
                tr.planProgress(
                  '${plan.items.length - plan.remaining.length}',
                  '${plan.items.length}',
                ),
              ),
              shape: const Border(),
              collapsedShape: const Border(),
              childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              children: [
                for (final item in plan.items)
                  PlanItemTile(
                    item: item,
                    done: plan.isDone(item.id),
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
