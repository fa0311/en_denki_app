import 'package:en_denki/data/models.dart';
import 'package:en_denki/ui/widgets/statement_scaffold.dart';
import 'package:en_denki/util/format.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:linkify/linkify.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// enひかり電気からのお知らせ。
class NewsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return StatementScaffold(
      title: 'お知らせ',
      builder: (context, statement) {
        if (statement.news.isEmpty) {
          return [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Text(
                'お知らせはありません',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ];
        }
        return [
          for (final item in statement.news) ...[_NewsCard(item: item), const Gap(12)],
        ];
      },
    );
  }
}

class _NewsCard extends StatelessWidget {
  const new({required this.item});

  final NewsItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final important = item.title.contains('重要');

    return Card(
      color: important ? scheme.errorContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.date case final date?)
              Text(
                formatDate(date),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: important ? scheme.onErrorContainer : scheme.onSurfaceVariant,
                ),
              ),
            const Gap(4),
            Text(
              item.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: important ? scheme.onErrorContainer : null,
              ),
            ),
            if (item.content.isNotEmpty) ...[
              const Gap(8),
              _LinkedText(
                text: item.content,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: important ? scheme.onErrorContainer : scheme.onSurfaceVariant,
                ),
                linkColor: important ? scheme.onErrorContainer : scheme.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 文中の URL をタップで開けるようにしたテキスト。
class _LinkedText extends HookWidget {
  const new({required this.text, required this.style, required this.linkColor});

  final String text;
  final TextStyle? style;
  final Color linkColor;

  @override
  Widget build(BuildContext context) {
    final elements = useMemoized(() => linkify(text, options: const LinkifyOptions(humanize: false)), [text]);
    final recognizers = useMemoized(
      () => {
        for (final element in elements.whereType<UrlElement>())
          element: TapGestureRecognizer()
            ..onTap = () => launchUrl(Uri.parse(element.url), mode: LaunchMode.externalApplication),
      },
      [elements],
    );
    useEffect(
      () => () {
        for (final recognizer in recognizers.values) {
          recognizer.dispose();
        }
      },
      [recognizers],
    );

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (final element in elements)
            if (recognizers[element] case final recognizer?)
              TextSpan(
                text: element.text,
                recognizer: recognizer,
                style: TextStyle(color: linkColor, decoration: TextDecoration.underline, decorationColor: linkColor),
              )
            else
              TextSpan(text: element.text),
        ],
      ),
    );
  }
}
