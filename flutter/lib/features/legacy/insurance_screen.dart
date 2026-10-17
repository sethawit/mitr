import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/people.dart';
import '../../data/models/wishes.dart';
import '../../l10n/l10n.dart';

class InsuranceScreen extends ConsumerWidget {
  const InsuranceScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref, String pid) async {
    final tr = context.l10n;
    final c = {
      for (final k in [
        'provider',
        'nickname',
        'number',
        'beneficiary',
        'contact',
      ])
        k: TextEditingController(),
    };
    final labels = {
      'provider': tr.insProviderFictional,
      'nickname': tr.insNickname,
      'number': tr.insNumberFictional,
      'beneficiary': tr.insBeneficiary,
      'contact': tr.insAgentContact,
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.addPolicyDemo),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final e in c.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: e.value,
                    decoration: InputDecoration(labelText: labels[e.key]),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.save),
          ),
        ],
      ),
    );
    String? v(String k) => c[k]!.text.trim().isEmpty ? null : c[k]!.text.trim();
    if (ok == true && v('provider') != null && context.mounted) {
      await runMutation(
        context,
        ref,
        (r) => r.legacy.addInsurance(
          InsuranceRecord(
            id: '',
            patientId: pid,
            provider: v('provider')!,
            policyNickname: v('nickname'),
            policyNumber: v('number'),
            beneficiary: v('beneficiary'),
            contact: v('contact'),
          ),
        ),
        success: tr.policyAdded,
      );
    }
    for (final x in c.values) {
      x.dispose();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final user = ref.watch(currentUserProvider);
    final pid = user.patientId!;
    final list = ref.watch(insuranceProvider(pid));

    return DemoScaffold(
      title: tr.scopeInsurance,
      floatingActionButton: user.role == UserRole.patient
          ? FloatingActionButton.extended(
              onPressed: () => _add(context, ref, pid),
              icon: const Icon(Icons.add),
              label: Text(tr.addPolicy),
            )
          : null,
      children: [
        InfoBanner(tr.insuranceBanner),
        AsyncBody(
          value: list,
          builder: (items) => items.isEmpty
              ? EmptyState(tr.noPolicies)
              : Column(
                  children: [
                    for (final i in items)
                      SectionCard(
                        title: i.policyNickname ?? i.provider,
                        icon: Icons.shield_outlined,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            KeyValueRow(tr.company, i.provider),
                            KeyValueRow(tr.policyNumber, i.policyNumber),
                            KeyValueRow(tr.insBeneficiary, i.beneficiary),
                            KeyValueRow(tr.fdContact, i.contact),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: i.claimStatus,
                              decoration: InputDecoration(
                                labelText: tr.claimStatusField,
                              ),
                              items: [
                                for (final code in claimStatusCodes)
                                  DropdownMenuItem(
                                    value: code,
                                    child: Text(claimStatusLabel(tr, code)),
                                  ),
                              ],
                              onChanged: (v) {
                                if (v == null) return;
                                runMutation(
                                  context,
                                  ref,
                                  (r) => r.legacy.updateInsuranceClaimStatus(
                                    pid,
                                    i.id,
                                    v,
                                  ),
                                  success: tr.statusUpdated,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
