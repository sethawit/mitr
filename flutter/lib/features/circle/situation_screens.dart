import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../home/home_screen.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

typedef _Text = String Function(AppLocalizations l);

/// A suggestion on Home: where it leads and what it says.
typedef NextAction = ({
  String key,
  IconData icon,
  _Text title,
  _Text body,
  String route,
});

/// Everything Mitr says about one situation, in one place.
typedef SituationCopy = ({
  IconData icon,
  _Text title,
  _Text body,
  _Text lead,
  List<_Text> firstSteps,
  List<NextAction> next,
});

final Map<Situation, SituationCopy> situations = {
  Situation.needSupport: (
    icon: Icons.favorite_border,
    title: (l) => l.sitNeedSupport,
    body: (l) => l.sitNeedSupportBody,
    lead: (l) => l.sitNeedSupportLead,
    firstSteps: [
      (l) => l.sitNeedSupportStep1,
      (l) => l.sitNeedSupportStep2,
      (l) => l.sitNeedSupportStep3,
    ],
    next: [
      (
        key: 'circle',
        icon: Icons.groups_outlined,
        title: (l) => l.nextCircle,
        body: (l) => l.nextCircleBody,
        route: '/family',
      ),
      (
        key: 'ask',
        icon: Icons.volunteer_activism_outlined,
        title: (l) => l.nextAsk,
        body: (l) => l.nextAskBody,
        route: '/care/tasks',
      ),
      (
        key: 'privacy',
        icon: Icons.lock_outline,
        title: (l) => l.nextPrivacy,
        body: (l) => l.nextPrivacyBody,
        route: '/care/members',
      ),
    ],
  ),
  Situation.supporting: (
    icon: Icons.volunteer_activism_outlined,
    title: (l) => l.sitSupporting,
    body: (l) => l.sitSupportingBody,
    lead: (l) => l.sitSupportingLead,
    firstSteps: [
      (l) => l.sitSupportingStep1,
      (l) => l.sitSupportingStep2,
      (l) => l.sitSupportingStep3,
    ],
    next: [
      (
        key: 'helping',
        icon: Icons.groups_outlined,
        title: (l) => l.nextHelping,
        body: (l) => l.nextHelpingBody,
        route: '/family',
      ),
      (
        key: 'guidance',
        icon: Icons.lightbulb_outline,
        title: (l) => l.nextGuidance,
        body: (l) => l.nextGuidanceBody,
        route: '/start/supporting',
      ),
      (
        key: 'own-circle',
        icon: Icons.person_add_alt,
        title: (l) => l.nextOwnCircle,
        body: (l) => l.nextOwnCircleBody,
        route: '/care/members',
      ),
    ],
  ),
  Situation.preparing: (
    icon: Icons.edit_note,
    title: (l) => l.sitPreparing,
    body: (l) => l.sitPreparingBody,
    lead: (l) => l.sitPreparingLead,
    firstSteps: [
      (l) => l.sitPreparingStep1,
      (l) => l.sitPreparingStep2,
      (l) => l.sitPreparingStep3,
    ],
    next: [
      (
        key: 'contact',
        icon: Icons.contact_phone_outlined,
        title: (l) => l.nextContact,
        body: (l) => l.nextContactBody,
        route: '/care/members',
      ),
      (
        key: 'document',
        icon: Icons.folder_outlined,
        title: (l) => l.nextDocument,
        body: (l) => l.nextDocumentBody,
        route: '/care/vault',
      ),
      (
        key: 'wishes',
        icon: Icons.favorite_border,
        title: (l) => l.nextWishes,
        body: (l) => l.nextWishesBody,
        route: '/plan',
      ),
    ],
  ),
  Situation.bereaved: (
    icon: Icons.spa_outlined,
    title: (l) => l.sitBereaved,
    body: (l) => l.sitBereavedBody,
    lead: (l) => l.sitBereavedLead,
    firstSteps: [
      (l) => l.sitBereavedStep1,
      (l) => l.sitBereavedStep2,
      (l) => l.sitBereavedStep3,
    ],
    next: [
      (
        key: 'attention',
        icon: Icons.checklist,
        title: (l) => l.nextAttention,
        body: (l) => l.nextAttentionBody,
        route: '/start/bereaved',
      ),
      (
        key: 'ask',
        icon: Icons.volunteer_activism_outlined,
        title: (l) => l.nextAskSomeone,
        body: (l) => l.nextAskSomeoneBody,
        route: '/care/tasks',
      ),
      (
        key: 'support',
        icon: Icons.spa_outlined,
        title: (l) => l.nextSupport,
        body: (l) => l.nextSupportBody,
        route: '/care/therapy',
      ),
    ],
  ),
};

/// The four situations as cards. Picking one remembers it and calls [onPick].
class SituationChoices extends ConsumerWidget {
  const SituationChoices({super.key, required this.onPick});

