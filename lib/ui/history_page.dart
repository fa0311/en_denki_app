import 'package:collection/collection.dart';
import 'package:en_denki/app.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/ui/dashboard_page.dart';
import 'package:en_denki/ui/widgets/statement_scaffold.dart';
import 'package:en_denki/util/format.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// 月ごとの明細一覧 (サイトに残っている過去 24 か月分)。
class HistoryPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return StatementScaffold(
      title: 'ご利用明細',
      builder: (context, statement) {
        if (statement.bills.isEmpty) return const [EmptyBills()];
        final theme = Theme.of(context);
        final highest = statement.bills.map((b) => b.total).max;
        final byYear = groupBy(statement.bills, (b) => b.year);

        return [
          for (final MapEntry(key: year, value: bills) in byYear.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text('$year年', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  Text(
                    '計 ${formatYenRounded(bills.map((b) => b.total).sum)} 円',
                    style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Card(
              child: Column(
                children: [
                  for (final (index, bill) in bills.indexed) ...[
                    if (index > 0) const Divider(height: 1, indent: 20, endIndent: 20),
                    _BillTile(bill: bill, ratio: highest <= 0 ? 0 : bill.total / highest),
                  ],
                ],
              ),
            ),
            const Gap(16),
          ],
        ];
      },
    );
  }
}

class _BillTile extends StatelessWidget {
  const new({required this.bill, required this.ratio});

  final MonthlyBill bill;

  /// 一番高い月に対する割合 (0〜1)。
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final usage = bill.usageKwh;

    return InkWell(
      onTap: () => context.push(AppRoutes.bill(bill.key)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
        child: Row(
          children: [
            SizedBox(
              width: 48,
              child: Text('${bill.month}月', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          '${formatYen(bill.total)} 円',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      if (usage != null)
                        Text(
                          '${formatKwh(usage)} kWh',
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                  const Gap(8),
                  LinearProgressIndicator(
                    value: ratio.clamp(0, 1),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ],
              ),
            ),
            const Gap(4),
            Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
