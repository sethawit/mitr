import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/therapy.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../payment/payment_panel.dart';

/// The last search, so the booking screen knows who the sessions are for.
class TherapyNeedNotifier extends Notifier<TherapyNeed?> {
  @override
  TherapyNeed? build() => null;

  void set(TherapyNeed need) => state = need;
}

final therapyNeedProvider = NotifierProvider<TherapyNeedNotifier, TherapyNeed?>(
  TherapyNeedNotifier.new,
);

/// Sessions with a licensed therapist for the people the patient leaves
/// behind: what is booked, and a search by age, distance and language.
class TherapyScreen extends ConsumerWidget {
  const TherapyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return PageScaffold(
      title: tr.titleTherapy,
      children: [
        Text(tr.therapyTitle, style: Theme.of(context).textTheme.headlineSmall),
        Text(
          tr.therapyIntro,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        AsyncBody(
          value: ref.watch(therapyPlansProvider),
          builder: (plans) => plans.isEmpty
              ? EmptyState(tr.therapyNone, icon: Icons.favorite_outline)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final p in plans) ...[
                      TherapyPlanCard(
                        plan: p,
                        onTap: p.isConfirmed
                            ? null
                            : () => context.go('/plan/therapy/pay/${p.id}'),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
        ),
        const _Finder(),
      ],
    );
  }
}

class _Finder extends ConsumerStatefulWidget {
  const _Finder();

  @override
  ConsumerState<_Finder> createState() => _FinderState();
}

class _FinderState extends ConsumerState<_Finder> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  String _relation = 'child';
  String? _hospital;
  double _maxKm = 5;
  bool _grief = true;
  late String _language = ref.read(localeProvider).languageCode;
  TherapyNeed? _searched;
  bool _prefilled = false;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  /// Start from who the patient already said they worry about.
  void _prefill() {
    if (_prefilled) return;
    // The conversation in progress first, then the saved plan.
    final answers = [
      ...ref.read(draftProvider).answers,
      ...?ref.read(planProvider).value?.answers,
    ];
    final who = answers
        .where((a) => a.questionId == 'loved_one')
        .firstOrNull
        ?.optionIds
        .firstOrNull;
    if (who != null && who != 'friend') _relation = who;
    _prefilled = true;
  }

