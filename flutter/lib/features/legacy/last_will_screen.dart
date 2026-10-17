import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/wishes.dart';
import 'documents_screen.dart';
import '../../l10n/l10n.dart';

class LastWillScreen extends ConsumerWidget {
  const LastWillScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final docs = ref.watch(documentsProvider(pid));

    return DemoScaffold(
      title: tr.scopeLastWill,
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-last-will'),
        onPressed: () => showAddDocumentSheet(
          context,
          ref,
          pid,
          fixedType: DocumentType.lastWill,
        ),
        icon: const Icon(Icons.add),
        label: Text(tr.addReference),
      ),
      children: [
        InfoBanner(tr.lastWillBanner, icon: Icons.gavel_outlined),
        AsyncBody(
          value: docs,
          builder: (all) {
            final list = all
                .where((d) => d.type == DocumentType.lastWill)
                .toList();
            if (list.isEmpty) {
              return EmptyState(tr.noLastWill);
            }
            return Column(
              children: [
                for (final d in list)
                  SectionCard(
                    title: d.title,
                    icon: Icons.gavel_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        KeyValueRow(tr.storedAtReference, d.reference),
                        KeyValueRow(tr.legalAdvisor, d.contact),
                        KeyValueRow(tr.remark, d.note),
                        KeyValueRow(tr.updated, fmtDate(d.updatedAt)),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
