import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../home/home_screen.dart';
import 'plan_widgets.dart';
import '../hub/hubs.dart';

/// The whole plan in priority order, with shortcuts to Living Will,
/// Funeral and Documents.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    Widget link(String key, IconData icon, String title, String route) =>
        LinkTile(
          key: Key(key),
          icon: icon,
          title: title,
          onTap: () => context.go(route),
        );
    return PageScaffold(
      title: tr.navLifePlanning,
      children: [
        AsyncBody(
          value: ref.watch(planProvider),
          builder: (plan) {
            if (plan == null) {
              return EmptyState(tr.noPlan, icon: Icons.checklist);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (plan.renewDue(DateTime.now())) ...[
                  RenewBanner(plan: plan),
                  const SizedBox(height: 14),
                ],
                SectionCard(
                  key: const Key('plan-list'),
                  title: tr.planTitle,
                  icon: Icons.checklist,
                  color: AppColors.accentSoft,
                  subtitle: tr.renewCardBody(
                    fmtDate(plan.createdAt),
                    fmtDate(plan.renewAt),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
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
          },
        ),
        TileGroup(
          title: tr.planGroupAhead,
          children: [
            link(
              'lp-future',
              Icons.forum_outlined,
              tr.prepareFuture,
              '/plan/talk',
            ),
            link(
              'lp-lw',
              Icons.description_outlined,
              tr.livingWillTitle,
              '/plan/living-will',
            ),
            link(
              'lp-rights',
              Icons.health_and_safety_outlined,
              tr.rightsTitle,
              '/plan/rights',
            ),
            link(
              'lp-wishes',
              Icons.favorite_border,
              tr.wishesTitle,
              '/care/wishes',
            ),
          ],
        ),
        TileGroup(
          title: tr.planGroupAfter,
          children: [
            link(
              'lp-funeral',
              Icons.local_florist_outlined,
              tr.funeralTitle,
              '/plan/funeral',
            ),
            link(
              'lp-therapy',
              Icons.spa_outlined,
              tr.lpTherapy,
              '/plan/therapy',
            ),
            link(
              'lp-docs',
              Icons.folder_outlined,
              tr.documentsTitle,
              '/plan/documents',
            ),
            link(
              'lp-memorial',
              Icons.auto_stories_outlined,
              tr.memorialTitle,
              '/care/memorial',
            ),
          ],
        ),
      ],
    );
  }
}
