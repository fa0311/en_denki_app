import 'package:en_denki/util/format.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// 比較対象との金額差 (例: 「前月比 +10,346円 (+165.8%)」)。
class DiffChip extends StatelessWidget {
  const new({required this.label, required this.current, required this.previous, super.key});

  final String label;
  final double current;
  final double previous;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final diff = current - previous;
    final increased = diff > 0;
    // 増えた = 出費増なので赤、減った = 緑。
    final color = diff == 0
        ? theme.colorScheme.onSurfaceVariant
        : increased
        ? (dark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A))
        : (dark ? const Color(0xFF8BD98F) : const Color(0xFF1B6E2B));
    final percent = previous == 0 ? null : diff / previous * 100;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(color.withValues(alpha: 0.14), theme.colorScheme.surface),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              diff == 0
                  ? Icons.trending_flat_rounded
                  : increased
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              size: 18,
              color: color,
            ),
            const Gap(6),
            Flexible(
              child: Text(
                '$label ${formatYenDiff(diff)}円${percent == null ? '' : ' (${formatPercent(percent)}%)'}',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(color: color, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
