import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/people.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

class ContactsSharingScreen extends ConsumerWidget {
  const ContactsSharingScreen({super.key});

  Future<void> _addContact(
    BuildContext context,
    WidgetRef ref,
    String pid,
  ) async {
    final tr = context.l10n;
    final name = TextEditingController();
    final relation = TextEditingController();
    final phone = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.addTrustedContact),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: tr.nameFictional),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: relation,
              decoration: InputDecoration(labelText: tr.relationship),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phone,
              decoration: InputDecoration(labelText: tr.phoneFictional),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.add),
          ),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty && context.mounted) {
      await runMutation(
        context,
        ref,
        (r) => r.patients.addContact(
          pid,
          name.text.trim(),
          relation.text.trim(),
          phone.text.trim().isEmpty ? null : phone.text.trim(),
        ),
        success: tr.contactAdded,
      );
    }
    name.dispose();
    relation.dispose();
    phone.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final access = ref.watch(accessProvider(pid));

    return DemoScaffold(
      title: tr.contactsTitle,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addContact(context, ref, pid),
        icon: const Icon(Icons.person_add_alt),
        label: Text(tr.addContact),
      ),
      children: [
        InfoBanner(tr.contactsBanner),
        AsyncBody(
          value: access,
          builder: (grants) => grants.isEmpty
              ? EmptyState(tr.noContacts)
              : Column(
                  children: [
                    for (final g in grants)
                      _GrantCard(patientId: pid, grant: g),
                  ],
                ),
        ),
      ],
    );
  }
}

class _GrantCard extends ConsumerWidget {
  const _GrantCard({required this.patientId, required this.grant});

  final String patientId;
  final AccessGrant grant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final scopes = grant.isCareTeam
        ? const [ShareScope.careWishes]
        : ShareScope.values;
    Future<void> setScopes(Set<ShareScope> s, String msg) => runMutation(
      context,
      ref,
      (r) => r.patients.updateAccess(patientId, grant.contactId, s),
      success: msg,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SectionCard(
        title: '${grant.contactName} • ${grant.relation}',
        icon: grant.isCareTeam
            ? Icons.medical_services_outlined
            : Icons.person_outline,
        subtitle: [
          if (grant.phone != null) grant.phone!,
          grant.hasAppAccount ? tr.hasAppAccount : tr.noAppAccount,
          if (grant.isCareTeam) tr.careTeamNote,
        ].join('\n'),
        trailing: StatusChip(
          accessStatusLabel(tr, grant.status),
          color: grant.status == 'shared'
              ? AppColors.seed
              : (grant.status == 'revoked' ? AppColors.warning : null),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in scopes)
              SwitchListTile(
                key: Key('scope-${grant.contactId}-${s.code}'),
                contentPadding: EdgeInsets.zero,
                title: Text(s.label(tr)),
                value: grant.allows(s),
                onChanged: (on) {
                  final next = {...grant.scopes};
                  on ? next.add(s) : next.remove(s);
                  setScopes(
                    next,
                    on
                        ? tr.scopeShared(s.label(tr))
                        : tr.scopeRevoked(s.label(tr)),
                  );
                },
              ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr.updatedAt(fmtDateTime(grant.updatedAt)),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                if (grant.scopes.isNotEmpty)
                  TextButton.icon(
                    onPressed: () =>
                        setScopes({}, tr.allRevoked(grant.contactName)),
                    icon: const Icon(Icons.block, color: AppColors.warning),
                    label: Text(tr.revokeAll),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
