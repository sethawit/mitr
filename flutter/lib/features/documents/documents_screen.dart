import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/account.dart';
import '../../data/models/care.dart';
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

/// Saves a downloaded document where the person chooses.
final fileSaverProvider =
    Provider<Future<void> Function(String name, List<int> bytes)>(
      (ref) => (name, bytes) async {
        await FilePicker.saveFile(
          fileName: name,
          bytes: Uint8List.fromList(bytes),
        );
      },
    );

const fileCategories = [
  'identity',
  'insurance',
  'property',
  'bank',
  'medical',
  'other',
];
const itemKinds = [
  'insurance',
  'bank',
  'property',
  'vehicle',
  'investment',
  'digital',
  'other',
];

String fileCategoryLabel(AppLocalizations tr, String c) => switch (c) {
  'identity' => tr.catIdentity,
  'insurance' => tr.catInsurance,
  'property' => tr.catProperty,
  'bank' => tr.catBank,
  'medical' => tr.catMedical,
  _ => tr.catOther,
};

String itemKindLabel(AppLocalizations tr, String k) => switch (k) {
  'insurance' => tr.catInsurance,
  'bank' => tr.catBank,
  'property' => tr.catProperty,
  'vehicle' => tr.kindVehicle,
  'investment' => tr.kindInvestment,
  'digital' => tr.kindDigital,
  _ => tr.catOther,
};

String releaseLabel(AppLocalizations tr, String r) =>
    r == 'now' ? tr.releaseNow : tr.releaseAfter;

/// LifeVault: documents, the policies and accounts the family will need,
/// and messages for the people the patient loves. Family members see what
/// the patient shared with them, once it is released.
class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final isPatient = ref.watch(accountProvider)?.isPatient ?? false;
    final view = isPatient ? null : ref.watch(familyViewProvider).value;
    final canDocs = isPatient || (view?.can('documents') ?? false);
    final canVault = isPatient || (view?.can('vault') ?? false);
    final manages = isPatient || (view?.isCoordinator ?? false);

    return PageScaffold(
      title: tr.vaultTitle,
      children: [
        Text(
          isPatient ? tr.vaultIntro : tr.vaultFamilyIntro,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        if (canDocs) _Files(manages: manages, isPatient: isPatient),
        if (canVault) _Items(isPatient: isPatient),
        if (isPatient) const _Messages(),
      ],
    );
  }
}

class _Files extends ConsumerWidget {
  const _Files({required this.manages, required this.isPatient});

  final bool manages;
  final bool isPatient;

