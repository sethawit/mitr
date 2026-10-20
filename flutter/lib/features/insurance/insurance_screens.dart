import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/insurance.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'claims_screen.dart';

String policyKindLabel(AppLocalizations tr, String kind) => switch (kind) {
  'life' => tr.insLife,
  'health' => tr.insHealth,
  'critical_illness' => tr.insCritical,
  'accident' => tr.insAccident,
  _ => tr.insOther,
};

String frequencyLabel(AppLocalizations tr, String f) => switch (f) {
  'monthly' => tr.freqMonthly,
  'quarterly' => tr.freqQuarterly,
  'single' => tr.freqSingle,
  _ => tr.freqYearly,
};

IconData policyIcon(String kind) => switch (kind) {
  'life' => Icons.favorite_border,
  'health' => Icons.local_hospital_outlined,
  'critical_illness' => Icons.monitor_heart_outlined,
  'accident' => Icons.personal_injury_outlined,
  _ => Icons.shield_outlined,
};

/// My Protection: every policy, what it covers, and when it renews. In the
/// Family view it shows the selected person's policies, read-only.
class ProtectionScreen extends ConsumerWidget {
  const ProtectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final own = ref.watch(subjectProvider) == null;
    return PageScaffold(
      title: tr.navProtection,
      children: [
        AsyncBody(
          value: ref.watch(policiesProvider),
          builder: (policies) {
            if (policies.isEmpty) {
              return EmptyState(
                own ? tr.policiesEmptyOwn : tr.policiesEmpty,
                icon: Icons.shield_outlined,
              );
            }
            final cover = policies.fold<int>(0, (a, p) => a + p.coverage);
            final yearly = policies.fold<int>(0, (a, p) => a + p.yearlyPremium);
            final next = [
              for (final p in policies)
                if (p.renewsOn != null && p.renewsOn!.isAfter(DateTime.now()))
                  p,
            ]..sort((a, b) => a.renewsOn!.compareTo(b.renewsOn!));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionCard(
                  key: const Key('protection-summary'),
                  title: tr.protectionSummary,
                  icon: Icons.shield_outlined,
                  color: AppColors.accentSoft,
                  child: Column(
                    children: [
                      KeyValueRow(tr.totalCoverage, fmtBaht(cover.toDouble())),
                      KeyValueRow(tr.yearlyPremium, fmtBaht(yearly.toDouble())),
                      if (next.isNotEmpty)
                        KeyValueRow(
                          tr.nextRenewal,
                          '${fmtDate(next.first.renewsOn)} · ${next.first.product.isEmpty ? next.first.insurerName : next.first.product}',
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final p in policies)
                  Card(
                    key: Key('policy-${p.id}'),
                    child: ListTile(
                      leading: Icon(policyIcon(p.kind)),
                      title: Text(
                        p.product.isEmpty ? p.insurerName : p.product,
                      ),
                      subtitle: Text(
                        [
                          policyKindLabel(tr, p.kind),
                          p.insurerName,
                          if (p.renewsOn != null)
                            tr.renewsOn(fmtDate(p.renewsOn)),
                        ].join(' · '),
                      ),
                      trailing: p.needsReview
                          ? StatusChip(
                              tr.needsReview,
                              color: AppColors.peachDeep,
                            )
                          : Text(
                              fmtBaht(p.coverage.toDouble()),
                              style: t.titleSmall,
                            ),
                      onTap: () => context.push('/protection/${p.id}'),
                    ),
                  ),
              ],
            );
          },
        ),
        if (own)
          OutlinedButton.icon(
            key: const Key('open-analysis'),
            onPressed: () => context.push('/protection/analysis'),
            icon: const Icon(Icons.insights_outlined),
            label: Text(tr.analysisTitle),
          ),
        if (own)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const Key('policy-add'),
              onPressed: () => context.push('/protection/new'),
              icon: const Icon(Icons.add),
              label: Text(tr.policyAdd),
            ),
          ),
      ],
    );
  }
}

