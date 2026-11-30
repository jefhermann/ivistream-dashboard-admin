import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:ivistream_dashboard_admin/src/shared/extensions/extensions.dart';
import 'package:ivistream_dashboard_admin/src/shared/widgets/inputs/app_text_field.dart';

/// Champ mot de passe avec bascule afficher/masquer.
class PasswordField extends HookWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.label,
    this.validator,
    this.onSubmitted,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
  });

  final TextEditingController controller;
  final String? label;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final obscure = useState(true);
    return AppTextField(
      controller: controller,
      label: label,
      validator: validator,
      onSubmitted: onSubmitted,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      obscureText: obscure.value,
      prefixIcon: LucideIcons.lockKeyhole,
      suffix: IconButton(
        tooltip: obscure.value ? context.l10n.authShowPassword : context.l10n.authHidePassword,
        icon: Icon(obscure.value ? LucideIcons.eyeOff : LucideIcons.eye, size: 18),
        onPressed: () => obscure.value = !obscure.value,
      ),
    );
  }
}
