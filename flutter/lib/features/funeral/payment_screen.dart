import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../payment/payment_panel.dart';
import 'funeral_screen.dart';

/// Pays the funeral order, then shows the receipt.
class PaymentScreen extends ConsumerWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return PageScaffold(
      title: payStepTitle(ref, tr),
      children: [
        AsyncBody(
          value: ref.watch(orderProvider),
          builder: (order) {
            if (order.isConfirmed) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PaidOrderCard(order: order),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton(
                      key: const Key('pay-done'),
                      onPressed: () => context.go('/home'),
                      child: Text(tr.backToStart),
                    ),
                  ),
                ],
              );
            }
            if (!order.isComplete) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EmptyState(tr.funeralPickAll, icon: Icons.checklist),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton(
                      key: const Key('pay-pick'),
                      onPressed: () => context.go('/plan/funeral'),
                      child: Text(tr.funeralPickNow),
                    ),
                  ),
                ],
              );
            }
            return PaymentPanel(
              summaryTitle: tr.funeralSummary,
              summary: OrderLines(picks: order.vendors),
              amount: order.total,
              start: (r, m) => r.funeral.startPayment(m),
              isPaid: (r, ref) async =>
                  (await r.funeral.refreshPayment(ref)).isPaid,
              confirm: (r) => r.funeral.confirmOrder(),
            );
          },
        ),
      ],
    );
  }
}
