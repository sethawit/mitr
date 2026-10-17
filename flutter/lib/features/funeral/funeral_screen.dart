import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/funeral.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// Pick an area, then one temple, coffin & body care, flowers and food,
/// nearest first. Shows the total and goes on to payment.
class FuneralScreen extends ConsumerWidget {
  const FuneralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return DemoScaffold(
      title: tr.funeralTitle,
      children: [
        AsyncBody(
          value: ref.watch(orderProvider),
          builder: (order) => order.isPaid
              ? PaidOrderCard(order: order)
              : AsyncBody(
                  value: ref.watch(areasProvider),
                  builder: (areas) => _Picker(order: order, areas: areas),
                ),
        ),
      ],
    );
  }
}

class _Picker extends ConsumerStatefulWidget {
  const _Picker({required this.order, required this.areas});

  final FuneralOrder order;
  final List<ServiceArea> areas;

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

  Future<bool> _save() async {
    if (!_dirty) return true;
    setState(() => _busy = true);
    final saved = await runMutation(
      context,
      ref,
      (r) => r.funeral.saveOrder(_areaId, _picks),
      success: context.l10n.funeralSaved,
    );
    if (mounted) setState(() => _busy = false);
    return saved != null;
  }

  Future<void> _pay() async {
    final router = GoRouter.of(context);
    if (await _save()) router.go('/plan/funeral/pay');
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final vendors = ref.watch(vendorsProvider(_areaId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr.funeralIntro, style: t.bodyMedium),
        const SizedBox(height: 14),
        Text(tr.funeralArea, style: t.labelLarge),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: const Key('funeral-area'),
          initialValue: _areaId,
          isExpanded: true,
          items: [
            for (final a in widget.areas)
              DropdownMenuItem(value: a.id, child: Text(a.name)),
          ],
          onChanged: (v) => setState(() => _areaId = v ?? _areaId),
        ),
        const SizedBox(height: 12),
        InfoBanner(
          tr.funeralReplaceNote('${Vendor.nearKm.round()}'),
          icon: Icons.swap_horiz,
          color: AppColors.demo,
        ),
        const SizedBox(height: 14),
        AsyncBody(
          value: vendors,
          builder: (list) {
            final byId = {for (final v in list) v.id: v};
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final kind in VendorKind.values) ...[
                  SectionCard(
                    key: Key('kind-${kind.name}'),
                    title: kind.label(tr),
                    icon: kind.icon,
                    subtitle: tr.nearestFirst,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final v in list.where((v) => v.kind == kind))
                          _VendorTile(
                            vendor: v,
                            selected: _picks[kind] == v.id,
                            onTap: () => setState(() => _picks[kind] = v.id),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                _Summary(
                  picks: {
                    for (final e in _picks.entries) e.key: ?byId[e.value],
                  },
                  busy: _busy,
                  dirty: _dirty,
                  onSave: _save,
                  onPay: _pay,
                ),
              ],
            );
          },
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
  });

  final Vendor vendor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Pressable(
        key: Key('vendor-${vendor.id}'),
        borderRadius: 14,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected ? AppColors.accentSoft : AppColors.surface,
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColors.accent : AppColors.inkFaint,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vendor.name, style: t.titleSmall),
                    if (vendor.detail != null)
                      Text(vendor.detail!, style: t.bodySmall),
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
                        if (!vendor.isNear)
                          StatusChip(tr.mayBeReplaced, color: AppColors.demo),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                fmtBaht(vendor.price),
                style: monoStyle(size: 14, weight: 500),
              ),
            ],
          ),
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
                label: Text(tr.funeralGoPay),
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
      title: tr.funeralPaidTitle,
      icon: Icons.verified_outlined,
      color: AppColors.accentSoft,
      subtitle: tr.funeralPaidBody(
        fmtDateTime(order.paidAt),
        order.paymentMethod?.label(tr) ?? '—',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrderLines(picks: order.vendors),
          const Divider(height: 24),
          KeyValueRow(tr.total, fmtBaht(order.total), mono: true),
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
