import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/shared/extensions/extensions.dart';
import 'package:ivistream_dashboard_admin/src/shared/widgets/feedback/status_tone.dart';

/// Demande une confirmation. Renvoie `true` si l'utilisateur confirme.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
  IconData? icon,
}) async {
  final tone = destructive ? StatusTone.danger : StatusTone.primary;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: tone.color.withValues(alpha: .1), shape: BoxShape.circle),
        child: Icon(icon ?? tone.icon, color: tone.color),
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: ctx.textTheme.bodyMedium?.copyWith(color: ctx.colors.onSurfaceVariant),
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(cancelLabel ?? ctx.l10n.commonCancel),
        ),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: ctx.colors.error) : null,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel ?? ctx.l10n.commonConfirm),
        ),
      ],
    ),
  );
  return result ?? false;
}
