import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// Label above the input, error below (Material's own error slot).
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.hint,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final String? hint;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        autofillHints: autofillHints,
        textCapitalization: textCapitalization,
        decoration: InputDecoration(hintText: hint),
      ),
    ],
  );
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(widget.label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 6),
      TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        obscureText: _hidden,
        autofillHints: const [AutofillHints.password],
        decoration: InputDecoration(
          suffixIcon: IconButton(
            tooltip: _hidden
                ? context.l10n.showPassword
                : context.l10n.hidePassword,
            onPressed: () => setState(() => _hidden = !_hidden),
            icon: Icon(
              _hidden
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
        ),
      ),
    ],
  );
}

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

FormFieldValidator<String> emailValidator(AppLocalizations tr) =>
    (v) => _email.hasMatch(v?.trim() ?? '') ? null : tr.errEmail;

FormFieldValidator<String> requiredValidator(AppLocalizations tr) =>
    (v) => (v?.trim().isEmpty ?? true) ? tr.errRequired : null;

FormFieldValidator<String> newPasswordValidator(AppLocalizations tr) =>
    (v) => (v?.length ?? 0) < 8 ? tr.errPasswordShort : null;

FormFieldValidator<String> confirmValidator(
  AppLocalizations tr,
  TextEditingController password,
) =>
    (v) => v == password.text ? null : tr.errPasswordMismatch;

/// A 6-digit code from an email.
FormFieldValidator<String> codeValidator(AppLocalizations tr) =>
    (v) => RegExp(r'^\d{6}$').hasMatch(v?.trim() ?? '') ? null : tr.errCode;
