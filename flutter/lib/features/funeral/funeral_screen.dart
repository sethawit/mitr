import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/step_flow.dart';
import '../../data/models/funeral.dart';
import '../../data/models/therapy.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../payment/payment_panel.dart';

/// First how the patient wants the farewell (faith, theme, music, food,
/// flowers, coffin, budget), then one place of worship, coffin and body
/// care, flowers and food that fit, with the total and payment.
class FuneralScreen extends ConsumerStatefulWidget {
  const FuneralScreen({super.key});

  @override
  ConsumerState<FuneralScreen> createState() => _FuneralScreenState();
}

class _FuneralScreenState extends ConsumerState<FuneralScreen> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return PageScaffold(
      title: tr.funeralTitle,
      children: [
        AsyncBody(
          value: ref.watch(orderProvider),
          builder: (order) {
            if (order.isConfirmed) return PaidOrderCard(order: order);
            return AsyncBody(
              value: ref.watch(areasProvider),
              builder: (areas) {
                final prefs = order.preferences;
                if (prefs == null || _editing) {
                  return PreferencesForm(
                    initial: prefs,
                    onSave: (p) async {
                      final saved = await runMutation(
                        context,
                        ref,
                        (r) => r.funeral.saveOrder(
                          order.areaId ?? areas.first.id,
                          order.picks,
                          preferences: p,
                        ),
                      );
                      if (saved != null && mounted) {
                        setState(() => _editing = false);
                      }
                    },
                  );
                }
                return _Picker(
                  key: ValueKey(order.preferences?.toJson().toString()),
                  order: order,
                  areas: areas,
                  prefs: prefs,
                  onEditPrefs: () => setState(() => _editing = true),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _Picker extends ConsumerStatefulWidget {
  const _Picker({
    super.key,
    required this.order,
    required this.areas,
    required this.prefs,
    required this.onEditPrefs,
  });

  final FuneralOrder order;
  final List<ServiceArea> areas;
  final FuneralPreferences prefs;
  final VoidCallback onEditPrefs;

  @override
  ConsumerState<_Picker> createState() => _PickerState();
}

class _PickerState extends ConsumerState<_Picker> {
  late String _areaId = widget.order.areaId ?? widget.areas.first.id;
  late final Map<VendorKind, String> _picks = {...widget.order.picks};
  bool _busy = false;

  bool get _dirty =>
      _areaId != widget.order.areaId ||
      _picks.length != widget.order.picks.length ||
      _picks.entries.any((e) => widget.order.picks[e.key] != e.value);

  /// [quiet] when saving on the way to payment: no message to cover it.
  Future<bool> _save({bool quiet = false}) async {
    if (!_dirty) return true;
    setState(() => _busy = true);
    final saved = await runMutation(
      context,
      ref,
      (r) => r.funeral.saveOrder(_areaId, _picks),
      success: quiet ? null : context.l10n.funeralSaved,
    );
    if (mounted) setState(() => _busy = false);
    return saved != null;
  }

  Future<void> _pay() async {
    final router = GoRouter.of(context);
    if (await _save(quiet: true)) router.go('/plan/funeral/pay');
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final query = vendorQuery(_areaId, widget.prefs);
    final vendors = ref.watch(vendorsProvider(query));
    final byId = {for (final v in vendors.value ?? const <Vendor>[]) v.id: v};
    final low = widget.prefs.budget == 'low';
    final kinds = VendorKind.values;
    // Package (low budget only), area, one step per kind, then the summary.
    final summaryIndex = (low ? 1 : 0) + 1 + kinds.length;
    final complete = _picks.length == kinds.length;

    return StepFlow(
      initialStep: complete ? summaryIndex : 0,
      finishLabel: tr.save,
      onFinish: () {},
      steps: [
        if (low)
          FlowStep(
            title: tr.packageTitle,
            showNext: false,
            child: _PackageCard(
              query: query,
              onUse: (picks) {
                setState(() {
                  _picks
                    ..clear()
                    ..addAll(picks);
                });
                StepFlow.of(context)?.goTo(summaryIndex);
              },
            ),
          ),
        FlowStep(
          title: tr.funeralArea,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OptionList(
                keyPrefix: 'funeral-area',
                options: [for (final a in widget.areas) (a.id, a.name)],
                selected: _areaId,
                onPick: (id) => setState(() => _areaId = id),
              ),
              const SizedBox(height: 6),
              InfoBanner(
                tr.funeralReplaceNote('${Vendor.nearKm.round()}'),
                icon: Icons.swap_horiz,
                color: AppColors.peachDeep,
              ),
            ],
          ),
        ),
        for (final kind in kinds)
          FlowStep(
            title: kind.label(tr),
            subtitle: tr.bestFitFirst,
            canContinue: _picks[kind] != null,
            child: AsyncBody(
              value: vendors,
              builder: (list) => Column(
                key: Key('kind-${kind.name}'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final v in list.where((v) => v.kind == kind))
                    _VendorTile(
                      vendor: v,
                      fits: matchesPreference(v, widget.prefs),
                      selected: _picks[kind] == v.id,
                      onTap: () {
                        setState(() => _picks[kind] = v.id);
                        final flow = StepFlow.of(context);
                        Future.delayed(const Duration(milliseconds: 180), () {
                          if (mounted) flow?.next();
                        });
                      },
                    ),
                ],
              ),
            ),
          ),
        FlowStep(
          title: tr.funeralSummary,
          showNext: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Summary(
                picks: {for (final e in _picks.entries) e.key: ?byId[e.value]},
                busy: _busy,
                dirty: _dirty,
                onSave: () => _save(),
                onPay: _pay,
              ),
              const SizedBox(height: 14),
              _PrefsSummary(prefs: widget.prefs, onEdit: widget.onEditPrefs),
            ],
          ),
        ),
      ],
    );
  }
}

class _VendorTile extends StatelessWidget {
  const _VendorTile({
    required this.vendor,
    required this.selected,
    required this.onTap,
    this.fits = false,
  });

  final Vendor vendor;
  final bool fits;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OptionRow(
        key: Key('vendor-${vendor.id}'),
        label: vendor.name,
        selected: selected,
        onTap: onTap,
        trailing: Text(
          fmtBaht(vendor.price),
          style: monoStyle(size: 14, weight: 500),
        ),
        detail: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (vendor.detail != null) Text(vendor.detail!, style: t.bodySmall),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  tr.vendorWhere(
                    vendor.area,
                    (vendor.distanceKm ?? 0).toStringAsFixed(1),
                  ),
                  style: monoStyle(size: 12, color: AppColors.inkMuted),
                ),
                if (fits) StatusChip(tr.fitsYou, color: AppColors.accent),
                if (!vendor.isNear)
                  StatusChip(tr.mayBeReplaced, color: AppColors.peachDeep),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.picks,
    required this.busy,
    required this.dirty,
    required this.onSave,
    required this.onPay,
  });

  final Map<VendorKind, Vendor> picks;
  final bool busy;
  final bool dirty;
  final VoidCallback onSave;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final total = picks.values.fold<double>(0, (s, v) => s + v.price);
    final complete = picks.length == VendorKind.values.length;
    return SectionCard(
      key: const Key('funeral-summary'),
      title: tr.funeralSummary,
      icon: Icons.receipt_long_outlined,
      color: AppColors.accentSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrderLines(picks: picks),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  tr.total,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                fmtBaht(total),
                key: const Key('funeral-total'),
                style: monoStyle(size: 18, weight: 500),
              ),
            ],
          ),
          if (!complete) ...[
            const SizedBox(height: 8),
            Text(
              tr.funeralPickAll,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                key: const Key('funeral-pay'),
                onPressed: busy || !complete ? null : onPay,
                icon: const Icon(Icons.payment),
                label: Consumer(
                  builder: (context, ref, _) => Text(payStepLabel(ref, tr)),
                ),
              ),
              OutlinedButton(
                key: const Key('funeral-save'),
                onPressed: busy || !dirty ? null : onSave,
                child: Text(tr.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One line per kind: what was picked and its price.
class OrderLines extends StatelessWidget {
  const OrderLines({super.key, required this.picks});

  final Map<VendorKind, Vendor> picks;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final kind in VendorKind.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kind.label(tr), style: t.bodySmall),
                      Text(picks[kind]?.name ?? '—', style: t.bodyMedium),
                    ],
                  ),
                ),
                Text(
                  picks[kind] == null ? '—' : fmtBaht(picks[kind]!.price),
                  style: monoStyle(size: 14),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// After payment the choices are locked; changes go through the team.
class PaidOrderCard extends StatelessWidget {
  const PaidOrderCard({super.key, required this.order});

  final FuneralOrder order;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('funeral-paid'),
      title: order.isPaid ? tr.funeralPaidTitle : tr.confirmedTitle,
      icon: Icons.verified_outlined,
      color: AppColors.accentSoft,
      subtitle: order.isPaid
          ? tr.funeralPaidBody(
              fmtDateTime(order.paidAt),
              order.paymentMethod?.label(tr) ?? '—',
            )
          : tr.confirmedBody(fmtDateTime(order.confirmedAt)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrderLines(picks: order.vendors),
          const Divider(height: 24),
          KeyValueRow(tr.total, fmtBaht(order.total), mono: true),
          if (order.isPaid)
            KeyValueRow(tr.paymentRef, order.paymentRef, mono: true),
          const SizedBox(height: 8),
          InfoBanner(tr.funeralPaidChange),
        ],
      ),
    );
  }
}

