import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import 'check_in_card.dart';
import 'symptom_timeline.dart';
import '../../l10n/l10n.dart';

class SymptomsScreen extends ConsumerStatefulWidget {
  const SymptomsScreen({super.key});

  @override
  ConsumerState<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends ConsumerState<SymptomsScreen> {
  AppLocalizations get tr => context.l10n;

  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final reports = ref.watch(symptomsProvider((patientId: pid, days: _days)));
    final timeline = ref.watch(timelineProvider(pid));
    final from = DateTime.now().subtract(Duration(days: _days));

    return DemoScaffold(
      title: tr.mySymptoms,
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new-symptom'),
        onPressed: () => context.go('/patient/symptoms/new'),
        icon: const Icon(Icons.edit_note),
        label: Text(tr.reportSymptom),
      ),
      children: [
        CheckInCard(patientId: pid),
        RangeSelector(days: _days, onChanged: (d) => setState(() => _days = d)),
        AsyncBody(
          value: reports,
          builder: (list) => SymptomTrendSummary(reports: list),
        ),
        AsyncBody(
          value: reports,
          builder: (list) => SectionCard(
            title: tr.symptomTimelineCount('${list.length}'),
            icon: Icons.timeline,
            subtitle: tr.chemoDatesShown,
            child: SymptomTimeline(
              reports: list,
              treatment: (timeline.value ?? const [])
                  .where(
                    (e) =>
                        e.administeredAt != null &&
                        e.administeredAt!.isAfter(from),
                  )
                  .where(
                    (e) => [
                      'chemotherapy',
                      'radiotherapy',
                      'targeted',
                    ].contains(e.type),
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }
}