/// Add or edit a policy. Someone looking through the Family view sees the
/// same fields without editing.
class PolicyScreen extends ConsumerStatefulWidget {
  const PolicyScreen({super.key, this.policyId});

  final String? policyId;

  @override
  ConsumerState<PolicyScreen> createState() => _PolicyScreenState();
}

class _BeneficiaryRow {
  _BeneficiaryRow([Beneficiary? b])
    : name = TextEditingController(text: b?.name ?? ''),
      relationship = TextEditingController(text: b?.relationship ?? ''),
      share = TextEditingController(text: b == null ? '' : '${b.share}');

  final TextEditingController name;
  final TextEditingController relationship;
  final TextEditingController share;

  Beneficiary get value => Beneficiary(
    name: name.text.trim(),
    relationship: relationship.text.trim(),
    share: int.tryParse(share.text.trim()) ?? 0,
  );
}

class _PolicyScreenState extends ConsumerState<PolicyScreen> {
  final _form = GlobalKey<FormState>();
  final _insurerName = TextEditingController();
  final _product = TextEditingController();
  final _number = TextEditingController();
  final _insured = TextEditingController();
  final _coverage = TextEditingController();
  final _premium = TextEditingController();
  final _notes = TextEditingController();
  final _claim = TextEditingController();
  String _kind = 'life';
  String _frequency = 'yearly';
  String? _insurerId;
  DateTime? _renewsOn;
  final _rows = <_BeneficiaryRow>[];
  bool _loaded = false;
  bool _more = false;

  void _load(Policy p) {
    _loaded = true;
    _insurerId = p.insurerId;
    _insurerName.text = p.insurerId == null ? p.insurerName : '';
    _product.text = p.product;
    _number.text = p.number;
    _insured.text = p.insuredName;
    _coverage.text = p.coverage == 0 ? '' : '${p.coverage}';
    _premium.text = p.premium == 0 ? '' : '${p.premium}';
    _notes.text = p.notes;
    _claim.text = p.claimInstructions;
    _kind = p.kind;
    _frequency = p.frequency;
    _renewsOn = p.renewsOn;
    _rows.addAll(p.beneficiaries.map(_BeneficiaryRow.new));
    _more =
        [
          p.product,
          p.number,
          p.insuredName,
          p.notes,
          p.claimInstructions,
        ].any((v) => v.isNotEmpty) ||
        p.renewsOn != null;
  }

  int get _shareTotal => _rows.fold(0, (a, r) => a + r.value.share);

  Future<void> _save() async {
    final tr = context.l10n;
    if (!_form.currentState!.validate()) return;
    final router = GoRouter.of(context);
    final policy = Policy(
      id: widget.policyId ?? '',
      kind: _kind,
      insurerId: _insurerId,
      insurerName: _insurerName.text.trim(),
      product: _product.text.trim(),
      number: _number.text.trim(),
      insuredName: _insured.text.trim(),
      coverage: int.tryParse(_coverage.text.trim()) ?? 0,
      premium: int.tryParse(_premium.text.trim()) ?? 0,
      frequency: _frequency,
      renewsOn: _renewsOn,
      notes: _notes.text.trim(),
      claimInstructions: _claim.text.trim(),
      beneficiaries: [
        for (final r in _rows)
          if (r.value.name.isNotEmpty) r.value,
      ],
    );
    final saved = await runMutation(
      context,
      ref,
      (r) => r.insurance.savePolicy(widget.policyId, policy),
      success: tr.policySaved,
    );
    if (saved != null) router.go('/protection');
  }

