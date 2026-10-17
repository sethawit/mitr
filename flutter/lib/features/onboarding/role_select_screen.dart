import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../data/mock/seed.dart';

class RoleSelectScreen extends ConsumerWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ModeBanner(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Eyebrow('สาธิตเท่านั้น'),
                          const SizedBox(height: 8),
                          Text(
                            'เลือกบทบาทสาธิต (DEMO)',
                            style: t.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'ทุกคนในรายการเป็นบุคคลสมมติ การเลือกบทบาทไม่ใช่การยืนยันตัวตน',
                            style: t.bodyMedium?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 24),
                          for (var i = 0; i < demoUsers.length; i++)
                            Reveal(
                              index: i,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Card(
                                  child: Pressable(
                                    key: Key('role-${demoUsers[i].role.name}'),
                                    onTap: () {
                                      ref
                                          .read(sessionProvider.notifier)
                                          .switchRole(demoUsers[i].role);
                                      context.go(
                                        homeRouteFor(demoUsers[i].role),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          IconTile(
                                            roleIcon(demoUsers[i].role),
                                            size: 44,
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${demoUsers[i].role.labelTh} · ${demoUsers[i].role.labelEn}',
                                                  style: t.titleSmall,
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  demoUsers[i].name,
                                                  style: t.bodyMedium,
                                                ),
                                                Text(
                                                  demoUsers[i].subtitle ?? '',
                                                  style: t.bodySmall,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Icon(
                                            Icons.arrow_forward,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
