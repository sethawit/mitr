import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

class OrganizerRequestsScreen extends ConsumerWidget {
  const OrganizerRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final me = ref.watch(currentUserProvider);
    final requests = ref.watch(organizerRequestsProvider(me.id));

    return DemoScaffold(
      title: tr.quoteRequests,
      maxWidth: 1000,
      children: [
        Text(me.name, style: Theme.of(context).textTheme.titleLarge),
        InfoBanner(tr.organizerBanner),
        InfoBanner(
          tr.partnerFeeNote,
          icon: Icons.lightbulb_outline,
          color: AppColors.demo,
        ),
        AsyncBody(
          value: requests,
          builder: (list) => list.isEmpty
              ? EmptyState(tr.noRequests, icon: Icons.inbox_outlined)
              : Column(
                  children: [
                    for (final r in list)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          key: Key('org-request-${r.id}'),
                          leading: const Icon(Icons.local_florist_outlined),
                          title: Text(
                            r.detailsWithheld
                                ? tr.requestWithheld(r.id)
                                : (r.minimalDetails['family'] ?? r.id),
                          ),
                          subtitle: Text(
                            tr.receivedAt(fmtDateTime(r.createdAt)),
                          ),
                          trailing: StatusChip(
                            funeralRequestStatusLabel(tr, r.status),
                            color: AppColors.wishes,
                          ),
                          onTap: () =>
                              context.go('/organizer/requests/${r.id}'),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
