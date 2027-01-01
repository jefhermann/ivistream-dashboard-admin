import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Lien à transmettre soi-même quand l'email d'invitation n'est pas parti.
/// L'API ne le renvoie qu'une fois.
class InviteLinkDialog extends StatelessWidget {
  const InviteLinkDialog({super.key, required this.email, required this.url});

  final String email;
  final String url;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormDialog(
      title: l10n.producersInviteLinkTitle,
      icon: LucideIcons.mailWarning,
      maxWidth: 480,
      actions: [
        AppButton.secondary(label: l10n.commonClose, onPressed: () => Navigator.of(context).pop()),
        AppButton(
          label: l10n.producersInviteLinkCopy,
          icon: LucideIcons.copy,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: url));
            if (context.mounted) context.showSuccess(l10n.producersInviteLinkCopied);
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.producersInviteLinkMessage(email), style: context.textTheme.bodyMedium),
          const SizedBox(height: 16),
          SelectableText(url, style: context.textTheme.bodySmall),
        ],
      ),
    );
  }
}
