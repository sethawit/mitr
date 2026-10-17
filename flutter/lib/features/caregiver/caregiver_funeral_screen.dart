import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../data/models/people.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// Caregiver picks a fictional organizer, requests an estimate, reads the
/// quote and marks interested / declined. No booking or payment.
class CaregiverFuneralScreen extends ConsumerStatefulWidget {
  const CaregiverFuneralScreen({super.key});

  @override
  ConsumerState<CaregiverFuneralScreen> createState() =>
      _CaregiverFuneralScreenState();
}

class _CaregiverFuneralScreenState
    extends ConsumerState<CaregiverFuneralScreen> {
  AppLocalizations get tr => context.l10n;

  String? _organizerId;

  Future<void> _request(String pid, DemoUser user, FuneralOrganizer org) async {
    final ok = await confirmDialog(
      context,
      title: tr.sendQuoteRequestTitle,
      body: tr.sendQuoteRequestBody(org.name),
      confirm: tr.sendRequest,
    );
    if (!ok || !mounted) return;
    await runMutation(
      context,
      ref,
      (r) => r.funeral.createRequest(pid, org.id, user),
      success: tr.requestSentTo(org.name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final user = ref.watch(currentUserProvider);
    final pid = user.patientId!;
    final organizers = ref.watch(organizersProvider);
    final requests = ref.watch(patientRequestsProvider(pid));

    return DemoScaffold(
      title: tr.funeralOrganizersTitle,
      children: [
        InfoBanner(tr.organizersFictional),
        AsyncBody(
          value: requests,
          builder: (list) => SectionCard(
            title: tr.yourRequests,
            icon: Icons.request_quote_outlined,
            child: list.isEmpty
                ? Text(tr.noRequests)
                : Column(
                    children: [
                      for (final r in list)
                        _RequestCard(request: r, user: user),
                    ],
                  ),
          ),
        ),
        AsyncBody(
          value: organizers,
          builder: (list) => SectionCard(
            title: tr.chooseOrganizer,
            icon: Icons.storefront_outlined,
            child: RadioGroup<String>(
              groupValue: _organizerId,
              onChanged: (v) => setState(() => _organizerId = v),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final o in list)
                    RadioListTile<String>(
                      key: Key('organizer-${o.id}'),
                      value: o.id,
                      contentPadding: EdgeInsets.zero,
                      title: Text(o.name),
                      subtitle: Text('${o.area}\n${o.services}'),
                      isThreeLine: true,
                    ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    key: const Key('send-funeral-request'),
                    onPressed: _organizerId == null
                        ? null
                        : () => _request(
                            pid,
                            user,
                            list.firstWhere((o) => o.id == _organizerId),
                          ),
                    icon: const Icon(Icons.send),
                    label: Text(tr.requestQuote),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({required this.request, required this.user});

  final FuneralRequest request;
  final DemoUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final q = request.quote;
    Future<void> setStatus(String s) => runMutation(
      context,
      ref,
      (r) => r.funeral.updateRequestStatus(request.id, s, user),
      success: s == 'interested' ? tr.markedInterested : tr.quoteDeclined,
    );
    return Card(
      key: Key('request-${request.id}'),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    request.organizerName,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                StatusChip(
                  funeralRequestStatusLabel(tr, request.status),
                  color: AppColors.wishes,
                ),
              ],
            ),
            Text(
              tr.sentAt(fmtDateTime(request.createdAt)),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (q == null)
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(tr.waitingForQuote),
              )
            else ...[
              const Divider(),
              Text(
                tr.sampleQuote(fmtBaht(q.amountThb)),
                key: const Key('quote-amount'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(q.items),
              if (q.note != null) Text(tr.remarkValue(q.note!)),
              Text(
                tr.receivedAt(fmtDateTime(q.submittedAt)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    key: Key('interested-${request.id}'),
                    onPressed: request.status == 'interested'
                        ? null
                        : () => setStatus('interested'),
                    child: Text(tr.interested),
                  ),
                  OutlinedButton(
                    key: Key('decline-${request.id}'),
                    onPressed: request.status == 'declined'
                        ? null
                        : () => setStatus('declined'),
                    child: Text(tr.decline),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
