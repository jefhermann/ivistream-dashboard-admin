import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/router/app_router.gr.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/content_form.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class AddContentScreen extends ConsumerWidget {
  const AddContentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Garde le contrôleur en vie et affiche ses erreurs.
    ref.listen(contentsControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) context.showError(error.toLocalizedMessage(context));
    });
    return PageBody(
      maxWidth: 1100,
      children: [
        PageHeader(
          title: l10n.contentsAddTitle,
          subtitle: l10n.contentsAddSubtitle,
          leading: IconButton(
            tooltip: l10n.contentsBack,
            icon: const Icon(LucideIcons.arrowLeft),
            onPressed: () => context.router.maybePop(),
          ),
        ),
        ContentForm(
          onCancel: () => context.router.maybePop(),
          onSubmit: (body) async {
            final created = await ref.read(contentsControllerProvider.notifier).create(body);
            if (!context.mounted) return false;
            if (ref.read(contentsControllerProvider).hasError) return false;
            context.showSuccess(l10n.contentsCreated);
            final id = created?.id;
            if (id != null && id.isNotEmpty) {
              await context.router.replace(ContentDetailRoute(contentId: id));
            } else {
              await context.router.maybePop();
            }
            return true;
          },
        ),
      ],
    );
  }
}
