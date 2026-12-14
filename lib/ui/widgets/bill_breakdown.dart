import 'package:en_denki/data/models.dart';
import 'package:en_denki/util/format.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// 1 か月分の料金の内訳 (割合バー + 各行)。
class BillBreakdown extends StatelessWidget {
  const new({required this.bill, super.key});

  final MonthlyBill bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = [scheme.primary, scheme.tertiary, scheme.secondary, scheme.error, scheme.outline];

    // 値引きなどマイナスの行は割合バーに含めない。
    final colors = <BillItem, Color>{};
    for (final item in bill.items.where((e) => e.amount > 0)) {
      colors[item] = palette[colors.length % palette.length];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (colors.length > 1) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 14,
              child: Row(
                spacing: 2,
                children: [
                  for (final MapEntry(key: item, value: color) in colors.entries)
                    Expanded(
                      flex: (item.amount * 100).round().clamp(1, 1 << 31),
                      child: ColoredBox(color: color, child: const SizedBox.expand()),
                    ),
                ],
              ),
            ),
          ),
          const Gap(16),
        ],
        for (final item in bill.items) _ItemRow(item: item, color: colors[item]),
        const Divider(height: 24),
        Row(
          children: [
            Expanded(
              child: Text('合計 (税込)', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Text(
              '${formatYen(bill.total)} 円',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  const new({required this.item, required this.color});

  final BillItem item;
  final Color? color;

  /// 使用量や単価の補足。例: `435.2 kWh × 30.49 円`
  String? get _detail {
    final usage = item.usageKwh;
    final unit = item.unitPrice;
    if (usage != null && usage > 0) return '${formatKwh(usage)} kWh × ${formatUnitPrice(item.amount / usage)} 円';
    if (usage != null) return '${formatKwh(usage)} kWh';
    if (unit != null) return '${formatUnitPrice(unit)} 円/kWh';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final detail = _detail;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: color == null ? Border.all(color: scheme.outline, width: 1.5) : null,
            ),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.label, style: theme.textTheme.bodyMedium),
                if (detail != null)
                  Text(detail, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          const Gap(12),
          Text(
            '${formatYen(item.amount)} 円',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
