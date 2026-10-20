import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/repositories.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'auth_fields.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final tr = context.l10n;
    // The router leaves this screen as soon as the session is set, so the
    // plan save below runs on the container, not this widget.
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = await ref
          .read(reposProvider)
          .auth
          .signIn(_email.text, _password.text);
      ref.read(sessionProvider.notifier).signIn(session);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = authErrorText(tr, e.code));
    } catch (e) {
      if (mounted) setState(() => _error = tr.saveFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return PageScaffold(
      title: tr.signInTitle,
      showLanguage: true,
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledField(
                  key: const Key('si-email'),
                  label: tr.fieldEmail,
                  controller: _email,
                  validator: emailValidator(tr),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                ),
                const SizedBox(height: 14),
                PasswordField(
                  key: const Key('si-password'),
                  label: tr.fieldPassword,
                  controller: _password,
                  validator: requiredValidator(tr),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    key: const Key('si-error'),
                    style: t.bodySmall?.copyWith(color: AppColors.danger),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      key: const Key('si-submit'),
                      onPressed: _busy ? null : _submit,
                      child: Text(tr.signIn),
                    ),
                    TextButton(
                      key: const Key('to-forgot'),
                      onPressed: () => context.go('/forgot'),
                      child: Text(tr.forgotPassword),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(tr.noAccount),
            TextButton(
              key: const Key('to-welcome'),
              onPressed: () => context.go('/welcome'),
              child: Text(tr.signUp),
            ),
          ],
        ),
      ],
    );
  }
}