  final ValueChanged<Situation> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, MapEntry(key: s, value: c))
            in situations.entries.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Reveal(
              index: i,
              child: ChoiceCard(
                key: Key('situation-${s.name}'),
                icon: c.icon,
                title: c.title(tr),
                body: c.body(tr),
                onTap: () {
                  ref.read(situationProvider.notifier).set(s);
                  onPick(s);
                },
              ),
            ),
          ),
      ],
    );
  }
}

/// `/start/:situation`: first steps anyone can read before signing up.
/// Nothing on it is saved, and it says so.
class StartScreen extends ConsumerWidget {
  const StartScreen({super.key, required this.situation});

  final Situation situation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final c = situations[situation]!;
    final signedIn = ref.watch(sessionProvider) != null;
    return PageScaffold(
      title: c.title(tr),
      showLanguage: !signedIn,
      children: [
        Text(c.lead(tr), key: const Key('start-lead'), style: t.headlineSmall),
        Text(tr.startFirstSteps, style: t.titleMedium),
        for (final (i, step) in c.firstSteps.indexed)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.accentSoft,
                child: Text(
                  '${i + 1}',
                  style: monoStyle(size: 13, color: AppColors.accent),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(step(tr), style: t.bodyLarge)),
            ],
          ),
        if (!signedIn) ...[
          InfoBanner(tr.startNotSaved, icon: Icons.lock_outline),
          FilledButton(
            key: const Key('start-signup'),
            onPressed: () => context.go('/signup'),
            child: Text(tr.startSave),
          ),
          Wrap(
            children: [
              TextButton(
                key: const Key('start-signin'),
                onPressed: () => context.go('/signin'),
                child: Text(tr.signIn),
              ),
              TextButton(
                key: const Key('start-back'),
                onPressed: () => context.go('/welcome'),
                child: Text(tr.startOtherSituation),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Home with CIRCLE_NAV: up to three next steps for the situation picked,
/// or the situations to pick from. No progress score.
class CircleHomeScreen extends ConsumerWidget {
  const CircleHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final account = ref.watch(accountProvider)!;
    final situation = ref.watch(situationProvider);
    return PageScaffold(
      title: tr.navHome,
      children: [
        Text(tr.homeGreeting(account.name), style: t.headlineSmall),
        const PassingReportBanner(),
        if (situations[situation] case final c?) ...[
          Text(
            c.lead(tr),
            style: t.bodyLarge?.copyWith(color: AppColors.inkMuted),
          ),
          for (final (i, a) in c.next.take(3).indexed)
            Reveal(
              index: i,
              child: ChoiceCard(
                key: Key('next-${a.key}'),
                icon: a.icon,
                title: a.title(tr),
                body: a.body(tr),
                onTap: () => context.go(a.route),
              ),
            ),
          InfoBanner(tr.homeWhoSees, icon: Icons.lock_outline),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('change-situation'),
              onPressed: () => ref.read(situationProvider.notifier).clear(),
              child: Text(tr.homeChangeSituation),
            ),
          ),
        ] else ...[
          Text(tr.welcomeHowBody, style: t.bodyLarge),
          SituationChoices(onPick: (_) {}),
        ],
      ],
    );
  }
}

/// My Space: the person's own records and plans, and who can see them.
class MySpaceScreen extends StatelessWidget {
  const MySpaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    Widget row(IconData icon, String title, String path) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: ListTile(
          key: Key('space-$path'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          leading: IconTile(icon),
          title: Text(title),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go(path),
        ),
      ),
    );
    return PageScaffold(
      title: tr.navSpace,
      children: [
        InfoBanner(tr.spaceWhoSees, icon: Icons.lock_outline),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(
              Icons.contact_phone_outlined,
              tr.spaceContacts,
              '/care/members',
            ),
            row(Icons.folder_outlined, tr.documentsTitle, '/care/vault'),
            row(Icons.favorite_border, tr.navWishes, '/plan'),
          ],
        ),
        Text(tr.spaceLater, style: t.titleMedium),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(
              Icons.description_outlined,
              tr.livingWillTitle,
              '/plan/living-will',
            ),
            row(Icons.local_florist_outlined, tr.navFuneral, '/funeral'),
            row(Icons.spa_outlined, tr.lpTherapy, '/care/therapy'),
          ],
        ),
      ],
    );
  }
}

/// Puts the app in the view a tab reads from: Home and My Space are the
/// person's own records, My Circle the circle picked there. Deep links
/// land here too, so the view follows the page rather than the tap.
class TabView extends ConsumerStatefulWidget {
  const TabView({super.key, required this.view, required this.child});

  final AppView view;
  final Widget child;

  @override
  ConsumerState<TabView> createState() => _TabViewState();
}

class _TabViewState extends ConsumerState<TabView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(viewProvider) != widget.view) {
        ref.read(viewProvider.notifier).set(widget.view);
      }
    });
  }

  // Nothing until the view matches, so no frame shows or fetches the
  // other view's records.
  @override
  Widget build(BuildContext context) => ref.watch(viewProvider) == widget.view
      ? widget.child
      : const SizedBox.shrink();
}
