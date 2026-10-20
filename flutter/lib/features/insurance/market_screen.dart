import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/insurance.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../hub/hubs.dart';
import 'insurance_screens.dart';

String inquiryStatusLabel(AppLocalizations tr, String s) => switch (s) {
  'awaiting_consent' => tr.inqAwaitingConsent,
  'contacted' => tr.inqContacted,
  'applying' => tr.inqApplying,
  'issued' => tr.inqIssued,
  'declined' => tr.inqDeclined,
  'withdrawn' => tr.inqWithdrawn,
  _ => tr.inqSent,
};

/// The marketplace: what each kind of insurance does, Demo Life
/// Assurance's products, and a way to ask the insurer to get in touch.
/// With [explore] it is the look-around page before sign-up.
class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key, this.explore = false});

  final bool explore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final pending = explore
        ? 0
        : (ref.watch(inquiriesProvider).value ?? const <Inquiry>[])
              .where((i) => i.awaitingMyConsent)
              .length;
    return PageScaffold(
      title: explore ? tr.exploreTitle : tr.navMarket,
      showLanguage: explore,
      children: [
        if (explore) Text(tr.exploreBody, style: t.bodyLarge),
        Text(
          tr.marketIntro,
          style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        if (!explore)
          LinkTile(
            key: const Key('market-requests'),
            icon: Icons.inbox_outlined,
            title: tr.myInsuranceRequests,
            subtitle: pending > 0
                ? tr.consentsWaiting(pending)
                : tr.myInsuranceRequestsBody,
            onTap: () => context.go('/market/requests'),
          ),
        AsyncBody(
          value: ref.watch(productsProvider),
          builder: (products) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final kind in policyKinds)
                for (final p in products.where((p) => p.category == kind))
                  Card(
                    key: Key('product-${p.id}'),
                    child: ListTile(
                      leading: Icon(policyIcon(p.category)),
                      title: Text(p.name),
                      subtitle: Text(
                        '${policyKindLabel(tr, p.category)} · ${p.summary}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          showProduct(context, ref, p, explore: explore),
                    ),
                  ),
            ],
          ),
        ),
        InfoBanner(tr.marketDisclaimer, icon: Icons.info_outline),
        if (explore) ...[
          FilledButton(
            key: const Key('explore-signup'),
            onPressed: () => context.go('/signup'),
            child: Text(tr.signUp),
          ),
          TextButton(
            onPressed: () => context.go('/signin'),
            child: Text(tr.signIn),
          ),
        ],
      ],
    );
  }
}

/// A product's details, then "ask the insurer" for me or someone I love.
Future<void> showProduct(
  BuildContext context,
  WidgetRef ref,
  Product p, {
  bool explore = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.85,
    builder: (context, scroll) =>
        _ProductSheet(product: p, explore: explore, scroll: scroll),
  ),
);

class _ProductSheet extends ConsumerStatefulWidget {
  const _ProductSheet({
    required this.product,
    required this.explore,
    required this.scroll,
  });

  final Product product;
  final bool explore;
  final ScrollController scroll;