extension VendorKindIcon on VendorKind {
  IconData get icon => switch (this) {
    VendorKind.temple => Icons.temple_buddhist_outlined,
    VendorKind.coffin => Icons.airport_shuttle_outlined,
    VendorKind.flower => Icons.local_florist_outlined,
    VendorKind.food => Icons.restaurant_outlined,
  };
}

class _PrefsSummary extends ConsumerWidget {
  const _PrefsSummary({required this.prefs, required this.onEdit});

  final FuneralPreferences prefs;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final hospital = ref
        .watch(hospitalsProvider)
        .value
        ?.where((h) => h.id == prefs.hospitalId)
        .firstOrNull;
    return SectionCard(
      key: const Key('funeral-prefs'),
      title: tr.funeralPrefsTitle,
      icon: Icons.tune,
      color: AppColors.accentSoft,
      trailing: TextButton(
        key: const Key('prefs-edit'),
        onPressed: onEdit,
        child: Text(tr.prefsEdit),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeyValueRow(tr.prefReligion, religionLabel(tr, prefs.religion)),
          KeyValueRow(tr.prefTheme, themeLabel(tr, prefs.theme)),
          if (prefs.song?.isNotEmpty ?? false)
            KeyValueRow(tr.prefSong, prefs.song),
          KeyValueRow(tr.prefFood, foodLabel(tr, prefs.food)),
          if (hospital != null) KeyValueRow(tr.prefHospital, hospital.name),
          KeyValueRow(tr.prefBudget, budgetLabel(tr, prefs.budget)),
        ],
      ),
    );
  }
}

