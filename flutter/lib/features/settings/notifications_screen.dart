import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

typedef Inbox = ({int unread, List<AppNotification> items});

final inboxProvider = FutureProvider<Inbox>((ref) {
  ref.watch(refreshProvider);
  if (ref.watch(accountProvider) == null) {
    return (unread: 0, items: const <AppNotification>[]);
  }
  return ref.watch(reposProvider).care.notifications();
});

/// The bell in the app bar, with the unread count.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(inboxProvider).value?.unread ?? 0;
    return IconButton(
      visualDensity: VisualDensity.compact,
      key: const Key('bell'),
      tooltip: context.l10n.notificationsTitle,
      onPressed: () => context.push('/notifications'),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_none),
      ),
    );
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return PageScaffold(
      title: tr.notificationsTitle,
      actions: [
        TextButton(
          key: const Key('read-all'),
          onPressed: () =>
              runMutation(context, ref, (r) => r.care.markNotificationsRead()),
          child: Text(tr.markAllRead),
        ),
      ],
      children: [
        AsyncBody(
          value: ref.watch(inboxProvider),
          builder: (inbox) => inbox.items.isEmpty
              ? EmptyState(
                  tr.notificationsEmpty,
                  icon: Icons.notifications_none,
                )
              : Column(
                  children: [
                    for (final n in inbox.items)
                      ListTile(
                        key: Key('ntf-${n.id}'),
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          n.read
                              ? Icons.notifications_none
                              : Icons.notifications_active,
                          color: n.read ? AppColors.inkFaint : AppColors.accent,
                        ),
                        title: Text(
                          n.text,
                          style: n.read
                              ? null
                              : const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(fmtDateTime(n.at)),
                        onTap: () async {
                          await runMutation(
                            context,
                            ref,
                            (r) => r.care.markNotificationsRead([n.id]),
                          );
                          if (n.link != null && context.mounted) {
                            context.go(_openCircle(ref, n.link!));
                          }
                        },
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// A link with `?for=` belongs to one circle: switch to it, then go.
String _openCircle(WidgetRef ref, String link) {
  final uri = Uri.parse(link);
  final whose = uri.queryParameters['for'];
  if (whose == null) return link;
  final mine = whose == ref.read(accountProvider)?.personId;
  ref.read(selectedPersonProvider.notifier).select(mine ? null : whose);
  ref
      .read(viewProvider.notifier)
      .set(mine ? AppView.individual : AppView.family);
  final rest = {...uri.queryParameters}..remove('for');
  return Uri(
    path: uri.path,
    queryParameters: rest.isEmpty ? null : rest,
  ).toString();
}
