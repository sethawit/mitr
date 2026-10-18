import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/mock/seed.dart';
import '../../data/models/funeral.dart';
import '../../data/models/vault.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../funeral/funeral_screen.dart';
import '../therapy/therapy_screen.dart';

/// A family member sees only where the funeral is and which company takes
/// care of the body, plus one button to tell the team the patient has
/// passed away.
class FamilyHomeScreen extends ConsumerWidget {
  const FamilyHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return DemoScaffold(
      title: tr.navHome,
      children: [
        AsyncBody(
          value: ref.watch(familyViewProvider),
          builder: (v) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr.familyHomeTitle(v.patientName),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                tr.familyHomeIntro,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
              ),
              const SizedBox(height: 14),
              _VendorCard(
                key: const Key('family-temple'),
                kind: VendorKind.temple,
                title: tr.familyPlace,
                vendor: v.temple,
              ),
              const SizedBox(height: 14),
              _VendorCard(
                key: const Key('family-bodycare'),
                kind: VendorKind.coffin,
                title: tr.familyCompany,
                vendor: v.bodyCare,
              ),
              if (v.temple != null) ...[
                const SizedBox(height: 10),
                Text(
                  v.paid ? tr.familyPaid : tr.familyNotPaid,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (v.therapy.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  tr.familyTherapyTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final p in v.therapy) ...[
                  TherapyPlanCard(plan: p),
                  const SizedBox(height: 10),
                ],
              ],
              const SizedBox(height: 14),
              _PassingCard(reportedAt: v.passingReportedAt),
            ],
          ),
        ),
      ],
    );
  }
}

class _VendorCard extends StatelessWidget {
  const _VendorCard({
    super.key,
    required this.kind,
    required this.title,
    required this.vendor,
  });

  final VendorKind kind;
  final String title;
  final Vendor? vendor;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final v = vendor;
    return SectionCard(
      title: title,
      icon: kind.icon,
      child: v == null
          ? EmptyState(tr.familyNotChosen, icon: kind.icon)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v.name, style: Theme.of(context).textTheme.titleMedium),
                if (v.detail != null)
                  Text(v.detail!, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 6),
                KeyValueRow(tr.familyArea, v.area),
                if (v.phone != null)
                  KeyValueRow(tr.familyPhone, v.phone, mono: true),
              ],
            ),
    );
  }
}

class _PassingCard extends ConsumerWidget {
  const _PassingCard({required this.reportedAt});

  final DateTime? reportedAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final reported = reportedAt;
    return SectionCard(
      key: const Key('family-passing'),
      title: tr.passingTitle,
      icon: Icons.support_agent,
      color: AppColors.accentSoft,
      subtitle: reported == null
          ? tr.passingBody
          : tr.passingReported(fmtDateTime(reported)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeyValueRow(tr.teamPhoneLabel, teamPhone, mono: true),
          KeyValueRow(tr.teamLineLabel, teamLine, mono: true),
          const SizedBox(height: 10),
          if (reported == null)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                key: const Key('passing-notify'),
                onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    title: tr.passingConfirmTitle,
                    body: tr.passingConfirmBody,
                    confirm: tr.passingNotify,
                  );
                  if (!ok || !context.mounted) return;
                  await runMutation(
                    context,
                    ref,
                    (r) => r.services.request(ServiceKind.passing),
                    success: tr.passingSent,
                  );
                },
                icon: const Icon(Icons.call_outlined),
                label: Text(tr.passingNotify),
              ),
            ),
        ],
      ),
    );
  }
}
