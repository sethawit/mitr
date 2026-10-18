import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/funeral.dart';
import '../../data/repositories/repositories.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// "Go to payment", or "Review and confirm" while payments are off.
String payStepLabel(WidgetRef ref, AppLocalizations tr) =>
    ref.watch(paymentsEnabledProvider).value ?? false
    ? tr.funeralGoPay
    : tr.reviewConfirm;

String payStepTitle(WidgetRef ref, AppLocalizations tr) =>
    ref.watch(paymentsEnabledProvider).value ?? false
    ? tr.payTitle
    : tr.confirmTitle;

/// Pays through 2C2P: card on 2C2P's hosted page (the app never handles card
/// numbers) or a PromptPay QR. While the server has payments off, it only
/// confirms and the team arranges payment by phone. Used for the funeral and
/// for therapy sessions; the screen around it shows the result.
class PaymentPanel extends ConsumerStatefulWidget {
  const PaymentPanel({
    super.key,
    required this.summaryTitle,
    required this.summary,
    required this.amount,
    required this.start,
    required this.isPaid,
    required this.confirm,
  });

  final String summaryTitle;
  final Widget summary;
  final double amount;
  final Future<PaymentSession> Function(AppRepositories r, PaymentMethod m)
  start;
  final Future<bool> Function(AppRepositories r, String ref) isPaid;
  final Future<void> Function(AppRepositories r) confirm;

  @override
  ConsumerState<PaymentPanel> createState() => _PaymentPanelState();
}

class _PaymentPanelState extends ConsumerState<PaymentPanel> {
  PaymentMethod _method = PaymentMethod.promptPay;
  PaymentSession? _session;
  bool _busy = false;

  Future<void> _start() async {
    setState(() => _busy = true);
    final s = await runMutation(context, ref, (r) => widget.start(r, _method));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _session = s;
    });
    final url = s?.webPaymentUrl;
    if (url != null) await ref.read(linkOpenerProvider)(Uri.parse(url));
  }

  Future<void> _check() async {
    final s = _session!;
    setState(() => _busy = true);
    final paid = await runMutation(
      context,
      ref,
      (r) => widget.isPaid(r, s.ref),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (paid == false) {
      showMessage(ScaffoldMessenger.of(context), context.l10n.payNotYet);
    }
  }

  Future<void> _confirm() async {
    setState(() => _busy = true);
    await runMutation(
      context,
      ref,
      widget.confirm,
      success: context.l10n.confirmDone,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => AsyncBody(
    value: ref.watch(paymentsEnabledProvider),
    builder: (enabled) => !enabled
        ? _confirmOnly()
        : _session == null
        ? _choose()
        : _pending(_session!),
  );

  Widget _summaryCard() {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return SectionCard(
      title: widget.summaryTitle,
      icon: Icons.receipt_long_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.summary,
          const Divider(height: 24),
          Row(
            children: [
              Expanded(child: Text(tr.total, style: t.titleMedium)),
              Text(
                fmtBaht(widget.amount),
                style: monoStyle(size: 18, weight: 500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _confirmOnly() {
    final tr = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _summaryCard(),
        const SizedBox(height: 14),
        InfoBanner(tr.confirmBody, icon: Icons.support_agent),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const Key('confirm-order'),
            onPressed: _busy ? null : _confirm,
            icon: const Icon(Icons.check),
            label: Text(tr.confirmButton),
          ),
        ),
      ],
    );
  }

  Widget _choose() {
    final tr = context.l10n;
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
        _summaryCard(),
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
            label: Text(tr.payAmount(fmtBaht(widget.amount))),
          ),
        ),
      ],
    );
  }

  Widget _pending(PaymentSession s) {
    final tr = context.l10n;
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
                    : const Icon(
                        Icons.qr_code_2,
                        size: 96,
                        color: AppColors.inkFaint,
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
                  onPressed: () => ref.read(linkOpenerProvider)(Uri.parse(url)),
                  child: Text(tr.payReopen),
                ),
              TextButton(
                onPressed: _busy ? null : () => setState(() => _session = null),
                child: Text(tr.payOtherMethod),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
