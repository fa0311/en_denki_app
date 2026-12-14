import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/util/format.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// グラフに出す値。
enum BillMetric {
  cost('料金', '円'),
  usage('使用量', 'kWh');

  new(this.label, this.unit);

  final String label;
  final String unit;

  double valueOf(MonthlyBill bill) => switch (this) {
    cost => bill.total,
    usage => bill.usageKwh ?? 0,
  };

  String format(double value) => switch (this) {
    cost => formatYen(value),
    usage => formatKwh(value),
  };
}

/// 月ごとの料金・使用量の棒グラフ。
class BillBarChart extends StatelessWidget {
  const new({required this.bills, required this.metric, super.key});

  /// 古い月から順に並べた明細。
  final List<MonthlyBill> bills;
  final BillMetric metric;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final values = bills.map(metric.valueOf).toList();
    final maxValue = math.max(values.maxOrNull ?? 0, 1).toDouble();
    final labelStyle = theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant);
    // 月数が多いときはラベルを間引く。
    final labelEvery = (bills.length / 8).ceil();

    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = (constraints.maxWidth / math.max(bills.length, 1) * 0.5).clamp(6, 32).toDouble();
        return BarChart(
          BarChartData(
            minY: 0,
            maxY: maxValue * 1.15,
            alignment: BarChartAlignment.spaceAround,
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: maxValue * 1.15 / 4,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: scheme.outlineVariant.withValues(alpha: 0.5), strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              leftTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    final fromEnd = bills.length - 1 - index;
                    if (index < 0 || fromEnd < 0 || fromEnd % labelEvery != 0) return const SizedBox.shrink();
                    return SideTitleWidget(
                      meta: meta,
                      child: Text('${bills[index].month}月', style: labelStyle),
                    );
                  },
                ),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => scheme.inverseSurface,
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final bill = bills[group.x];
                  return BarTooltipItem(
                    '${bill.year}年${bill.month}月\n',
                    theme.textTheme.labelSmall!.copyWith(color: scheme.onInverseSurface),
                    children: [
                      TextSpan(
                        text: '${metric.format(rod.toY)} ${metric.unit}',
                        style: theme.textTheme.labelLarge!.copyWith(
                          color: scheme.onInverseSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            barGroups: [
              for (final (index, value) in values.indexed)
                BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: value,
                      width: barWidth,
                      // 最新月を強調する。
                      color: index == values.length - 1 ? scheme.primary : scheme.primary.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(barWidth / 3)),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
