import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/content_form.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class EditContentScreen extends ConsumerWidget {
  const EditContentScreen({@PathParam('contentId') required this.contentId, super.key});

  final String contentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final content = ref.watch(contentDetailsProvider(contentId));
    ref.listen(contentsControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) context.showError(error.toLocalizedMessage(context));
    });

    return PageBody(
      maxWidth: 1100,
      children: [
        PageHeader(
          title: l10n.contentsEditTitle,
          subtitle: content.value?.title,
          leading: IconButton(
            tooltip: l10n.contentsBack,
            icon: const Icon(LucideIcons.arrowLeft),
            onPressed: () => context.router.maybePop(),
          ),
        ),
        switch (content) {
          AsyncValue(:final value?) => ContentForm(
            // Nouvelle clé si le contenu change : les champs sont ré-initialisés.
            key: ValueKey(value.id),
            initial: value,
            onCancel: () => context.router.maybePop(),
            onSubmit: (body) async {
              final ok = await ref.read(contentsControllerProvider.notifier).updateContent(contentId, body);
              if (!context.mounted) return ok;
              if (ok) {
                context.showSuccess(l10n.commonSaved);
                await context.router.maybePop();
              }
              return ok;
            },
          ),
          AsyncValue(:final error?) => ErrorView(
            error: error,
            onRetry: () => ref.invalidate(contentDetailsProvider(contentId)),
          ),
          _ => const LoadingView(),
        },
      ],
    );
  }
}
