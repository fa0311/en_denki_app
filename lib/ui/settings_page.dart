import 'package:en_denki/app.dart';
import 'package:en_denki/app_info.dart';
import 'package:en_denki/background/bill_watcher.dart';
import 'package:en_denki/providers.dart';
import 'package:en_denki/ui/widgets/release_notice.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    final account = ref.watch(statementControllerProvider.select((s) => s.value?.account));
    final customerId = ref.watch(authProvider.select((a) => a.value?.customerId));
    final info = ref.watch(packageInfoProvider);

    Future<void> toggleNotification({required bool enabled}) async {
      if (enabled && !await BillNotifications.requestPermission()) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('通知が許可されていません。端末の設定からこのアプリの通知を許可してください')));
        }
        return;
      }
      await ref.read(settingsProvider.notifier).setNotifyNewBill(enabled: enabled);
    }

    Future<void> confirmLogout() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('ログアウトしますか？'),
          content: const Text('この端末に保存したログイン情報と明細のキャッシュを削除します。'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('ログアウト')),
          ],
        ),
      );
      if (ok ?? false) await ref.read(authProvider.notifier).logout();
    }

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
      ),
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('設定')),
          SliverSafeArea(
            top: false,
            sliver: SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.list(
                children: [
                  const ReleaseNotice(),
                  header('アカウント'),
                  TileGroup(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person_outline_rounded),
                        title: const Text('お客様ID'),
                        subtitle: Text(account?.customerId ?? customerId ?? '—'),
                      ),
                      if (account?.email case final email?)
                        ListTile(
                          leading: const Icon(Icons.mail_outline_rounded),
                          title: const Text('メールアドレス'),
                          subtitle: Text(email),
                        ),
                      if (account?.status case final status?)
                        ListTile(
                          leading: const Icon(Icons.verified_outlined),
                          title: const Text('契約状況'),
                          subtitle: Text(status),
                        ),
                      ListTile(
                        leading: const Icon(Icons.open_in_new_rounded),
                        title: const Text('公式サイトを開く'),
                        subtitle: const Text('お客様情報の変更はこちら'),
                        onTap: () => launchUrl(officialSiteUri, mode: LaunchMode.externalApplication),
                      ),
                    ],
                  ),
                  header('通知'),
                  TileGroup(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.notifications_active_outlined),
                        title: const Text('新しい明細を通知'),
                        subtitle: const Text('新しい月の電気料金が確定したらお知らせします'),
                        value: settings.notifyNewBill,
                        onChanged: (enabled) => toggleNotification(enabled: enabled),
                      ),
                    ],
                  ),
                  header('表示'),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('テーマ', style: theme.textTheme.bodyLarge),
                          const Gap(12),
                          SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment(value: ThemeMode.system, label: Text('自動')),
                              ButtonSegment(value: ThemeMode.light, label: Text('ライト')),
                              ButtonSegment(value: ThemeMode.dark, label: Text('ダーク')),
                            ],
                            selected: {settings.themeMode},
                            onSelectionChanged: (selection) =>
                                ref.read(settingsProvider.notifier).setThemeMode(selection.single),
                          ),
                        ],
                      ),
                    ),
                  ),
                  header('このアプリについて'),
                  TileGroup(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.info_outline_rounded),
                        title: const Text('バージョン'),
                        subtitle: Text('${info.version} (${info.buildNumber})'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.code_rounded),
                        title: const Text('GitHub'),
                        subtitle: Text(githubRepository.fullName),
                        onTap: () => launchUrl(githubRepositoryUri, mode: LaunchMode.externalApplication),
                      ),
                      ListTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: const Text('ログ'),
                        subtitle: const Text('通信やエラーの記録。不具合の報告に使えます'),
                        onTap: () => context.push(AppRoutes.logs),
                      ),
                      ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: const Text('ライセンス'),
                        onTap: () => showLicensePage(
                          context: context,
                          applicationName: appName,
                          applicationVersion: info.version,
                        ),
                      ),
                    ],
                  ),
                  const Gap(24),
                  OutlinedButton.icon(
                    onPressed: confirmLogout,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('ログアウト'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      foregroundColor: scheme.error,
                    ),
                  ),
                  const Gap(16),
                  Text(
                    'このアプリは株式会社縁人とは関係のない非公式アプリです。\n'
                    'ログイン情報は端末内に暗号化して保存され、enhikari.jp 以外には送信されません。',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
