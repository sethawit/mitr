import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/people.dart';
import '../../data/models/wishes.dart';
import '../../l10n/l10n.dart';

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final user = ref.watch(currentUserProvider);
    final pid = user.patientId!;
    final docs = ref.watch(documentsProvider(pid));
    final isPatient = user.role == UserRole.patient;

    return DemoScaffold(
      title: tr.documentsTitle,
      floatingActionButton: isPatient
          ? FloatingActionButton.extended(
              key: const Key('add-document'),
              onPressed: () => showAddDocumentSheet(context, ref, pid),
              icon: const Icon(Icons.add),
              label: Text(tr.addDocument),
            )
          : null,
      children: [
        InfoBanner(
          isPatient ? tr.documentsPatientBanner : tr.documentsSharedBanner,
        ),
        AsyncBody(
          value: docs,
          builder: (list) => list.isEmpty
              ? EmptyState(
                  tr.noAccessibleDocuments,
                  icon: Icons.folder_off_outlined,
                )
              : Column(
                  children: [
                    for (final d in list)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.description_outlined),
                          title: Text(d.title),
                          subtitle: Text(
                            [
                              d.type.label(tr),
                              tr.fileStatusValue(
                                fileStatusLabel(tr, d.fileStatus),
                              ),
                              tr.accessCategoryValue(d.type.scope.label(tr)),
                              if (d.reference != null)
                                tr.referenceValue(d.reference!),
                              if (d.contact != null)
                                tr.contactValue(d.contact!),
                              if (d.note != null) d.note!,
                              tr.updatedAt(fmtDate(d.updatedAt)),
                            ].join('\n'),
                          ),
                          isThreeLine: true,
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

Future<void> showAddDocumentSheet(
  BuildContext context,
  WidgetRef ref,
  String pid, {
  DocumentType? fixedType,
}) async {
  final tr = context.l10n;
  final title = TextEditingController();
  final reference = TextEditingController();
  final contact = TextEditingController();
  final note = TextEditingController();
  var type = fixedType ?? DocumentType.other;

  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr.addDocumentDemo,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (fixedType == null)
                DropdownButtonFormField<DocumentType>(
                  isExpanded: true,
                  initialValue: type,
                  decoration: InputDecoration(labelText: tr.type),
                  items: [
                    for (final t in DocumentType.values)
                      DropdownMenuItem(value: t, child: Text(t.label(tr))),
                  ],
                  onChanged: (v) => setState(() => type = v ?? type),
                ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('doc-title'),
                controller: title,
                decoration: InputDecoration(labelText: tr.docTitle),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reference,
                decoration: InputDecoration(
                  labelText: tr.referenceLocation,
                  hintText: tr.referenceLocationHint,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: contact,
                decoration: InputDecoration(
                  labelText: tr.relatedContactOptional,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: note,
                decoration: InputDecoration(labelText: tr.remark),
              ),
              const SizedBox(height: 8),
              Text(
                tr.whoCanSeeCategory(type.scope.label(tr)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('doc-save'),
                onPressed: () => Navigator.pop(context, true),
                child: Text(tr.saveReference),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  String? v(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();
  if (ok == true && title.text.trim().isNotEmpty && context.mounted) {
    await runMutation(
      context,
      ref,
      (r) => r.legacy.addDocument(
        DocumentRecord(
          id: '',
          patientId: pid,
          type: type,
          title: title.text.trim(),
          reference: v(reference),
          contact: v(contact),
          note: v(note),
          updatedAt: DateTime.now(),
        ),
      ),
      success: tr.referenceSaved,
    );
  }
  for (final c in [title, reference, contact, note]) {
    c.dispose();
  }
}