  @override
  ConsumerState<_ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends ConsumerState<_ProductSheet> {
  /// Null: for myself.
  String? _for;
  String _kind = 'consultation';
  bool _consent = false;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final p = widget.product;
    final account = ref.watch(accountProvider);
    final members = ref.watch(myMembersProvider).value ?? const [];
    // People I may ask for: joined members of my circle, and those whose
    // circle I am in.
    final people = <String, String>{
      for (final m in members)
        if (m.personId != null) m.personId!: m.name,
      for (final c in account?.caringFor ?? const []) c.personId: c.name,
    };
    Widget list(String title, List<String> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(title, style: t.titleSmall),
        for (final x in items)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('•  $x', style: t.bodyMedium),
          ),
      ],
    );
    return ListView(
      controller: widget.scroll,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        Text(p.name, style: t.headlineSmall),
        const SizedBox(height: 4),
        Text(
          p.summary,
          style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 12),
        KeyValueRow(
          tr.premiumRange,
          tr.premiumRangeValue(
            fmtBaht(p.premiumMin.toDouble()),
            fmtBaht(p.premiumMax.toDouble()),
          ),
        ),
        Text(
          tr.illustrativeNote,
          style: t.bodySmall?.copyWith(color: AppColors.inkMuted),
        ),
        list(tr.benefitsTitle, p.benefits),
        list(tr.conditionsTitle, p.conditions),
        list(tr.exclusionsTitle, p.exclusions),
        const SizedBox(height: 20),
        if (widget.explore)
          InfoBanner(tr.signUpToAsk, icon: Icons.lock_outline)
        else ...[
          Text(tr.askInsurerTitle, style: t.titleMedium),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            isExpanded: true,
            key: const Key('ask-for'),
            initialValue: _for,
            decoration: InputDecoration(labelText: tr.askFor),
            items: [
              DropdownMenuItem(value: null, child: Text(tr.askForMe)),
              for (final e in people.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => _for = v),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'consultation',
                label: Text(tr.askConsultation),
              ),
              ButtonSegment(value: 'quote', label: Text(tr.askQuote)),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 8),
          if (_for == null)
            CheckboxListTile(
              key: const Key('ask-consent'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _consent,
              onChanged: (v) => setState(() => _consent = v ?? false),
              title: Text(tr.askConsentMe),
            )
          else
            Text(tr.askConsentThem(people[_for] ?? ''), style: t.bodySmall),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('ask-send'),
            onPressed: _for == null && !_consent
                ? null
                : () async {
                    final nav = Navigator.of(context);
                    final sent = await runMutation(
                      context,
                      ref,
                      (r) => r.insurance.ask(
                        p.id,
                        kind: _kind,
                        forPersonId: _for,
                        consent: _consent,
                      ),
                      success: _for == null ? tr.askSent : tr.askSentForConsent,
                    );
                    if (sent != null) nav.pop();
                  },
            child: Text(tr.askSend),
          ),
        ],
      ],
    );
  }
}

/// My requests to insurers, and requests waiting for my consent.
class InquiriesScreen extends ConsumerWidget {
  const InquiriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return PageScaffold(
      title: tr.myInsuranceRequests,
      children: [
        AsyncBody(
          value: ref.watch(inquiriesProvider),
          builder: (rows) => rows.isEmpty
              ? EmptyState(tr.inquiriesEmpty, icon: Icons.inbox_outlined)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final i in rows)
                      SectionCard(
                        key: Key('inq-${i.id}'),
                        title: i.product?.name ?? '',
                        subtitle: i.forSelf
                            ? i.insurerName
                            : tr.inqForSomeone(i.requesterName, i.subjectName),
                        icon: policyIcon(i.product?.category ?? 'other'),
                        color: i.awaitingMyConsent ? AppColors.peachSoft : null,
                        trailing: StatusChip(
                          inquiryStatusLabel(tr, i.status),
                          color: i.status == 'issued'
                              ? AppColors.accent
                              : AppColors.inkMuted,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (i.insurerNote.isNotEmpty)
                              KeyValueRow(tr.insurerNote, i.insurerNote),
                            if (i.awaitingMyConsent) ...[
                              Text(
                                tr.consentAsk(i.requesterName, i.insurerName),
                                style: t.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  FilledButton(
                                    key: Key('inq-agree-${i.id}'),
                                    onPressed: () => runMutation(
                                      context,
                                      ref,
                                      (r) =>
                                          r.insurance.answerConsent(i.id, true),
                                    ),
                                    child: Text(tr.consentAgree),
                                  ),
                                  TextButton(
                                    onPressed: () => runMutation(
                                      context,
                                      ref,
                                      (r) => r.insurance.answerConsent(
                                        i.id,
                                        false,
                                      ),
                                    ),
                                    child: Text(tr.consentDecline),
                                  ),
                                ],
                              ),
                            ],
                            if (i.continueUrl != null)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  icon: const Icon(Icons.open_in_new),
                                  label: Text(tr.continueWithInsurer),
                                  onPressed: () => ref.read(linkOpenerProvider)(
                                    Uri.parse(i.continueUrl!),
                                  ),
                                ),
                              ),
                            if (i.policyId != null)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  onPressed: () =>
                                      context.go('/protection/${i.policyId}'),
                                  child: Text(tr.reviewIssuedPolicy),
                                ),
                              ),
                            if (!i.closed && !i.awaitingMyConsent)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  onPressed: () => runMutation(
                                    context,
                                    ref,
                                    (r) => r.insurance.withdrawInquiry(i.id),
                                  ),
                                  child: Text(tr.withdraw),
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
