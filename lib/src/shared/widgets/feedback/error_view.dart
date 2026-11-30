import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:ivistream_dashboard_admin/src/shared/extensions/extensions.dart';
import 'package:ivistream_dashboard_admin/src/shared/widgets/feedback/status_tone.dart';

/// Affiche une erreur d'`AsyncValue` traduite, avec bouton « Réessayer ».
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry, this.compact = false});

  final Object error;
  final VoidCallback? onRetry;

  /// Variante bandeau (dans une carte) plutôt que plein écran.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final message = error.toLocalizedMessage(context);
    const color = StatusTone.danger;

    if (compact) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.color.withValues(alpha: .25)),
        ),
        child: Row(
          children: [
            Icon(color.icon, color: color.color, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: TextStyle(color: color.color, fontSize: 13)),
            ),
            if (onRetry != null) TextButton(onPressed: onRetry, child: Text(context.l10n.commonRetry)),
          ],
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: color.color.withValues(alpha: .1), shape: BoxShape.circle),
                child: Icon(LucideIcons.cloudAlert, color: color.color, size: 28),
              ),
              const SizedBox(height: 16),
              Text(context.l10n.errorTitle, style: context.textTheme.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(LucideIcons.refreshCw, size: 16),
                  label: Text(context.l10n.commonRetry),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