  void _search(String hospitalId) {
    if (!_form.currentState!.validate()) return;
    final need = TherapyNeed(
      recipientName: _name.text.trim(),
      relation: _relation,
      recipientAge: int.parse(_age.text.trim()),
      hospitalId: hospitalId,
      grief: _grief,
      maxKm: _maxKm,
      language: _language,
    );
    ref.read(therapyNeedProvider.notifier).set(need);
    setState(() => _searched = need);
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    _prefill();

    return AsyncBody(
      value: ref.watch(hospitalsProvider),
      builder: (hospitals) {
        final hospitalId = _hospital ?? hospitals.first.id;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionCard(
              key: const Key('therapy-find'),
              title: tr.therapyFind,
              icon: Icons.search,
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(tr.therapyForWho, style: t.labelLarge),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final r in [
                          'self',
                          'child',
                          'parent',
                          'spouse',
                          'sibling',
                          'other',
                        ])
                          ChoiceChip(
                            key: Key('rel-$r'),
                            label: Text(relationLabel(tr, r)),
                            selected: _relation == r,
                            onSelected: (_) => setState(() => _relation = r),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            key: const Key('therapy-name'),
                            controller: _name,
                            decoration: InputDecoration(
                              labelText: tr.fieldName,
                            ),
                            validator: (v) => (v?.trim().isEmpty ?? true)
                                ? tr.errRequired
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            key: const Key('therapy-age'),
                            controller: _age,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: tr.fieldAge),
                            validator: (v) {
                              final n = int.tryParse(v?.trim() ?? '');
                              return n == null || n < 1 || n > 110
                                  ? tr.errAge
                                  : null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(tr.fieldHospital, style: t.labelLarge),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      key: const Key('therapy-hospital'),
                      initialValue: hospitalId,
                      isExpanded: true,
                      items: [
                        for (final h in hospitals)
                          DropdownMenuItem(value: h.id, child: Text(h.name)),
                      ],
                      onChanged: (v) => setState(() => _hospital = v),
                    ),
                    const SizedBox(height: 14),
                    Text(tr.fieldDistance, style: t.labelLarge),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final km in const [3.0, 5.0, 10.0, 20.0])
                          ChoiceChip(
                            key: Key('km-${km.round()}'),
                            label: Text(tr.kmValue('${km.round()}')),
                            selected: _maxKm == km,
                            onSelected: (_) => setState(() => _maxKm = km),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(tr.fieldLanguage, style: t.labelLarge),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final (code, label) in [
                          ('th', tr.langThai),
                          ('en', tr.langEnglish),
                        ])
                          ChoiceChip(
                            label: Text(label),
                            selected: _language == code,
                            onSelected: (_) => setState(() => _language = code),
                          ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _grief,
                      onChanged: (v) => setState(() => _grief = v),
                      title: Text(tr.griefFocus),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton.icon(
                        key: const Key('therapy-search'),
                        onPressed: () => _search(hospitalId),
                        icon: const Icon(Icons.search),
                        label: Text(tr.therapySearch),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_searched case final need?) ...[
              const SizedBox(height: 14),
              _Results(need: need),
            ],
          ],
        );
      },
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.need});

  final TherapyNeed need;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final found = ref.watch(therapistSearchProvider(jsonEncode(need.toJson())));
    return AsyncBody(
      value: found,
      builder: (list) => list.isEmpty
          ? EmptyState(tr.therapyNoResults, icon: Icons.search_off)
          : Column(
              key: const Key('therapy-results'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr.therapyResults('${list.length}'),
                  style: monoStyle(size: 12, color: AppColors.inkMuted),
                ),
                const SizedBox(height: 8),
                for (final th in list) ...[
                  TherapistTile(
                    therapist: th,
                    onTap: () => context.go('/plan/therapy/t/${th.id}'),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
    );
  }
}

/// The therapist's photo when the backend has one, else initials on a
/// brand colour.
class TherapistAvatar extends StatelessWidget {
  const TherapistAvatar({super.key, required this.therapist, this.size = 56});

  final Therapist therapist;
  final double size;

  static const _tones = [
    (AppColors.accentSoft, AppColors.accent),
    (AppColors.peachSoft, AppColors.peachDeep),
    (AppColors.surfaceSunken, AppColors.ink),
  ];

  @override
  Widget build(BuildContext context) {
    final initials = therapist.initials;
    final (bg, fg) = _tones[therapist.id.hashCode.abs() % _tones.length];
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Text(
        initials,
        style: typeStyle(size * 0.34, 600, color: fg, height: 1),
      ),
    );
    final url = therapist.photoUrl;
    if (url == null) return fallback;
    return ClipOval(
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

/// ★ 4.9 (128) · 9 yrs
class TherapistStats extends StatelessWidget {
  const TherapistStats({super.key, required this.therapist});

  final Therapist therapist;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final th = therapist;
    return Wrap(
      spacing: 10,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (th.reviewCount > 0)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star_rounded,
                size: 16,
                color: AppColors.peachDeep,
              ),
              const SizedBox(width: 2),
              Flexible(
                child: Text(
                  tr.ratingReviews(
                    th.rating.toStringAsFixed(1),
                    '${th.reviewCount}',
                  ),
                  style: t.labelMedium,
                ),
              ),
            ],
          ),
        if (th.yearsExperience > 0)
          Text(tr.yearsExp('${th.yearsExperience}'), style: t.labelMedium),
      ],
    );
  }
}

class TherapistTile extends StatelessWidget {
  const TherapistTile({super.key, required this.therapist, this.onTap});

  final Therapist therapist;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final th = therapist;
    final body = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TherapistAvatar(therapist: th),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(th.name, style: t.titleSmall),
                Text(th.title, style: t.bodySmall),
                const SizedBox(height: 4),
                TherapistStats(therapist: th),
                const SizedBox(height: 2),
                Text(
                  tr.perSession(fmtBaht(th.pricePerSession)),
                  style: monoStyle(size: 13, weight: 500),
                ),
                const SizedBox(height: 6),
                Text(
                  [
                    th.clinic,
                    if (th.distanceKm != null)
                      tr.kmValue(th.distanceKm!.toStringAsFixed(1)),
                  ].join(' · '),
                  style: t.bodySmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final sp in th.specialties)
                      StatusChip(
                        sp.label(tr),
                        color: sp == TherapySpecialty.grief
                            ? AppColors.accent
                            : AppColors.inkMuted,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return body;
    return Pressable(
      key: Key('therapist-${th.id}'),
      borderRadius: 16,
      onTap: onTap!,
      child: body,
    );
  }
}

/// The full profile: who they are, experience, where they work, education,
/// how they work, when, and what families said.
class TherapistProfile extends ConsumerWidget {
  const TherapistProfile({super.key, required this.therapist});

