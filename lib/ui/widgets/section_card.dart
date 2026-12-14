import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// 見出しつきのカード。
class SectionCard extends StatelessWidget {
  const new({required this.title, required this.child, this.trailing, super.key});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
                ?trailing,
              ],
            ),
            const Gap(16),
            child,
          ],
        ),
      ),
    );
  }
}

/// 小さなラベルと値の組。
class MetricTile extends StatelessWidget {
  const new({required this.label, required this.value, this.unit, this.color, super.key});

  final String label;
  final String value;
  final String? unit;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = color ?? theme.colorScheme.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium?.copyWith(color: foreground.withValues(alpha: 0.7))),
        const Gap(2),
        Text.rich(
          TextSpan(
            text: value,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: foreground),
            children: [
              if (unit != null)
                TextSpan(
                  text: ' $unit',
                  style: theme.textTheme.labelMedium?.copyWith(color: foreground.withValues(alpha: 0.7)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
