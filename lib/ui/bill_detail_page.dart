import 'dart:math' as math;

import 'package:en_denki/data/models.dart';
import 'package:en_denki/providers.dart';
import 'package:en_denki/ui/widgets/bill_breakdown.dart';
import 'package:en_denki/ui/widgets/diff_chip.dart';
import 'package:en_denki/ui/widgets/section_card.dart';
import 'package:en_denki/util/format.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// 1 か月分の明細。左右スワイプで前後の月へ移動できる。
class BillDetailPage extends HookConsumerWidget {
  const new({required this.initialKey, super.key});

  /// 最初に表示する月 (例: `2026-11`)。
  final String initialKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statement = ref.watch(statementControllerProvider).value;
    // 古い月が左、新しい月が右。
    final bills = (statement?.bills ?? const <MonthlyBill>[]).reversed.toList();
    final initialIndex = math.max(bills.indexWhere((b) => b.key == initialKey), 0);
    final controller = usePageController(initialPage: initialIndex);
    final index = useState(initialIndex);

    if (statement == null || bills.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('明細が見つかりません')),
      );
    }
    final current = bills[index.value.clamp(0, bills.length - 1)];

    void move(int delta) => controller.animateToPage(
      index.value + delta,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('${current.year}年${current.month}月分'),
        actions: [
          IconButton(
            tooltip: '前の月',
            onPressed: index.value > 0 ? () => move(-1) : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: '次の月',
            onPressed: index.value < bills.length - 1 ? () => move(1) : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      body: PageView.builder(
        controller: controller,
        itemCount: bills.length,
        onPageChanged: (page) => index.value = page,
        itemBuilder: (context, page) => _BillView(statement: statement, bill: bills[page]),
      ),
    );
  }
}

class _BillView extends StatelessWidget {
  const new({required this.statement, required this.bill});

  final Statement statement;
  final MonthlyBill bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final previous = statement.previousOf(bill);
    final lastYear = statement.lastYearOf(bill);
    final usage = bill.usageKwh;
    final unitPrice = bill.effectiveUnitPrice;

    // padding を明示すると ListView が自動で入れるシステムバー分の余白が消えるため、足し合わせる。
    final safeArea = MediaQuery.paddingOf(context);

    return ListView(
      padding: EdgeInsets.fromLTRB(16 + safeArea.left, 8, 16 + safeArea.right, 24 + safeArea.bottom),
      children: [
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'enひかり電気料金合計 (税込)',
                  style: theme.textTheme.labelLarge?.copyWith(color: scheme.onPrimaryContainer.withValues(alpha: 0.7)),
                ),
                const Gap(4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${formatYen(bill.total)} 円',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (previous != null || lastYear != null) ...[
                  const Gap(16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (previous != null) DiffChip(label: '前月比', current: bill.total, previous: previous.total),
                      if (lastYear != null) DiffChip(label: '前年同月比', current: bill.total, previous: lastYear.total),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const Gap(16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: MetricTile(label: '使用量', value: usage == null ? '—' : formatKwh(usage), unit: 'kWh'),
                ),
                Expanded(
                  child: MetricTile(
                    label: '実質単価',
                    value: unitPrice == null ? '—' : formatUnitPrice(unitPrice),
                    unit: '円/kWh',
                  ),
                ),
              ],
            ),
          ),
        ),
        const Gap(16),
        SectionCard(
          title: '内訳',
          child: BillBreakdown(bill: bill),
        ),
        if (previous != null && usage != null && previous.usageKwh != null) ...[
          const Gap(16),
          SectionCard(
            title: '前月との比較',
            child: Column(
              children: [
                _CompareRow(label: '料金', unit: '円', current: bill.total, previous: previous.total, format: formatYen),
                const Gap(12),
                _CompareRow(
                  label: '使用量',
                  unit: 'kWh',
                  current: usage,
                  previous: previous.usageKwh!,
                  format: formatKwh,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// 今月と前月の値を 2 本のバーで並べる。
class _CompareRow extends StatelessWidget {
  const new({
    required this.label,
    required this.unit,
    required this.current,
    required this.previous,
    required this.format,
  });

  final String label;
  final String unit;
  final double current;
  final double previous;
  final String Function(num value) format;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final highest = math.max(math.max(current, previous), 1);

    Widget bar(String name, double value, Color color) => Row(
      children: [
        SizedBox(
          width: 40,
          child: Text(name, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: (value / highest).clamp(0, 1),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            color: color,
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
        SizedBox(
          width: 104,
          child: Text(
            '${format(value)} $unit',
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const Gap(6),
        bar('今月', current, scheme.primary),
        const Gap(6),
        bar('前月', previous, scheme.primary.withValues(alpha: 0.4)),
      ],
    );
  }
}
