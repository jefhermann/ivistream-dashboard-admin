import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/shared/extensions/extensions.dart';

/// Barre de pagination : total, page courante, précédent/suivant.
class PaginationBar extends StatelessWidget {
  const PaginationBar({super.key, required this.pagination, required this.onPageChanged});

  final Pagination pagination;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final totalPages = pagination.totalPages < 1 ? 1 : pagination.totalPages;
    final page = pagination.page.clamp(1, totalPages);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Expanded(child: Text(context.l10n.commonTotalItems(pagination.total), style: context.textTheme.bodySmall)),
          Text(context.l10n.commonPageOf(page, totalPages), style: context.textTheme.bodySmall),
          const SizedBox(width: 8),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: page > 1 ? () => onPageChanged(page - 1) : null,
            icon: const Icon(LucideIcons.chevronLeft, size: 18),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: page < totalPages ? () => onPageChanged(page + 1) : null,
            icon: const Icon(LucideIcons.chevronRight, size: 18),
          ),
        ],
      ),
    );
  }
}