class _PackageCard extends ConsumerWidget {
  const _PackageCard({required this.query, required this.onUse});

  final String query;
  final ValueChanged<Map<VendorKind, String>> onUse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pkg = ref.watch(packageProvider(query)).value;
    final vendors = ref.watch(vendorsProvider(query)).value;
    if (pkg == null || vendors == null) return const SizedBox.shrink();
    final byId = {for (final v in vendors) v.id: v};
    final total = pkg.values.fold<double>(
      0,
      (s, id) => s + (byId[id]?.price ?? 0),
    );
    return SectionCard(
      key: const Key('budget-package'),
      title: fmtBaht(total),
      icon: Icons.savings_outlined,
      color: AppColors.peachSoft,
      subtitle: tr.packageBody(fmtBaht(total)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrderLines(
            picks: {for (final e in pkg.entries) e.key: ?byId[e.value]},
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                key: const Key('package-use'),
                onPressed: () => onUse(pkg),
                child: Text(tr.packageUse),
              ),
              TextButton(
                key: const Key('package-skip'),
                onPressed: () => StepFlow.of(context)?.next(),
                child: Text(tr.packageSkip),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// How the patient wants the farewell. Faith defaults to what they told
/// Mitr in the conversation.
class PreferencesForm extends ConsumerStatefulWidget {
  const PreferencesForm({super.key, this.initial, required this.onSave});

  final FuneralPreferences? initial;
  final Future<void> Function(FuneralPreferences) onSave;

  @override
  ConsumerState<PreferencesForm> createState() => _PreferencesFormState();
}

class _PreferencesFormState extends ConsumerState<PreferencesForm> {
  late FuneralPreferences _p = widget.initial ?? _fromPlan();
  late final _song = TextEditingController(text: _p.song);
  bool _busy = false;

  FuneralPreferences _fromPlan() {
    final religion = ref
        .read(planProvider)
        .value
        ?.answers
        .where((a) => a.questionId == 'religion')
        .firstOrNull
        ?.optionIds
        .firstOrNull;
    return FuneralPreferences(
      religion: religion ?? 'buddhist',
      food: religion == 'muslim' ? 'halal' : 'thai',
    );
  }

  @override
  void dispose() {
    _song.dispose();
    super.dispose();
  }

  FuneralPreferences _with({
    String? religion,
    String? theme,
    String? food,
    String? flowers,
    String? coffin,
    String? hospitalId,
    String? budget,
  }) => FuneralPreferences(
    religion: religion ?? _p.religion,
    theme: theme ?? _p.theme,
    song: _song.text.trim().isEmpty ? null : _song.text.trim(),
    food: food ?? _p.food,
    flowers: flowers ?? _p.flowers,
    coffin: coffin ?? _p.coffin,
    hospitalId: hospitalId ?? _p.hospitalId,
    budget: budget ?? _p.budget,
  );

  FlowStep _pick(
    String title,
    String group,
    String current,
    List<(String, String)> options,
    FuneralPreferences Function(String) pick, {
    bool advance = true,
  }) => FlowStep(
    title: title,
    child: OptionList(
      keyPrefix: 'pref-$group',
      options: options,
      selected: current,
      advance: advance,
      onPick: (id) => setState(() => _p = pick(id)),
    ),
  );

  Future<void> _finish(List<Hospital> hospitals) async {
    setState(() => _busy = true);
    await widget.onSave(
      _with(hospitalId: _p.hospitalId ?? hospitals.firstOrNull?.id),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final hospitals = ref.watch(hospitalsProvider).value ?? const [];
    return StepFlow(
      key: const Key('prefs-form'),
      busy: _busy,
      finishKey: const Key('prefs-save'),
      finishLabel: tr.prefsSave,
      onFinish: () => _finish(hospitals),
      steps: [
        _pick(
          tr.prefReligion,
          'religion',
          _p.religion,
          [
            for (final r in [
              'buddhist',
              'christian',
              'muslim',
              'other',
              'none',
            ])
              (r, religionLabel(tr, r)),
          ],
          (v) => _with(religion: v, food: v == 'muslim' ? 'halal' : null),
        ),
        _pick(tr.prefTheme, 'theme', _p.theme, [
          for (final x in ['traditional', 'simple', 'celebration'])
            (x, themeLabel(tr, x)),
        ], (v) => _with(theme: v)),
        FlowStep(
          title: tr.prefSong,
          subtitle: tr.optionalStep,
          child: TextField(
            key: const Key('pref-song'),
            controller: _song,
            decoration: InputDecoration(hintText: tr.prefSongHint),
          ),
        ),
        _pick(tr.prefFood, 'food', _p.food, [
          for (final x in ['thai', 'halal', 'vegetarian'])
            (x, foodLabel(tr, x)),
        ], (v) => _with(food: v)),
        _pick(tr.prefFlowers, 'flowers', _p.flowers, [
          ('white', tr.flowersWhite),
          ('colourful', tr.flowersColourful),
        ], (v) => _with(flowers: v)),
        _pick(tr.prefCoffin, 'coffin', _p.coffin, [
          ('simple', tr.coffinSimple),
          ('carved', tr.coffinCarved),
        ], (v) => _with(coffin: v)),
        if (hospitals.isNotEmpty)
          _pick(
            tr.prefHospital,
            'hospital',
            _p.hospitalId ?? hospitals.first.id,
            [for (final h in hospitals) (h.id, h.name)],
            (v) => _with(hospitalId: v),
          ),
        FlowStep(
          title: tr.prefBudget,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OptionList(
                keyPrefix: 'pref-budget',
                advance: false,
                options: [
                  for (final x in ['low', 'standard', 'premium'])
                    (x, budgetLabel(tr, x)),
                ],
                selected: _p.budget,
                onPick: (v) => setState(() => _p = _with(budget: v)),
              ),
              if (_p.budget == 'low') ...[
                const SizedBox(height: 6),
                InfoBanner(tr.prefBudgetLowNote, icon: Icons.savings_outlined),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
