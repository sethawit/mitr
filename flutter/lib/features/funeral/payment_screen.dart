import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/funeral.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'funeral_screen.dart';

/// Pays the funeral order through 2C2P: card on 2C2P's hosted page (the app
/// never handles card numbers) or a PromptPay QR.
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  PaymentMethod _method = PaymentMethod.promptPay;
  PaymentSession? _session;
  bool _busy = false;

  Future<void> _start() async {
    setState(() => _busy = true);
    final s = await runMutation(
      context,
      ref,
      (r) => r.funeral.startPayment(_method),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _session = s;
    });
    final url = s?.webPaymentUrl;
    if (url != null) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _check() async {
    final s = _session!;
    setState(() => _busy = true);
    final order = await runMutation(
      context,
      ref,
      (r) => r.funeral.refreshPayment(s.ref),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (order != null && !order.isPaid) {
      showMessage(ScaffoldMessenger.of(context), context.l10n.payNotYet);
    }
  }

  Future<void> _simulate() async {
    final s = _session!;
    setState(() => _busy = true);
    await runMutation(
      context,
      ref,
      (r) => r.demo.simulatePaid(s.ref),
      success: context.l10n.paySuccess,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return DemoScaffold(
      title: tr.payTitle,
      children: [
        AsyncBody(
          value: ref.watch(orderProvider),
          builder: (order) {
            if (order.isPaid) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PaidOrderCard(order: order),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton(
                      key: const Key('pay-done'),
                      onPressed: () => context.go('/plan'),
                      child: Text(tr.backToPlan),
                    ),
                  ),
                ],
              );
            }
            if (!order.isComplete) {
              return EmptyState(tr.funeralPickAll, icon: Icons.checklist);
            }
            return _session == null ? _choose(order) : _pending(_session!);
          },
        ),
      ],
    );
  }

  Widget _choose(FuneralOrder order) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    Widget option(PaymentMethod m, IconData icon, String body) =>
        RadioListTile<PaymentMethod>(
          key: Key('pay-${m.code}'),
          value: m,
          contentPadding: EdgeInsets.zero,
          secondary: Icon(icon),
          title: Text(m.label(tr)),
          subtitle: Text(body),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          title: tr.funeralSummary,
          icon: Icons.receipt_long_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OrderLines(picks: order.vendors),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(child: Text(tr.total, style: t.titleMedium)),
                  Text(
                    fmtBaht(order.total),
                    style: monoStyle(size: 18, weight: 500),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: tr.payMethod,
          icon: Icons.payment,
          subtitle: tr.payVia2c2p,
          child: RadioGroup<PaymentMethod>(
            groupValue: _method,
            onChanged: (m) => setState(() => _method = m ?? _method),
            child: Column(
              children: [
                option(
                  PaymentMethod.promptPay,
                  Icons.qr_code_2,
                  tr.payPromptPayBody,
                ),
                option(PaymentMethod.card, Icons.credit_card, tr.payCardBody),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const Key('pay-start'),
            onPressed: _busy ? null : _start,
            icon: const Icon(Icons.lock_outline),
            label: Text(tr.payAmount(fmtBaht(order.total))),
          ),
        ),
      ],
    );
  }

  Widget _pending(PaymentSession s) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final mock = ref.watch(apiModeProvider) == ApiMode.mock;
    final promptPay = s.method == PaymentMethod.promptPay;
    return SectionCard(
      key: const Key('pay-pending'),
      title: promptPay ? tr.payScanTitle : tr.payCardTitle,
      icon: promptPay ? Icons.qr_code_2 : Icons.credit_card,
      subtitle: promptPay ? tr.payScanBody : tr.payCardPending,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (promptPay)
            Center(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: s.qrImageUrl != null
                    ? Image.network(s.qrImageUrl!, fit: BoxFit.contain)
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.qr_code_2,
                            size: 96,
                            color: AppColors.inkFaint,
                          ),
                          Text(tr.payQrDemo, style: t.bodySmall),
                        ],
                      ),
              ),
            ),
          const SizedBox(height: 12),
          KeyValueRow(tr.total, fmtBaht(s.amount), mono: true),
          KeyValueRow(tr.paymentRef, s.ref, mono: true),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: const Key('pay-check'),
                onPressed: _busy ? null : _check,
                icon: const Icon(Icons.refresh),
                label: Text(tr.payCheck),
              ),
              if (s.webPaymentUrl case final url?)
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text(tr.payReopen),
                ),
              TextButton(
                onPressed: _busy ? null : () => setState(() => _session = null),
                child: Text(tr.payOtherMethod),
              ),
            ],
          ),
          if (mock) ...[
            const SizedBox(height: 14),
            InfoBanner(
              tr.payDemoNote,
              icon: Icons.science_outlined,
              color: AppColors.demo,
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                key: const Key('pay-simulate'),
                onPressed: _busy ? null : _simulate,
                child: Text(tr.paySimulate),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
