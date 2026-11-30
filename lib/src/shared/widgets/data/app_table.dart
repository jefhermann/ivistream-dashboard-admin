import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/shared/extensions/extensions.dart';
import 'package:ivistream_dashboard_admin/src/shared/widgets/data/pagination_bar.dart';
import 'package:ivistream_dashboard_admin/src/shared/widgets/feedback/feedback.dart';

/// Définition d'une colonne de [AppTable].
class TableColumnDef<T> {
  const TableColumnDef({required this.label, required this.cell, this.flex = 1, this.alignment = Alignment.centerLeft});

  final String label;
  final int flex;
  final Alignment alignment;
  final Widget Function(T item) cell;
}

/// Tableau de données générique : en-tête, lignes cliquables, colonne
/// d'actions, pagination, état vide et overlay de rechargement.
class AppTable<T> extends StatelessWidget {
  const AppTable({
    super.key,
    required this.columns,
    required this.items,
    this.pagination,
    this.onPageChanged,
    this.actionBuilder,
    this.onRowTap,
    this.minWidth = 820,
    this.actionWidth = 120,
    this.isRefreshing = false,
    this.emptyMessage,
    this.toolbar,
  });

  final List<TableColumnDef<T>> columns;
  final List<T> items;
  final Pagination? pagination;
  final ValueChanged<int>? onPageChanged;
  final Widget Function(T item)? actionBuilder;
  final ValueChanged<T>? onRowTap;

  /// Largeur sous laquelle le tableau défile horizontalement.
  final double minWidth;
  final double actionWidth;

  /// Affiche une barre de progression fine pendant un rechargement.
  final bool isRefreshing;
  final String? emptyMessage;

  /// Zone au-dessus des colonnes (recherche, filtres).
  final Widget? toolbar;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (toolbar != null) Padding(padding: const EdgeInsets.all(16), child: toolbar),
          SizedBox(height: 2, child: isRefreshing ? const LinearProgressIndicator(minHeight: 2) : null),
          LayoutBuilder(
            builder: (context, constraints) {
              final scroll = constraints.maxWidth < minWidth;
              final table = SizedBox(
                width: scroll ? minWidth : constraints.maxWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _header(context),
                    if (items.isEmpty)
                      EmptyView(message: emptyMessage ?? context.l10n.commonNoData, compact: true)
                    else
                      for (var i = 0; i < items.length; i++) _row(context, items[i], i),
                  ],
                ),
              );
              return scroll ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: table) : table;
            },
          ),
          if (pagination != null && onPageChanged != null) ...[
            Divider(color: scheme.outline),
            PaginationBar(pagination: pagination!, onPageChanged: onPageChanged!),
          ],
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final style = context.textTheme.labelMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
      fontWeight: FontWeight.w600,
      letterSpacing: .3,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: context.colors.outline),
          bottom: BorderSide(color: context.colors.outline),
        ),
      ),
      child: Row(
        children: [
          for (final col in columns)
            Expanded(
              flex: col.flex,
              child: Align(
                alignment: col.alignment,
                child: Text(col.label.toUpperCase(), style: style),
              ),
            ),
          if (actionBuilder != null)
            SizedBox(
              width: actionWidth,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(context.l10n.commonActions.toUpperCase(), style: style),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, T item, int index) {
    return InkWell(
      onTap: onRowTap == null ? null : () => onRowTap!(item),
      hoverColor: context.colors.primary.withValues(alpha: .04),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          border: index == 0 ? null : Border(top: BorderSide(color: context.colors.outline.withValues(alpha: .7))),
        ),
        child: Row(
          children: [
            for (final col in columns)
              Expanded(
                flex: col.flex,
                child: Align(alignment: col.alignment, child: col.cell(item)),
              ),
            if (actionBuilder != null)
              SizedBox(
                width: actionWidth,
                child: Align(alignment: Alignment.centerRight, child: actionBuilder!(item)),
              ),
          ],
        ),
      ),
    );
  }
}