  Future<void> _upload(BuildContext context, WidgetRef ref) async {
    final tr = context.l10n;
    final picked = await ref.read(filePickerProvider)();
    if (picked == null || !context.mounted) return;
    var category = 'other';
    var release = 'after_passing';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          title: Text(picked.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                key: const Key('file-category'),
                initialValue: category,
                decoration: InputDecoration(labelText: tr.fileCategory),
                items: [
                  for (final c in fileCategories)
                    DropdownMenuItem(
                      value: c,
                      child: Text(fileCategoryLabel(tr, c)),
                    ),
                ],
                onChanged: (v) => set(() => category = v ?? category),
              ),
              if (isPatient) ...[
                const SizedBox(height: 12),
                _ReleaseChoice(
                  value: release,
                  onChanged: (v) => set(() => release = v),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr.cancel),
            ),
            FilledButton(
              key: const Key('file-upload-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(tr.upload),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    await runMutation(
      context,
      ref,
      (r) => r.vault.uploadFile(
        picked.name,
        picked.bytes,
        category: category,
        release: release,
      ),
      success: tr.fileUploaded(picked.name),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('files'),
      title: tr.filesTitle,
      icon: Icons.folder_outlined,
      subtitle: tr.filesHelp,
      trailing: manages
          ? FilledButton.icon(
              key: const Key('file-upload'),
              onPressed: () => _upload(context, ref),
              icon: const Icon(Icons.upload_file, size: 18),
              label: Text(tr.upload),
            )
          : null,
      child: AsyncBody(
        value: ref.watch(filesProvider),
        builder: (files) => files.isEmpty
            ? EmptyState(
                isPatient ? tr.filesEmpty : tr.filesNotYet,
                icon: Icons.upload_file,
              )
            : Column(
                children: [
                  for (final f in files)
                    ListTile(
                      key: Key('file-${f.id}'),
                      contentPadding: EdgeInsets.zero,
                      leading: const IconTile(Icons.insert_drive_file_outlined),
                      title: Text(f.name),
                      subtitle: Text(
                        '${fileCategoryLabel(tr, f.category)} · ${fmtSize(f.sizeBytes)} · '
                        '${isPatient ? releaseLabel(tr, f.release) : fmtDate(f.uploadedAt)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: tr.download,
                            icon: const Icon(Icons.download_outlined),
                            onPressed: () async {
                              final bytes = await runMutation(
                                context,
                                ref,
                                (r) => r.vault.downloadFile(f.id),
                              );
                              if (bytes != null) {
                                await ref.read(fileSaverProvider)(
                                  f.name,
                                  bytes,
                                );
                              }
                            },
                          ),
                          if (manages)
                            IconButton(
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
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _ReleaseChoice extends StatelessWidget {
  const _ReleaseChoice({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return RadioGroup<String>(
      groupValue: value,
      onChanged: (v) => onChanged(v ?? value),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr.releaseLabel, style: Theme.of(context).textTheme.labelLarge),
          RadioListTile<String>(
            key: const Key('release-after'),
            value: 'after_passing',
            contentPadding: EdgeInsets.zero,
            title: Text(tr.releaseAfter),
          ),
          RadioListTile<String>(
            key: const Key('release-now'),
            value: 'now',
            contentPadding: EdgeInsets.zero,
            title: Text(tr.releaseNow),
          ),
        ],
      ),
    );
  }
}

class _Items extends ConsumerWidget {
  const _Items({required this.isPatient});

  final bool isPatient;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('vault-items'),
      title: tr.itemsTitle,
      icon: Icons.account_balance_outlined,
      subtitle: tr.itemsHelp,
      trailing: isPatient
          ? FilledButton.icon(
              key: const Key('item-add'),
              onPressed: () => _editItem(context, ref, null),
              icon: const Icon(Icons.add, size: 18),
              label: Text(tr.add),
            )
          : null,
      child: AsyncBody(
        value: ref.watch(vaultItemsProvider),
        builder: (items) => items.isEmpty
            ? EmptyState(
                isPatient ? tr.itemsEmpty : tr.filesNotYet,
                icon: Icons.account_balance_outlined,
              )
            : Column(
                children: [
                  for (final v in items)
                    ListTile(
                      key: Key('item-${v.id}'),
                      contentPadding: EdgeInsets.zero,
                      leading: const IconTile(Icons.description_outlined),
                      title: Text(v.title),
                      subtitle: Text(
                        [
                          itemKindLabel(tr, v.kind),
                          if (v.provider.isNotEmpty) v.provider,
                          if (v.reference.isNotEmpty) v.reference,
                          if (v.instructions.isNotEmpty) v.instructions,
                        ].join(' · '),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: isPatient
                          ? () => _editItem(context, ref, v)
                          : null,
                    ),
                ],
              ),
      ),
    );
  }
}

Future<void> _editItem(
  BuildContext context,
  WidgetRef ref,
  VaultItem? existing,
) async {
  final tr = context.l10n;
  var kind = existing?.kind ?? 'insurance';
  var release = existing?.release ?? 'after_passing';
  final title = TextEditingController(text: existing?.title);
  final provider = TextEditingController(text: existing?.provider);
  final reference = TextEditingController(text: existing?.reference);
  final instructions = TextEditingController(text: existing?.instructions);
  final form = GlobalKey<FormState>();
  final action = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, set) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? tr.itemNew : tr.itemEdit,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  key: const Key('item-kind'),
                  initialValue: kind,
                  decoration: InputDecoration(labelText: tr.itemKind),
                  items: [
                    for (final k in itemKinds)
                      DropdownMenuItem(
                        value: k,
                        child: Text(itemKindLabel(tr, k)),
                      ),
                  ],
                  onChanged: (v) => set(() => kind = v ?? kind),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('item-title'),
                  controller: title,
                  decoration: InputDecoration(
                    labelText: tr.itemTitle,
                    hintText: tr.itemTitleHint,
                  ),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? tr.errRequired : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('item-provider'),
                  controller: provider,
                  decoration: InputDecoration(labelText: tr.itemProvider),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('item-reference'),
                  controller: reference,
                  decoration: InputDecoration(
                    labelText: tr.itemReference,
                    helperText: tr.itemReferenceHelp,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('item-instructions'),
                  controller: instructions,
                  minLines: 2,
                  maxLines: 6,
                  decoration: InputDecoration(labelText: tr.itemInstructions),
                ),
                const SizedBox(height: 12),
                _ReleaseChoice(
                  value: release,
                  onChanged: (v) => set(() => release = v),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      key: const Key('item-save'),
                      onPressed: () {
                        if (form.currentState!.validate()) {
                          Navigator.pop(context, 'save');
                        }
                      },
                      child: Text(tr.save),
                    ),
                    if (existing != null)
                      TextButton(
                        onPressed: () => Navigator.pop(context, 'delete'),
                        child: Text(tr.delete),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  if (!context.mounted) return;
  if (action == 'save') {
    final item = VaultItem(
      id: existing?.id ?? '',
      kind: kind,
      title: title.text.trim(),
      provider: provider.text.trim(),
      reference: reference.text.trim(),
      instructions: instructions.text.trim(),
      release: release,
    );
    await runMutation(
      context,
      ref,
      (r) => r.vault.saveItem(existing?.id, item),
      success: tr.saved,
    );
  } else if (action == 'delete') {
    await runMutation(context, ref, (r) => r.vault.deleteItem(existing!.id));
  }
}

class _Messages extends ConsumerWidget {
  const _Messages();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('messages'),
      title: tr.messagesTitle,
      icon: Icons.mail_outline,
      subtitle: tr.messagesHelp,
      trailing: FilledButton.icon(
        key: const Key('message-new'),
        onPressed: () => editMessage(context, ref, null),
        icon: const Icon(Icons.add, size: 18),
        label: Text(tr.add),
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
                        m.recipientMemberIds.isEmpty
                            ? tr.messageNotDelivered
                            : m.deliver == 'date' && m.deliverOn != null
                            ? tr.messageOnDate(fmtDate(m.deliverOn))
                            : tr.messageAfterPassing,
                        maxLines: 2,
                      ),
                      onTap: () => editMessage(context, ref, m),
                    ),
                ],
              ),
      ),
    );
  }
}

