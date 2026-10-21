import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../home/home_screen.dart';
import 'plan_widgets.dart';
import '../hub/hubs.dart';

/// My wishes: talk to Mitr first, then the Living Will and care wishes.
/// The plan the talk made stays folded away until asked for.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final plan = ref.watch(planProvider).value;
    final lw = plan?.items.where((i) => i.action == 'living_will').toList();
    final lwDone = lw != null && lw.every((i) => plan!.isDone(i.id));
    return PageScaffold(
      title: tr.navWishes,
      children: [
        if (plan != null && plan.renewDue(DateTime.now()))
          RenewBanner(plan: plan),
        SectionCard(
          key: const Key('wishes-talk'),
          title: tr.homeTalkTitle,
          subtitle: tr.wishesIntro,
          icon: Icons.chat_bubble_outline,
          color: AppColors.accentSoft,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const Key('wishes-talk-open'),
              onPressed: () => context.go('/plan/talk'),
              icon: const Icon(Icons.mic_none),
              label: Text(plan == null ? tr.homeTalkButton : tr.stepContinue),
            ),
          ),
        ),
        TileGroup(
          children: [
            LinkTile(
              key: const Key('lp-lw'),
              icon: Icons.description_outlined,
              title: tr.livingWillTitle,
              subtitle: plan == null
                  ? null
                  : lwDone
                  ? tr.lwMade
                  : tr.lwToDo,
              onTap: () => context.go('/plan/living-will'),
            ),
            LinkTile(
              key: const Key('lp-wishes'),
              icon: Icons.favorite_border,
              title: tr.wishesCare,
              onTap: () => context.go('/plan/wishes'),
            ),
            LinkTile(
              key: const Key('lp-rights'),
              icon: Icons.health_and_safety_outlined,
              title: tr.rightsTitle,
              onTap: () => context.go('/plan/rights'),
            ),
          ],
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
