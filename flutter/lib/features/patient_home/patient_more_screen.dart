import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';

class PatientMoreScreen extends ConsumerWidget {
  const PatientMoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    final checkIns = ref.watch(checkInsProvider(pid));
    final questions = (checkIns.value ?? const [])
        .where((c) => c.note != null && c.note!.contains('?'))
        .toList();

    return DemoScaffold(
      title: tr.navMore,
      children: [
        Card(
          child: ListTile(
            key: const Key('open-care-guide'),
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(tr.careGuideTitle),
            subtitle: Text(tr.careGuideSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/patient/guide/articles'),
          ),
        ),
        SectionCard(
          title: tr.questionsForTeam,
          icon: Icons.question_answer_outlined,
          child: Text(
            questions.isEmpty
                ? tr.questionsHowTo
                : questions.map((c) => '• ${c.note}').join('\n'),
          ),
        ),
        AsyncBody(
          value: patient,
          builder: (p) => SectionCard(
            title: tr.profileDemo,
            icon: Icons.badge_outlined,
            child: Column(
              children: [
                KeyValueRow(tr.name, p.displayName),
                KeyValueRow('HN', p.demoHn),
                KeyValueRow(tr.age, p.age?.toString()),
                KeyValueRow(tr.diagnosis, p.diagnosis),
              ],
            ),
          ),
        ),
        SectionCard(
          title: tr.consentPrivacy,
          icon: Icons.privacy_tip_outlined,
          child: Text('${tr.consentBody}\n• ${tr.monitoringDisclaimer}'),
        ),
        SectionCard(
          title: tr.languageLabel,
          icon: Icons.translate,
          trailing: const LanguageSwitch(),
          child: Text(tr.languageBody),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => context.go('/patient/wishes/contacts'),
              icon: const Icon(Icons.people_alt_outlined),
              label: Text(tr.manageSharing),
            ),
            OutlinedButton.icon(
              key: const Key('replay-onboarding'),
              onPressed: () => context.go('/onboarding'),
              icon: const Icon(Icons.replay),
              label: Text(tr.replayOnboarding),
            ),
          ],
        ),
      ],
    );
  }
}