  Future<void> _delete() async {
    final tr = context.l10n;
    final router = GoRouter.of(context);
    final ok = await confirmDialog(
      context,
      title: tr.policyDelete,
      body: tr.policyDeleteBody,
      confirm: tr.delete,
    );
    if (!ok || !mounted) return;
    final done = await runMutation(context, ref, (r) async {
      await r.insurance.deletePolicy(widget.policyId!);
      return true;
    });
    if (done == true) router.go('/protection');
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final readOnly = ref.watch(subjectProvider) != null;
    final id = widget.policyId;
    if (id != null && !_loaded) {
      final policies = ref.watch(policiesProvider);
      return policies.when(
        data: (list) {
          final p = list.where((p) => p.id == id).firstOrNull;
          if (p == null) {
            return PageScaffold(
              title: tr.policyTitle,
              children: [
                EmptyState(tr.policyMissing, icon: Icons.shield_outlined),
              ],
            );
          }
          _load(p);
          return build(context);
        },
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) =>
            PageScaffold(title: tr.policyTitle, children: [Text('$e')]),
      );
    }
    // The insurer dropdown needs its items before it can show a saved value.
    final insurers = ref.watch(insurersProvider).value;
    if (insurers == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final insurer = insurers.where((i) => i.id == _insurerId).firstOrNull;
    final over = _shareTotal > 100;
    return PageScaffold(
      title: id == null ? tr.policyAdd : tr.policyTitle,
      children: [
        Form(
          key: _form,
          child: AbsorbPointer(
            absorbing: readOnly,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  key: const Key('policy-kind'),
                  initialValue: _kind,
                  decoration: InputDecoration(labelText: tr.policyKind),
                  items: [
                    for (final k in policyKinds)
                      DropdownMenuItem(
                        value: k,
                        child: Text(policyKindLabel(tr, k)),
                      ),
                  ],
                  onChanged: (v) => setState(() => _kind = v ?? _kind),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  key: const Key('policy-insurer'),
                  initialValue: _insurerId,
                  decoration: InputDecoration(labelText: tr.policyInsurer),
                  items: [
                    for (final i in insurers)
                      DropdownMenuItem(value: i.id, child: Text(i.name)),
                    DropdownMenuItem(
                      value: null,
                      child: Text(tr.policyInsurerOther),
                    ),
                  ],
                  onChanged: (v) => setState(() => _insurerId = v),
                ),
                if (_insurerId == null) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('policy-insurer-name'),
                    controller: _insurerName,
                    decoration: InputDecoration(
                      labelText: tr.policyInsurerName,
                    ),
                    validator: (v) =>
                        (v?.trim().isEmpty ?? true) ? tr.errRequired : null,
                  ),
                ],
                if (insurer != null && insurer.claimPhone.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      tr.claimContact(insurer.claimPhone, insurer.claimEmail),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('policy-coverage'),
                  controller: _coverage,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: tr.policyCoverage),
                  validator: _number0,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('policy-premium'),
                        controller: _premium,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: tr.policyPremium,
                        ),
                        validator: _number0,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _frequency,
                        decoration: InputDecoration(
                          labelText: tr.policyFrequency,
                        ),
                        items: [
                          for (final f in premiumFrequencies)
                            DropdownMenuItem(
                              value: f,
                              child: Text(frequencyLabel(tr, f)),
                            ),
                        ],
                        onChanged: (v) =>
                            setState(() => _frequency = v ?? _frequency),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  tr.beneficiariesTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final (i, r) in _rows.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            key: Key('ben-name-$i'),
                            controller: r.name,
                            decoration: InputDecoration(
                              labelText: tr.fieldName,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: r.relationship,
                            decoration: InputDecoration(
                              labelText: tr.relationLabel,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 64,
                          child: TextFormField(
                            key: Key('ben-share-$i'),
                            controller: r.share,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: '%'),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        IconButton(
                          tooltip: tr.delete,
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _rows.removeAt(i)),
                        ),
                      ],
                    ),
                  ),
                if (over)
                  Text(
                    tr.sharesOver100,
                    style: TextStyle(color: AppColors.danger),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const Key('ben-add'),
                    onPressed: () =>
                        setState(() => _rows.add(_BeneficiaryRow())),
                    icon: const Icon(Icons.person_add_alt),
                    label: Text(tr.beneficiaryAdd),
                  ),
                ),
                const SizedBox(height: 8),
                if (!_more)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('policy-more'),
                      onPressed: () => setState(() => _more = true),
                      icon: const Icon(Icons.expand_more),
                      label: Text(tr.moreDetails),
                    ),
                  )
                else ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('policy-product'),
                    controller: _product,
                    decoration: InputDecoration(labelText: tr.policyProduct),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('policy-number'),
                    controller: _number,
                    decoration: InputDecoration(labelText: tr.policyNumber),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('policy-insured'),
                    controller: _insured,
                    decoration: InputDecoration(labelText: tr.policyInsured),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('policy-renews'),
                    icon: const Icon(Icons.event_outlined),
                    label: Text(
                      _renewsOn == null
                          ? tr.policyRenewsPick
                          : tr.renewsOn(fmtDate(_renewsOn)),
                    ),
                    onPressed: () async {
                      final now = DateTime.now();
                      final d = await showDatePicker(
                        context: context,
                        initialDate:
                            _renewsOn ?? now.add(const Duration(days: 365)),
                        firstDate: DateTime(now.year - 1),
                        lastDate: DateTime(now.year + 60),
                      );
                      if (d != null) setState(() => _renewsOn = d);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _claim,
                    minLines: 2,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: tr.policyClaimInstructions,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notes,
                    minLines: 2,
                    maxLines: 6,
                    decoration: InputDecoration(labelText: tr.policyNotes),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (!readOnly)
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                key: const Key('policy-save'),
                onPressed: over ? null : _save,
                child: Text(tr.save),
              ),
              if (id != null)
                OutlinedButton(
                  key: const Key('policy-claim'),
                  onPressed: () => startClaim(context, ref, policyId: id),
                  child: Text(tr.claimStart),
                ),
              if (id != null)
                TextButton(onPressed: _delete, child: Text(tr.delete)),
            ],
          ),
      ],
    );
  }

  String? _number0(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return null;
    return int.tryParse(s) == null ? context.l10n.errNumber : null;
  }
}

