import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/presentation/widgets/revenue_labels.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Barres empilées : revenus bruts mensuels par source.
class MonthlyRevenueChart extends StatelessWidget {
  const MonthlyRevenueChart({super.key, required this.monthly, required this.currency});

  final List<MonthlyRevenueModel> monthly;
  final String currency;

  double _value(MonthlyRevenueModel m, String source) => switch (source) {
    'subscription' => m.subscription,
    'rental' => m.rental,
    _ => m.advertising,
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final maxY = monthly.fold<double>(0, (acc, m) => math.max(acc, m.subscription + m.rental + m.advertising));
    final top = maxY <= 0 ? 1.0 : maxY * 1.15;
    final labelStyle = context.textTheme.labelSmall?.copyWith(color: palette.textMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 260,
          child: BarChart(
            BarChartData(
              maxY: top,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: top / 4,
                getDrawingHorizontalLine: (_) => FlLine(color: palette.border, strokeWidth: 1, dashArray: [4, 4]),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    interval: top / 4,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(AmountUtil.compact(value), style: labelStyle),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final i = value.toInt();
                      if (i < 0 || i >= monthly.length) return const SizedBox.shrink();
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(_shortMonth(monthly[i].month), style: labelStyle),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => context.isDark ? const Color(0xFF334155) : const Color(0xFF0F172A),
                  getTooltipItem: (group, _, rod, _) {
                    final m = monthly[group.x];
                    return BarTooltipItem(
                      '${m.month}\n',
                      const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                      children: [
                        for (final s in revenueSources)
                          TextSpan(
                            text: '${l10n.revenueSource(s)} : ${AmountUtil.money(_value(m, s), currency)}\n',
                            style: TextStyle(color: revenueSourceColor(s), fontSize: 11),
                          ),
                      ],
                    );
                  },
                ),
              ),
              barGroups: [for (var i = 0; i < monthly.length; i++) _group(i, monthly[i])],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _Legend(items: {for (final s in revenueSources) l10n.revenueSource(s): revenueSourceColor(s)}),
      ],
    );
  }

  BarChartGroupData _group(int x, MonthlyRevenueModel m) {
    var from = 0.0;
    final stacks = <BarChartRodStackItem>[];
    for (final s in revenueSources) {
      final v = _value(m, s);
      stacks.add(BarChartRodStackItem(from, from + v, revenueSourceColor(s)));
      from += v;
    }
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: from,
          width: monthly.length > 8 ? 14 : 22,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          rodStackItems: stacks,
          color: Colors.transparent,
        ),
      ],
    );
  }

  /// `2025-03` → `03/25`.
  String _shortMonth(String month) {
    final parts = month.split('-');
    if (parts.length < 2) return month;
    final year = parts[0].length == 4 ? parts[0].substring(2) : parts[0];
    return '${parts[1]}/$year';
  }
}

/// Anneau : part de chaque source dans le CA brut.
class RevenueSourceDonut extends StatelessWidget {
  const RevenueSourceDonut({super.key, required this.bySource, required this.currency});

  final Map<String, RevenueSourceModel> bySource;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = [
      for (final s in {...revenueSources, ...bySource.keys})
        if ((bySource[s]?.gross ?? 0) > 0) MapEntry(s, bySource[s]!.gross),
    ];
    final total = entries.fold<double>(0, (acc, e) => acc + e.value);
    if (total <= 0) return EmptyView(message: l10n.revenuesNoData, compact: true);

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 62,
                  sections: [
                    for (final e in entries)
                      PieChartSectionData(
                        value: e.value,
                        color: revenueSourceColor(e.key),
                        radius: 26,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AmountUtil.compact(total), style: context.textTheme.titleLarge),
                  Text(currency, style: context.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: revenueSourceColor(e.key), borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.revenueSource(e.key), style: context.textTheme.bodyMedium)),
                Text(AmountUtil.percent(e.value / total * 100), style: context.textTheme.bodySmall),
                const SizedBox(width: 12),
                Text(
                  AmountUtil.money(e.value, currency),
                  style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.items});

  final Map<String, Color> items;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 8,
    children: [
      for (final e in items.entries)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: e.value, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(width: 6),
            Text(e.key, style: context.textTheme.bodySmall),
          ],
        ),
    ],
  );
}
