import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/common.dart';
import '../../data/models/preparation.dart';
import '../../data/models/vault.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// Screens a plan item opens, keyed by the backend's `action` code.
const planActionRoutes = {
  'living_will': '/plan/living-will',
  'funeral': '/plan/funeral',
  'documents': '/plan/documents',
  'message': '/plan/documents',
  'family': '/settings/family',
  'therapy': '/plan/therapy',
};

/// `service:<kind>` actions ask the team to call instead of opening a screen.
ServiceKind? serviceFor(String? action) => switch (action) {
  'service:lawyer' => ServiceKind.lawyer,
  'service:cleaning' => ServiceKind.cleaning,
  _ => null,
};

bool canOpen(PrepItem item) =>
    planActionRoutes.containsKey(item.action) ||
    serviceFor(item.action) != null;

Future<void> openPlanItem(
  BuildContext context,
  WidgetRef ref,
  PrepItem item,
) async {
  final route = planActionRoutes[item.action];
  if (route != null) {
    context.go(route);
    return;
  }
  final kind = serviceFor(item.action);
  if (kind != null) await requestService(context, ref, kind);
}

/// Confirms, then asks the team to call about [kind].
Future<void> requestService(
  BuildContext context,
  WidgetRef ref,
  ServiceKind kind,
) async {
  final tr = context.l10n;
  final ok = await confirmDialog(
    context,
    title: kind.label(tr),
    body: tr.serviceConfirmBody,
    confirm: tr.serviceConfirm,
  );
  if (!ok || !context.mounted) return;
  await runMutation(
    context,
    ref,
    (r) => r.services.request(kind),
    success: tr.serviceSent,
  );
}

/// One plan item. With [onToggle] it gets a done checkbox; with [onOpen] the
/// row opens the screen that helps with it.
class PlanItemTile extends StatelessWidget {
  const PlanItemTile({
    super.key,
    required this.item,
    this.done = false,
    this.onToggle,
    this.onOpen,
  });

  final PrepItem item;
  final bool done;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final open = onOpen != null && canOpen(item) ? onOpen : null;
    final row = Padding(
      key: Key('item-${item.id}'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onToggle != null)
            Checkbox(
              key: Key('done-${item.id}'),
              value: done,
              onChanged: (v) => onToggle!(v ?? false),
            )
          else
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 2, 12, 0),
              child: Icon(Icons.check_circle_outline, color: AppColors.accent),
            ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: onToggle != null ? 10 : 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: t.titleSmall?.copyWith(
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? AppColors.inkMuted : null,
                    ),
                  ),
                  // The screen it opens explains the step itself.
                  if (open == null) ...[
                    const SizedBox(height: 2),
                    Text(item.detail, style: t.bodySmall),
                  ],
                ],
              ),
            ),
          ),
          if (open != null)
            const Padding(
              padding: EdgeInsets.only(top: 10, left: 8),
              child: Icon(Icons.chevron_right, color: AppColors.inkMuted),
            ),
        ],
      ),
    );
    if (open == null) return row;
    return InkWell(
      key: Key('open-${item.id}'),
      onTap: open,
      borderRadius: BorderRadius.circular(12),
      child: row,
    );
  }
}

/// The finished plan before sign-up: read-only items in priority order.
class PlanPreview extends StatelessWidget {
  const PlanPreview({super.key, required this.step});

  final PrepStep step;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('plan-preview'),
      title: tr.planTitle,
      icon: Icons.checklist,
      color: AppColors.accentSoft,
      subtitle: step.summary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final i in step.plan) PlanItemTile(item: i)],
      ),
    );
  }
}
