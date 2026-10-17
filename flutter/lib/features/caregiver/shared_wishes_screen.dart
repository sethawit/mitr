import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/people.dart';
import '../../data/models/wishes.dart';
import '../../theme/app_theme.dart';
import '../wishes/what_matters_card.dart';
import '../../l10n/l10n.dart';

/// Only what the patient explicitly shared with this caregiver.
class SharedWishesScreen extends ConsumerWidget {
  const SharedWishesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final user = ref.watch(currentUserProvider);
    final pid = user.patientId!;
    final access = ref.watch(accessProvider(pid));
    final lw = ref.watch(livingWillProvider(pid));
    final funeral = ref.watch(funeralProvider(pid));

    return DemoScaffold(
      title: tr.sharedWishesTitle,
      children: [
        AsyncBody(
          value: access,
          builder: (grants) {
            final mine = grants
                .where((g) => g.contactId == user.contactId)
                .firstOrNull;
            final scopes = mine?.scopes ?? const <ShareScope>{};
            return SectionCard(
              title: tr.yourAccess,
              icon: Icons.key_outlined,
              subtitle: mine == null
                  ? null
                  : tr.updatedByPatient(fmtDateTime(mine.updatedAt)),
              child: scopes.isEmpty
                  ? Text(tr.nothingShared)
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in scopes)
                          StatusChip(
                            s.label(tr),
                            key: Key('my-scope-${s.code}'),
                          ),
                      ],
                    ),
            );
          },
        ),
        WhatMattersCard(patientId: pid),
        SectionCard(
          title: 'Living Will',
          icon: Icons.description_outlined,
          child: AsyncBody(
            value: lw,
            builder: (l) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KeyValueRow(tr.status, l.status.label(tr)),
                if (l.documentRef != null) ...[
                  KeyValueRow(tr.documentsShort, l.documentRef!.title),
                  KeyValueRow(tr.reference, l.documentRef!.reference),
                ],
              ],
            ),
          ),
        ),
        SectionCard(
          key: const Key('shared-funeral'),
          title: tr.scopeFuneralWishes,
          icon: Icons.local_florist_outlined,
          color: AppColors.wishesSoft,
          child: AsyncBody(
            value: funeral,
            builder: (f) => _FuneralReadOnly(pref: f),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => context.go('/caregiver/shared-wishes/documents'),
              icon: const Icon(Icons.folder_outlined),
              label: Text(tr.sharedDocuments),
            ),
            OutlinedButton.icon(
              onPressed: () => context.go('/caregiver/shared-wishes/insurance'),
              icon: const Icon(Icons.shield_outlined),
              label: Text(tr.scopeInsurance),
            ),
          ],
        ),
      ],
    );
  }
}

class _FuneralReadOnly extends StatelessWidget {
  const _FuneralReadOnly({required this.pref});

  final FuneralPreference pref;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    if (pref.isEmpty) {
      return Text(tr.noFuneralWishes);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatusChip(
          pref.status == 'confirmed' ? tr.confirmedByPatient : tr.statusDraft,
          color: AppColors.wishes,
        ),
        const SizedBox(height: 8),
        KeyValueRow(tr.fdCeremony, pref.ceremonyType),
        KeyValueRow(
          tr.fdDisposition,
          pref.disposition == null
              ? null
              : dispositionLabel(tr, pref.disposition),
        ),
        KeyValueRow(tr.fdReligion, pref.religion),
        KeyValueRow(tr.venue, pref.venue),
        KeyValueRow(tr.fdBudget, pref.budgetRange),
        KeyValueRow(tr.fdFlowersMusic, pref.flowersMusic),
        KeyValueRow(tr.otherWishes, pref.notes),
        KeyValueRow(tr.mainContact, pref.contactPerson),
        const SizedBox(height: 8),
        Text(tr.patientPreferenceNotContract),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          key: const Key('go-request-quote'),
          onPressed: () => context.go('/caregiver/tasks/funeral'),
          icon: const Icon(Icons.request_quote_outlined),
          label: Text(tr.requestOrganizerQuote),
        ),
      ],
    );
  }
}
