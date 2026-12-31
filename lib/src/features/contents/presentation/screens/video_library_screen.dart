import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Vidéothèque : vidéos prêtes et assets du compte Mux à importer.
@RoutePage()
class VideoLibraryScreen extends ConsumerWidget {
  const VideoLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    ref.listen(contentsControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) context.showError(error.toLocalizedMessage(context));
    });

    return PageBody(
      onRefresh: () async => ref
        ..invalidate(videoLibraryProvider)
        ..invalidate(muxAssetsProvider),
      children: [
        PageHeader(title: l10n.navVideoLibrary, subtitle: l10n.contentsLibrarySubtitle),
        const AppCard(child: ExistingVideoBrowser()),
      ],
    );
  }
}
