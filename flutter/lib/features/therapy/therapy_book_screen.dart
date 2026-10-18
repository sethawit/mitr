import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/therapy.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../payment/payment_panel.dart';
import 'therapy_screen.dart';

/// One therapist: how many sessions, and whether they start now or after
/// the patient passes away.
class TherapyBookScreen extends ConsumerStatefulWidget {
  const TherapyBookScreen({super.key, required this.therapistId});

  final String therapistId;

  @override
  ConsumerState<TherapyBookScreen> createState() => _TherapyBookScreenState();
}

class _TherapyBookScreenState extends ConsumerState<TherapyBookScreen> {
  int _sessions = 4;
  TherapyMode _mode = TherapyMode.afterPassing;
  DateTime? _first;
  bool _busy = false;

  /// The first session, then one a week.
  List<DateTime> get _dates => [
    if (_first != null)
      for (var i = 0; i < _sessions; i++) _first!.add(Duration(days: 7 * i)),
  ];

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDate: _first ?? now.add(const Duration(days: 3)),
    );
    if (d != null) {
      setState(() => _first = DateTime(d.year, d.month, d.day, 10));
    }
  }

  Future<void> _continue(TherapyNeed need) async {
    setState(() => _busy = true);
    final router = GoRouter.of(context);
    final plan = await runMutation(
      context,
      ref,
      (r) => r.therapy.createTherapyPlan(
        therapistId: widget.therapistId,
        need: need,
        sessions: _sessions,
        mode: _mode,
        dates: _dates,
      ),
    );
    if (mounted) setState(() => _busy = false);
    if (plan != null) router.go('/plan/therapy/pay/${plan.id}');
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final need = ref.watch(therapyNeedProvider);
    return DemoScaffold(
      title: tr.therapyBookTitle,
      children: [
        AsyncBody(
          value: ref.watch(therapistProvider(widget.therapistId)),
          builder: (th) {
            if (th == null) {
              return EmptyState(tr.therapyNoResults, icon: Icons.search_off);
            }
            final ready = _mode == TherapyMode.afterPassing || _first != null;
            if (need == null) {
              // The profile stands alone; booking needs to know who for.
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TherapistProfile(therapist: th),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      key: const Key('therapy-who-first'),
                      onPressed: () => context.go('/plan/therapy'),
                      icon: const Icon(Icons.person_search),
                      label: Text(tr.therapyWhoFirst),
                    ),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TherapistProfile(therapist: th),
                const SizedBox(height: 14),
                SectionCard(
                  title: tr.therapySessions,
                  icon: Icons.event_repeat,
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final n in const [1, 4, 8])
                        ChoiceChip(
                          key: Key('sessions-$n'),
                          label: Text(tr.sessionsCount('$n')),
                          selected: _sessions == n,
                          onSelected: (_) => setState(() => _sessions = n),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SectionCard(
                  title: tr.therapyWhen,
                  icon: Icons.schedule,
                  child: RadioGroup<TherapyMode>(
                    groupValue: _mode,
                    onChanged: (m) => setState(() => _mode = m ?? _mode),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        RadioListTile<TherapyMode>(
                          key: const Key('mode-after'),
                          value: TherapyMode.afterPassing,
                          contentPadding: EdgeInsets.zero,
                          title: Text(tr.modeAfter),
                          subtitle: Text(tr.modeAfterBody(need.recipientName)),
                        ),
                        RadioListTile<TherapyMode>(
                          key: const Key('mode-now'),
                          value: TherapyMode.now,
                          contentPadding: EdgeInsets.zero,
                          title: Text(tr.modeNow),
                          subtitle: Text(tr.modeNowBody),
                        ),
                        if (_mode == TherapyMode.now)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              key: const Key('pick-date'),
                              onPressed: _pickDate,
                              icon: const Icon(Icons.calendar_today, size: 18),
                              label: Text(
                                _first == null
                                    ? tr.pickDate
                                    : '${tr.firstSession}: ${fmtDate(_first)}',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: Text(tr.total, style: t.titleMedium)),
                    Text(
                      fmtBaht(th.pricePerSession * _sessions),
                      key: const Key('therapy-total'),
                      style: monoStyle(size: 18, weight: 500),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    key: const Key('therapy-continue'),
                    onPressed: _busy || !ready ? null : () => _continue(need),
                    icon: const Icon(Icons.payment),
                    label: Text(tr.funeralGoPay),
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

/// Pays for a therapy plan, then confirms it.
class TherapyPayScreen extends ConsumerWidget {
  const TherapyPayScreen({super.key, required this.planId});

  final String planId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return DemoScaffold(
      title: tr.payTitle,
      children: [
        AsyncBody(
          value: ref.watch(therapyPlansProvider),
          builder: (plans) {
            final p = plans.where((x) => x.id == planId).firstOrNull;
            if (p == null) return EmptyState(tr.therapyNone);
            if (p.isPaid) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TherapyPlanCard(plan: p),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton(
                      key: const Key('therapy-done'),
                      onPressed: () => context.go('/plan/therapy'),
                      child: Text(tr.therapyPaid),
                    ),
                  ),
                ],
              );
            }
            return PaymentPanel(
              summaryTitle: tr.therapySummary,
              summary: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KeyValueRow(tr.therapyForWho, p.need.recipientName),
                  KeyValueRow(tr.therapistLabel, p.therapist?.name),
                  KeyValueRow(
                    tr.therapySessions,
                    tr.sessionsCount('${p.sessions}'),
                  ),
                  KeyValueRow(
                    tr.therapyWhen,
                    p.mode == TherapyMode.now ? tr.modeNow : tr.modeAfter,
                  ),
                ],
              ),
              amount: p.total,
              start: (r, m) => r.therapy.startTherapyPayment(p.id, m),
              isPaid: (r, ref) async =>
                  (await r.therapy.refreshTherapyPayment(ref)).isPaid,
            );
          },
        ),
        Text(
          tr.therapyNote,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}
