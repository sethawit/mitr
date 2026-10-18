import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/widgets/common.dart';
import '../../data/models/account.dart';
import '../../data/repositories/repositories.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'auth_fields.dart';

/// Email first, then the security question chosen at sign-up and a new
/// password.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _answer = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  SecurityQuestion? _question;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_email, _answer, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (!_form.currentState!.validate()) return;
    final tr = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = authErrorText(tr, e.code));
    } catch (e) {
      if (mounted) setState(() => _error = tr.saveFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _findQuestion() => _run(() async {
    final q = await ref.read(reposProvider).auth.securityQuestion(_email.text);
    setState(() => _question = q);
  });

  Future<void> _reset() => _run(() async {
    final tr = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    await ref
        .read(reposProvider)
        .auth
        .resetPassword(_email.text, _answer.text, _password.text);
    showMessage(messenger, tr.resetDone);
    router.go('/signin');
  });

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final q = _question;
    return PageScaffold(
      title: tr.titleForgot,
      showLanguage: true,
      children: [
        Text(tr.forgotTitle, style: t.headlineSmall),
        Text(
          q == null ? tr.forgotIntro : tr.forgotAnswerIntro,
          style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabeledField(
                key: const Key('fp-email'),
                label: tr.fieldEmail,
                controller: _email,
                validator: emailValidator(tr),
                keyboardType: TextInputType.emailAddress,
              ),
              if (q != null) ...[
                const SizedBox(height: 18),
                Text(
                  q.label(tr),
                  key: const Key('fp-question'),
                  style: t.titleSmall,
                ),
                const SizedBox(height: 6),
                LabeledField(
                  key: const Key('fp-answer'),
                  label: tr.fieldAnswer,
                  controller: _answer,
                  validator: requiredValidator(tr),
                ),
                const SizedBox(height: 14),
                PasswordField(
                  key: const Key('fp-password'),
                  label: tr.fieldNewPassword,
                  controller: _password,
                  validator: newPasswordValidator(tr),
                ),
                const SizedBox(height: 14),
                PasswordField(
                  key: const Key('fp-confirm'),
                  label: tr.fieldConfirmPassword,
                  controller: _confirm,
                  validator: confirmValidator(tr, _password),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  key: const Key('fp-error'),
                  style: t.bodySmall?.copyWith(color: AppColors.danger),
                ),
              ],
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    key: const Key('fp-submit'),
                    onPressed: _busy
                        ? null
                        : (q == null ? _findQuestion : _reset),
                    child: Text(q == null ? tr.next : tr.resetSubmit),
                  ),
                  TextButton(
                    onPressed: () => context.go('/signin'),
                    child: Text(tr.backToSignIn),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
