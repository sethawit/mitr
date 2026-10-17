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

/// The whole plan in priority order, with shortcuts to Living Will,
/// Funeral and Documents.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return DemoScaffold(
      title: tr.navPlan,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (key, icon, label, route) in [
              (
                'short-lw',
                Icons.description_outlined,
                tr.livingWillTitle,
                '/plan/living-will',
              ),
              (
                'short-funeral',
                Icons.local_florist_outlined,
                tr.funeralTitle,
                '/plan/funeral',
              ),
              (
                'short-docs',
                Icons.folder_outlined,
                tr.documentsTitle,
                '/plan/documents',
              ),
            ])
              ActionChip(
                key: Key(key),
                avatar: Icon(icon, size: 18),
                label: Text(label),
                onPressed: () => context.go(route),
              ),
          ],
        ),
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
                      onPressed: () => context.go('/plan/renew'),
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