  final Therapist therapist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final th = therapist;
    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.titleSmall),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );

    return SectionCard(
      key: const Key('therapist-profile'),
      title: th.name,
      subtitle: th.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TherapistAvatar(therapist: th, size: 88),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusChip(
                      tr.licenseLabel(th.licenseNo),
                      color: AppColors.accent,
                      mono: true,
                    ),
                    const SizedBox(height: 8),
                    TherapistStats(therapist: th),
                    if (th.sessionsDone > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        tr.sessionsDone('${th.sessionsDone}'),
                        style: t.labelMedium,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (th.bio.isNotEmpty) section(tr.aboutTherapist, Text(th.bio)),
          if (th.currentWork.isNotEmpty)
            section(
              tr.currentWork,
              Text(tr.currentWorkLine(th.currentWork, '${th.yearsExperience}')),
            ),
          if (th.education.isNotEmpty)
            section(
              tr.education,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final e in th.education) Text('•  $e')],
              ),
            ),
          section(
            tr.approaches,
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final sp in th.specialties)
                  StatusChip(sp.label(tr), color: AppColors.accent),
                for (final a in th.approaches) StatusChip(a),
              ],
            ),
          ),
          section(
            tr.availability,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (th.availability.isNotEmpty) Text(th.availability),
                Text(
                  [
                    th.clinic,
                    th.phone,
                    if (th.distanceKm != null)
                      tr.kmValue(th.distanceKm!.toStringAsFixed(1)),
                  ].join(' · '),
                  style: t.bodySmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('therapist-call'),
                      onPressed: () => ref.read(linkOpenerProvider)(
                        Uri.parse(
                          'tel:${th.phone.replaceAll(RegExp(r'[^0-9+]'), '')}',
                        ),
                      ),
                      icon: const Icon(Icons.call_outlined, size: 18),
                      label: Text(tr.callClinic),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => ref.read(linkOpenerProvider)(
                        Uri.parse(
                          'https://www.google.com/maps?q=${th.lat},${th.lng}',
                        ),
                      ),
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: Text(tr.openMap),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (th.reviews.isNotEmpty)
            section(
              tr.reviewsTitle,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final r in th.reviews)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSunken,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              for (var i = 0; i < 5; i++)
                                Icon(
                                  i < r.rating
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 14,
                                  color: AppColors.peachDeep,
                                ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(r.author, style: t.labelMedium),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('“${r.text}”', style: t.bodyMedium),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class TherapyPlanCard extends StatelessWidget {
  const TherapyPlanCard({super.key, required this.plan, this.onTap});

  final TherapyPlan plan;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final p = plan;
    final waiting = p.status == TherapyStatus.waitingActivation;
    return SectionCard(
      key: Key('therapy-plan-${p.id}'),
      title: tr.therapyFor(
        p.need.recipientName,
        relationLabel(tr, p.need.relation),
        p.therapist?.name ?? '',
      ),
      icon: Icons.favorite_outline,
      color: waiting ? AppColors.peachSoft : AppColors.accentSoft,
      trailing: StatusChip(
        p.status.label(tr),
        color: p.isConfirmed ? AppColors.accent : AppColors.peachDeep,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              tr.sessionsCount('${p.sessions}'),
              if (p.therapist != null) p.therapist!.clinic,
              if (p.therapist != null) p.therapist!.phone,
            ].join(' · '),
            style: t.bodySmall,
          ),
          if (p.dates.isNotEmpty)
            Text(
              tr.therapyDates(p.dates.map((d) => fmtDate(d)).join(', ')),
              style: t.bodySmall,
            ),
          if (waiting)
            Text(
              tr.therapyWaitingBody(p.need.recipientName),
              style: t.bodySmall,
            ),
          if (p.isConfirmed)
            Text(
              key: Key('therapy-answer-${p.id}'),
              switch (p.partnerStatus) {
                'declined' => tr.therapistDeclined,
                'accepted' when p.confirmedAt != null => tr.therapistConfirmed(
                  fmtDateTime(p.confirmedAt),
                ),
                'accepted' => tr.therapistAccepted,
                _ => tr.therapistPending,
              },
              style: t.bodySmall?.copyWith(
                color: p.partnerStatus == 'declined'
                    ? AppColors.danger
                    : AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (p.partnerNote != null && p.partnerNote!.isNotEmpty)
            Text(p.partnerNote!, style: t.bodySmall),
          if (onTap != null) ...[
            const SizedBox(height: 8),
            Consumer(
              builder: (context, ref, _) => FilledButton(
                onPressed: onTap,
                child: Text(payStepLabel(ref, tr)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
