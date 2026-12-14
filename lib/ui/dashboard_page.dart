import 'package:collection/collection.dart';
import 'package:en_denki/app.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/ui/widgets/bill_breakdown.dart';
import 'package:en_denki/ui/widgets/bill_chart.dart';
import 'package:en_denki/ui/widgets/diff_chip.dart';
import 'package:en_denki/ui/widgets/release_notice.dart';
import 'package:en_denki/ui/widgets/section_card.dart';
import 'package:en_denki/ui/widgets/statement_scaffold.dart';
import 'package:en_denki/util/format.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// ホーム。最新月の料金・推移・内訳をまとめて見せる。
class DashboardPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return StatementScaffold(
      title: '電気料金',
      builder: (context, statement) {
        final latest = statement.latest;
        return [
          const ReleaseNotice(),
          if (latest == null)
            const EmptyBills()
          else ...[
            _HeroCard(bill: latest, previous: statement.previousOf(latest)),
            const Gap(16),
            _TrendCard(bills: statement.bills),
            const Gap(16),
            SectionCard(
              title: '${latest.month}月分の内訳',
              trailing: TextButton(
                onPressed: () => context.push(AppRoutes.bill(latest.key)),
                child: const Text('詳細'),
              ),
              child: BillBreakdown(bill: latest),
            ),
            const Gap(16),
            _SummaryCard(bills: statement.bills),
          ],
          const Gap(16),
          _Footer(fetchedAt: statement.fetchedAt),
        ];
      },
    );
  }
}

/// 明細がまだ 1 件も無いときの表示。
class EmptyBills extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
            const Gap(16),
            Text('まだご利用明細がありません', style: theme.textTheme.titleMedium),
            const Gap(4),
            Text(
              '最初の検針後に表示されます',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const new({required this.bill, required this.previous});

  final MonthlyBill bill;
  final MonthlyBill? previous;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;
    final usage = bill.usageKwh;
    final unitPrice = bill.effectiveUnitPrice;

    return Card(
      color: scheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: InkWell(
        onTap: () => context.push(AppRoutes.bill(bill.key)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bolt_rounded, size: 20, color: foreground),
                  const Gap(4),
                  Expanded(
                    child: Text(
                      '${bill.year}年${bill.month}月分',
                      style: theme.textTheme.titleMedium?.copyWith(color: foreground, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: foreground.withValues(alpha: 0.7)),
                ],
              ),
              const Gap(12),
              // 金額は 0 から数え上げて見せる。
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: bill.total),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => _Amount(value: value, target: bill.total, color: foreground),
              ),
              const Gap(16),
              if (previous case final previous?) ...[
                DiffChip(label: '前月比', current: bill.total, previous: previous.total),
                const Gap(20),
              ],
              Row(
                children: [
                  Expanded(
                    child: MetricTile(
                      label: '使用量',
                      value: usage == null ? '—' : formatKwh(usage),
                      unit: 'kWh',
                      color: foreground,
                    ),
                  ),
                  Expanded(
                    child: MetricTile(
                      label: '実質単価',
                      value: unitPrice == null ? '—' : formatUnitPrice(unitPrice),
                      unit: '円/kWh',
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 大きな金額表示。小数点以下は小さく添える。
class _Amount extends StatelessWidget {
  const new({required this.value, required this.target, required this.color});

  final double value;
  final double target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // 数え上げ中は整数だけ、止まったら小数点以下も出す。
    final settled = value == target;
    final parts = (settled ? formatYen(value) : formatYenRounded(value)).split('.');
    final small = theme.textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.w600);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          text: parts.first,
          style: theme.textTheme.displayLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.5,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          children: [
            if (parts.length > 1) TextSpan(text: '.${parts.last}', style: small),
            TextSpan(text: ' 円', style: small),
          ],
        ),
        semanticsLabel: '${formatYen(target)}円',
      ),
    );
  }
}

class _TrendCard extends HookWidget {
  const new({required this.bills});

  /// 新しい月が先頭。
  final List<MonthlyBill> bills;

  @override
  Widget build(BuildContext context) {
    final metric = useState(BillMetric.cost);
    return SectionCard(
      title: '月ごとの推移',
      trailing: SegmentedButton<BillMetric>(
        showSelectedIcon: false,
        style: const ButtonStyle(visualDensity: VisualDensity.compact),
        segments: [for (final m in BillMetric.values) ButtonSegment(value: m, label: Text(m.label))],
        selected: {metric.value},
        onSelectionChanged: (selection) => metric.value = selection.single,
      ),
      child: SizedBox(
        height: 200,
        child: BillBarChart(bills: bills.reversed.toList(), metric: metric.value),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const new({required this.bills});

  final List<MonthlyBill> bills;

  @override
  Widget build(BuildContext context) {
    final recent = bills.take(12).toList();
    final usages = recent.map((b) => b.usageKwh).nonNulls;
    final highest = maxBy(recent, (b) => b.total)!;

    return SectionCard(
      title: recent.length == 12 ? '直近12か月' : '直近${recent.length}か月',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: MetricTile(label: '合計', value: formatYenRounded(recent.map((b) => b.total).sum), unit: '円'),
              ),
              Expanded(
                child: MetricTile(label: '月平均', value: formatYenRounded(recent.map((b) => b.total).average), unit: '円'),
              ),
            ],
          ),
          const Gap(16),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: '月平均の使用量',
                  value: usages.isEmpty ? '—' : formatKwh(usages.average),
                  unit: 'kWh',
                ),
              ),
              Expanded(
                child: MetricTile(
                  label: '最も高かった月',
                  value: '${highest.month}月',
                  unit: '${formatYenRounded(highest.total)}円',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const new({required this.fetchedAt});

  final DateTime fetchedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      '最終更新 ${formatDateTime(fetchedAt)}\n'
      '※ 別途enひかり料金がかかります。合算後の小数点以下は切り捨てとなります。',
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
  }
}
