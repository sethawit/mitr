import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/insurance.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'insurance_screens.dart';

String goalLabel(AppLocalizations tr, String k) => switch (k) {
  'debts' => tr.goalDebts,
  'income' => tr.goalIncome,
  'education' => tr.goalEducation,
  'funeral' => tr.goalFuneral,
  'medical' => tr.goalMedical,
  _ => tr.goalOther,
};

/// "If something unexpected happens, what would you want to protect?"
/// The person's own amounts, the cover they recorded, and questions to
/// take to a licensed professional.
class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({super.key});

  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  /// Goal kind to the amount typed; filled from the server once.
  Map<String, TextEditingController>? _amounts;

  Map<String, TextEditingController> _controllers(ProtectionAnalysis a) =>
      _amounts ??= {
        for (final k in goalKinds)
          k: TextEditingController(
            text: switch (a.goals.where((g) => g.kind == k).firstOrNull) {
              final g? when g.amount > 0 => '${g.amount}',
              _ => '',
            },
          ),
      };

  Future<void> _save() async {
    final tr = context.l10n;
    final goals = [
      for (final e in _amounts!.entries)
        if ((int.tryParse(e.value.text.trim()) ?? 0) > 0)
          ProtectionGoal(kind: e.key, amount: int.parse(e.value.text.trim())),
    ];
    await runMutation(
      context,
      ref,
      (r) => r.insurance.saveGoals(goals),
      success: tr.goalsSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return PageScaffold(
      title: tr.analysisTitle,
      children: [
        Text(tr.analysisQuestion, style: t.headlineSmall),
        Text(
          tr.analysisIntro,
          style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        AsyncBody(
          value: ref.watch(analysisProvider),
          builder: (a) {
            final amounts = _controllers(a);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionCard(
                  key: const Key('goals'),
                  title: tr.goalsTitle,
                  icon: Icons.flag_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final k in goalKinds)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TextField(
                            key: Key('goal-$k'),
                            controller: amounts[k],
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: goalLabel(tr, k),
                              suffixText: tr.bahtSuffix,
                            ),
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton(
                          key: const Key('goals-save'),
                          onPressed: _save,
                          child: Text(tr.save),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: tr.coverRecorded,
                  icon: Icons.shield_outlined,
                  child: Column(
                    children: [
                      for (final e in a.cover.entries)
                        if (e.value.count > 0)
                          KeyValueRow(
                            policyKindLabel(tr, e.key),
                            '${tr.policiesCount(e.value.count)} · ${fmtBaht(e.value.cover.toDouble())}',
                          ),
                      if (a.cover.values.every((c) => c.count == 0))
                        Text(tr.policiesEmptyOwn, style: t.bodyMedium),
                    ],
                  ),
                ),
                if (a.questions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SectionCard(
                    key: const Key('questions'),
                    title: tr.questionsTitle,
                    icon: Icons.help_outline,
                    color: AppColors.peachSoft,
                    subtitle: tr.questionsNote,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final q in a.questions)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text('•  $q', style: t.bodyMedium),
                          ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            key: const Key('referral'),
                            icon: const Icon(Icons.support_agent),
                            label: Text(tr.analysisReferral),
                            onPressed: () =>
                                runMutation(context, ref, (r) async {
                                  await r.insurance.askReferral();
                                  return true;
                                }, success: tr.supportAsked),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (a.renewals.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SectionCard(
                    title: tr.renewalCalendar,
                    icon: Icons.event_outlined,
                    child: Column(
                      children: [
                        for (final r in a.renewals)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(r.name),
                            subtitle: Text(fmtDate(r.on)),
                            trailing: Text(fmtBaht(r.premium.toDouble())),
                            onTap: () =>
                                context.push('/protection/${r.policyId}'),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