String fmtSize(int bytes) => bytes < 1024 * 1024
    ? '${(bytes / 1024).toStringAsFixed(0)} KB'
    : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

/// Write or edit a message; [existing] null creates one. Recipients picked
/// from the family receive it in the app once the passing is verified.
Future<void> editMessage(
  BuildContext context,
  WidgetRef ref,
  LastMessage? existing,
) async {
  final tr = context.l10n;
  final to = TextEditingController(text: existing?.recipients);
  final body = TextEditingController(text: existing?.body);
  final picked = {...?existing?.recipientMemberIds};
  var deliver = existing?.deliver ?? 'after_passing';
  DateTime? on = existing?.deliverOn;
  final members = (ref.read(membersProvider).value ?? const <FamilyMember>[])
      .where((m) => m.joined)
      .toList();
  final form = GlobalKey<FormState>();
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  final action = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, set) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? tr.messageNew : tr.messageEdit,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('message-to'),
                  controller: to,
                  decoration: InputDecoration(
                    labelText: tr.messageRecipients,
                    hintText: tr.messageRecipientsHint,
                  ),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? tr.errRequired : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('message-body'),
                  controller: body,
                  minLines: 4,
                  maxLines: 10,
                  decoration: InputDecoration(labelText: tr.messageBody),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? tr.errRequired : null,
                ),
                const SizedBox(height: 14),
                Text(
                  tr.messageDeliverTo,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                if (members.isEmpty)
                  Text(
                    tr.messageNoFamily,
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final m in members)
                        FilterChip(
                          key: Key('message-to-${m.id}'),
                          label: Text(m.name),
                          selected: picked.contains(m.id),
                          onSelected: (v) => set(
                            () => v ? picked.add(m.id) : picked.remove(m.id),
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 10),
                RadioGroup<String>(
                  groupValue: deliver,
                  onChanged: (v) => set(() => deliver = v ?? deliver),
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        value: 'after_passing',
                        contentPadding: EdgeInsets.zero,
                        title: Text(tr.messageAfterPassing),
                      ),
                      RadioListTile<String>(
                        value: 'date',
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          on == null
                              ? tr.messageOnADate
                              : tr.messageOnDate(fmtDate(on)),
                        ),
                        subtitle: Text(tr.messageDateNote),
                        secondary: IconButton(
                          icon: const Icon(Icons.event),
                          onPressed: () async {
                            final now = DateTime.now();
                            final d = await showDatePicker(
                              context: context,
                              firstDate: now,
                              lastDate: now.add(const Duration(days: 365 * 30)),
                              initialDate:
                                  on ?? now.add(const Duration(days: 365)),
                            );
                            if (d != null) {
                              set(() => (on = d, deliver = 'date'));
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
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
      ),
    ),
  );
  if (!context.mounted) return;
  if (action == 'save') {
    await runMutation(
      context,
      ref,
      (r) => r.vault.saveMessage(
        existing?.id,
        to.text,
        body.text,
        recipientMemberIds: picked.toList(),
        deliver: deliver == 'date' && on != null ? 'date' : 'after_passing',
        deliverOn: deliver == 'date' ? on : null,
      ),
      success: tr.messageSaved,
    );
  } else if (action == 'delete') {
    await runMutation(context, ref, (r) => r.vault.deleteMessage(existing!.id));
  }
}

/// Category chips for a family member's access, used in Settings > Family.
String shareCategoryLabel(AppLocalizations tr, String c) => switch (c) {
  'plan' => tr.sharePlan,
  'documents' => tr.shareDocuments,
  'vault' => tr.shareVault,
  'funeral' => tr.shareFuneral,
  'therapy' => tr.shareTherapy,
  'tasks' => tr.shareTasks,
  'policies' => tr.sharePolicies,
  _ => tr.shareLegacy,
};