/// Family view, Insurance: the cover of everyone who shares with me.
class FamilyInsuranceScreen extends ConsumerWidget {
  const FamilyInsuranceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return PageScaffold(
      title: tr.navFamilyInsurance,
      children: [
        AsyncBody(
          value: ref.watch(familyProtectionProvider),
          builder: (people) => people.isEmpty
              ? EmptyState(tr.familyInsuranceEmpty, icon: Icons.family_restroom)
              : Column(
                  children: [
                    for (final p in people)
                      SectionCard(
                        key: Key('fp-${p.personId}'),
                        title: p.name,
                        icon: Icons.person_outline,
                        trailing: StatusChip(
                          switch (p.status) {
                            'recorded' => tr.policiesCount(p.policyCount),
                            'none_recorded' => tr.noPolicyRecorded,
                            _ => tr.policiesNotShared,
                          },
                          color: p.status == 'recorded'
                              ? AppColors.accent
                              : AppColors.inkMuted,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (p.status == 'recorded') ...[
                              KeyValueRow(
                                tr.lifeCover,
                                fmtBaht(p.lifeCover.toDouble()),
                              ),
                              if (p.nextRenewalOn != null)
                                KeyValueRow(
                                  tr.nextRenewal,
                                  '${fmtDate(p.nextRenewalOn)} · ${p.nextRenewalName ?? ''}',
                                ),
                            ],
                            if (p.status != 'not_shared')
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  key: Key('fp-open-${p.personId}'),
                                  onPressed: () {
                                    ref
                                        .read(selectedPersonProvider.notifier)
                                        .select(p.personId);
                                    context.go('/protection');
                                  },
                                  child: Text(tr.reviewPolicies),
                                ),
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
