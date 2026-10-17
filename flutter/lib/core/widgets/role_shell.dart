import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/people.dart';
import '../../l10n/l10n.dart';
import '../demo/demo_session.dart';

class ShellDestination {
  const ShellDestination(this.label, this.icon, this.path);
  final String Function(AppLocalizations l) label;
  final IconData icon;
  final String path;
}

/// One responsive shell for every role: bottom navigation on phones,
/// navigation rail on tablet / Flutter Web dashboards.
class RoleShell extends ConsumerWidget {
  const RoleShell({
    super.key,
    required this.role,
    required this.destinations,
    required this.child,
  });

  final UserRole role;
  final List<ShellDestination> destinations;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // During a role switch the old shell is still mounted for a frame until
    // the router redirects; drop its screens so they never rebuild with a
    // persona they were not written for.
    if (ref.watch(sessionProvider).user?.role != role) {
      return const SizedBox.shrink();
    }
    final location = GoRouterState.of(context).uri.path;
    var index = destinations.lastIndexWhere((d) => location.startsWith(d.path));
    if (index < 0) index = 0;
    void go(int i) => context.go(destinations[i].path);

    if (destinations.length < 2) return child;

    final wide = MediaQuery.sizeOf(context).width >= 900;
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: go,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    label: Text(d.label(context.l10n)),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: go,
        destinations: [
          for (final d in destinations)
            NavigationDestination(
              icon: Icon(d.icon),
              label: d.label(context.l10n),
            ),
        ],
      ),
    );
  }
}
