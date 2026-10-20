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
    final t = Theme.of(context).textTheme;
    return PageScaffold(
      title: tr.navLifePlanning,
      children: [
        Text(
          tr.lifePlanningIntro,
          style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        for (final (key, icon, title, sub, route) in [
          (
            'lp-future',
            Icons.forum_outlined,
            tr.prepareFuture,
            tr.prepareFutureBody,
            '/plan/talk',
          ),
          (
            'lp-lw',
            Icons.description_outlined,
            tr.livingWillTitle,
            tr.lpLivingWillBody,
            '/plan/living-will',
          ),
          (
            'lp-docs',
            Icons.folder_outlined,
            tr.documentsTitle,
            tr.lpDocumentsBody,
            '/plan/documents',
          ),
          (
            'lp-funeral',
            Icons.local_florist_outlined,
            tr.funeralTitle,
            tr.lpFuneralBody,
            '/plan/funeral',
          ),
          (
            'lp-therapy',
            Icons.spa_outlined,
            tr.lpTherapy,
            tr.lpTherapyBody,
            '/plan/therapy',
          ),
          (
            'lp-wishes',
            Icons.favorite_border,
            tr.wishesTitle,
            tr.wishesSubtitle,
            '/care/wishes',
          ),
          (
            'lp-memorial',
            Icons.auto_stories_outlined,
            tr.memorialTitle,
            tr.memorialSubtitle,
            '/care/memorial',
          ),
        ])
          LinkTile(
            key: Key(key),
            icon: icon,
            title: title,
            subtitle: sub,
            onTap: () => context.go(route),
          ),
        Text(tr.yourPlan, style: t.titleMedium),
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
                  subtitle: plan.summary ?? tr.planIntro,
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
                const SizedBox(height: 14),
                SectionCard(
                  title: tr.renewCardTitle,
                  icon: Icons.event_repeat,
                  subtitle: tr.renewCardBody(
                    fmtDate(plan.createdAt),
                    fmtDate(plan.renewAt),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      key: const Key('plan-renew'),
                      onPressed: () => context.go('/plan/talk'),
                      icon: const Icon(Icons.refresh),
                      label: Text(tr.renewStart),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        Text(tr.questionsSourceNote, style: t.bodySmall),
      ],
    );
  }
}
