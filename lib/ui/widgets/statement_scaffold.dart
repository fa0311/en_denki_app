import 'package:en_denki/data/en_denki_client.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/providers.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// 明細データを表示する各タブ共通の枠。
///
/// 読み込み中・エラー・引っ張って更新をここでまとめて扱う。
class StatementScaffold extends ConsumerWidget {
  const new({required this.title, required this.builder, super.key});

  final String title;

  /// 取得済みの明細から、縦に並べるウィジェットを作る。
  final List<Widget> Function(BuildContext context, Statement statement) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(statementControllerProvider);
    final statement = async.value;
    final error = async.hasError ? async.error : null;
    Future<void> refresh() => ref.read(statementControllerProvider.notifier).refresh();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar.large(
              title: Text(title),
              actions: [
                if (async.isLoading && statement != null)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                  )
                else
                  IconButton(tooltip: '更新', onPressed: refresh, icon: const Icon(Icons.refresh_rounded)),
              ],
            ),
            if (statement == null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: error != null && !async.isLoading
                    ? _ErrorView(error: error, onRetry: refresh)
                    : const Center(child: CircularProgressIndicator()),
              )
            else
              SliverSafeArea(
                top: false,
                sliver: SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList.list(
                    children: [
                      if (error != null && !async.isLoading) ...[
                        _ErrorBanner(error: error, onRetry: refresh),
                        const Gap(16),
                      ],
                      ...builder(context, statement),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _messageOf(Object error) => error is EnDenkiException ? error.toString() : '予期しないエラーが発生しました';

/// 再ログインが必要なエラーならログアウト、それ以外は再試行のボタン。
class _ErrorAction extends ConsumerWidget {
  const new({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (error is InvalidCredentialsException) {
      return FilledButton.tonal(
        onPressed: () => ref.read(authProvider.notifier).logout(),
        child: const Text('ログインし直す'),
      );
    }
    return FilledButton.tonal(onPressed: onRetry, child: const Text('再試行'));
  }
}

class _ErrorView extends StatelessWidget {
  const new({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off_rounded, size: 56, color: theme.colorScheme.onSurfaceVariant),
          const Gap(16),
          Text(_messageOf(error), textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
          const Gap(24),
          _ErrorAction(error: error, onRetry: onRetry),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const new({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: scheme.onErrorContainer),
            const Gap(12),
            Expanded(
              child: Text(
                '${_messageOf(error)}\n前回取得した内容を表示しています。',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onErrorContainer),
              ),
            ),
            const Gap(8),
            _ErrorAction(error: error, onRetry: onRetry),
          ],
        ),
      ),
    );
  }
}
