import 'package:en_denki/logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker/talker.dart';

/// アプリ内ログの一覧。不具合報告用にコピーできる。
class LogPage extends HookWidget {
  const new({super.key, this.talker});

  /// 表示するログ。省略時は [appLog]。
  final Talker? talker;

  @override
  Widget build(BuildContext context) {
    final log = talker ?? appLog;
    final scheme = Theme.of(context).colorScheme;

    // 新しいログが届くたび、消去するたびに履歴を読み直す。
    useStream(useMemoized(() => log.stream, [log]));
    final cleared = useState(0);
    final entries = log.history.reversed.toList();

    Future<void> copyAll() async {
      final text = entries.reversed.map((e) => e.generateTextMessage()).join('\n');
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ログをコピーしました')));
      }
    }

    void clear() {
      log.cleanHistory();
      cleared.value++;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ログ'),
        actions: [
          IconButton(
            tooltip: 'すべてコピー',
            onPressed: entries.isEmpty ? null : copyAll,
            icon: const Icon(Icons.copy_all_rounded),
          ),
          IconButton(
            tooltip: '消去',
            onPressed: entries.isEmpty ? null : clear,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: entries.isEmpty
          ? Center(
              child: Text('ログはありません', style: TextStyle(color: scheme.onSurfaceVariant)),
            )
          : ListView.separated(
              padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 16),
              itemCount: entries.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) => _LogTile(entry: entries[index]),
            ),
    );
  }
}

class _LogTile extends StatelessWidget {
  const new({required this.entry});

  final TalkerData entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = switch (entry.logLevel) {
      LogLevel.critical || LogLevel.error => scheme.error,
      LogLevel.warning => scheme.tertiary,
      _ => scheme.primary,
    };
    final body = [
      entry.displayMessage,
      entry.displayException,
      entry.displayError,
    ].map((text) => text.trim()).where((text) => text.isNotEmpty).join('\n');

    return ListTile(
      dense: true,
      title: Text(
        '${entry.displayTime()}  ${entry.title ?? ''}',
        style: theme.textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
      subtitle: SelectableText(body, style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace')),
    );
  }
}
