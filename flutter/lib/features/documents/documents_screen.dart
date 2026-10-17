import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/vault.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// A picked file. Swapped out in tests, where no platform picker exists.
typedef PickedFile = ({String name, List<int> bytes});

final filePickerProvider = Provider<Future<PickedFile?> Function()>(
  (ref) => () async {
    final f = await FilePicker.pickFile();
    if (f == null) return null;
    return (name: f.name, bytes: await f.readAsBytes());
  },
);

/// Files the family will need, and messages for the people the patient
/// loves.
class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;

    Future<void> upload() async {
      final picked = await ref.read(filePickerProvider)();
      if (picked == null || !context.mounted) return;
      await runMutation(
        context,
        ref,
        (r) => r.vault.uploadFile(picked.name, picked.bytes),
        success: tr.fileUploaded(picked.name),
      );
    }

    return DemoScaffold(
      title: tr.titleDocuments,
      children: [
        Text(
          tr.documentsIntro,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        SectionCard(
          key: const Key('files'),
          title: tr.filesTitle,
          icon: Icons.folder_outlined,
          subtitle: tr.filesHelp,
          trailing: FilledButton.icon(
            key: const Key('file-upload'),
            onPressed: upload,
            icon: const Icon(Icons.upload_file, size: 18),
            label: Text(tr.upload),
          ),
          child: AsyncBody(
            value: ref.watch(filesProvider),
            builder: (files) => files.isEmpty
                ? EmptyState(tr.filesEmpty, icon: Icons.upload_file)
                : Column(
                    children: [
                      for (final f in files)
                        ListTile(
                          key: Key('file-${f.id}'),
                          contentPadding: EdgeInsets.zero,
                          leading: const IconTile(
                            Icons.insert_drive_file_outlined,
                          ),
                          title: Text(f.name),
                          subtitle: Text(
                            '${fmtSize(f.sizeBytes)} · ${fmtDate(f.uploadedAt)}',
                          ),
                          trailing: IconButton(
                            tooltip: tr.delete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              final ok = await confirmDialog(
                                context,
                                title: tr.deleteFileTitle,
                                body: f.name,
                                confirm: tr.delete,
                              );
                              if (!ok || !context.mounted) return;
                              await runMutation(
                                context,
                                ref,
                                (r) => r.vault.deleteFile(f.id),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        SectionCard(
          key: const Key('messages'),
          title: tr.messagesTitle,
          icon: Icons.mail_outline,
          subtitle: tr.messagesHelp,
          trailing: FilledButton.icon(
            key: const Key('message-new'),
            onPressed: () => editMessage(context, ref, null),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(tr.messageNew),
          ),
          child: AsyncBody(
            value: ref.watch(messagesProvider),
            builder: (messages) => messages.isEmpty
                ? EmptyState(tr.messagesEmpty, icon: Icons.mail_outline)
                : Column(
                    children: [
                      for (final m in messages)
                        ListTile(
                          key: Key('message-${m.id}'),
                          contentPadding: EdgeInsets.zero,
                          leading: const IconTile(Icons.favorite_outline),
                          title: Text(tr.messageTo(m.recipients)),
                          subtitle: Text(
                            m.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => editMessage(context, ref, m),
                        ),
                    ],
                  ),
          ),
        ),
        InfoBanner(tr.documentsDemoNote, icon: Icons.science_outlined),
      ],
    );
  }
}

String fmtSize(int bytes) => bytes < 1024 * 1024
    ? '${(bytes / 1024).toStringAsFixed(0)} KB'
    : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

/// Bottom sheet to write or edit a message; [existing] null creates one.
Future<void> editMessage(
  BuildContext context,
  WidgetRef ref,
  LastMessage? existing,
) async {
  final tr = context.l10n;
  final to = TextEditingController(text: existing?.recipients);
  final body = TextEditingController(text: existing?.body);
  final form = GlobalKey<FormState>();
  // A snackbar left from an upload would sit over the sheet's buttons.
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  final action = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              existing == null ? tr.messageNew : tr.messageEdit,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            Text(
              tr.messageRecipients,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('message-to'),
              controller: to,
              decoration: InputDecoration(hintText: tr.messageRecipientsHint),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? tr.errRequired : null,
            ),
            const SizedBox(height: 14),
            Text(tr.messageBody, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('message-body'),
              controller: body,
              minLines: 4,
              maxLines: 10,
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? tr.errRequired : null,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  key: const Key('message-save'),
                  onPressed: () {
                    if (form.currentState!.validate()) {
                      Navigator.pop(context, 'save');
                    }
                  },
                  child: Text(tr.save),
                ),
                if (existing != null)
                  TextButton(
                    key: const Key('message-delete'),
                    onPressed: () => Navigator.pop(context, 'delete'),
                    child: Text(tr.delete),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted) return;
  if (action == 'save') {
    await runMutation(
      context,
      ref,
      (r) => r.vault.saveMessage(existing?.id, to.text, body.text),
      success: tr.messageSaved,
    );
  } else if (action == 'delete') {
    await runMutation(context, ref, (r) => r.vault.deleteMessage(existing!.id));
  }
}
