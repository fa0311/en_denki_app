import 'package:en_denki/app_info.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// 新しいバージョンが GitHub Releases にあるときだけ出る案内。
class ReleaseNotice extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(availableUpdateProvider);
    if (update == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        color: scheme.tertiaryContainer,
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(20, 4, 12, 4),
          leading: Icon(Icons.new_releases_outlined, color: scheme.onTertiaryContainer),
          title: Text('新しいバージョン $update があります', style: TextStyle(color: scheme.onTertiaryContainer)),
          subtitle: Text('タップしてダウンロードページを開く', style: TextStyle(color: scheme.onTertiaryContainer)),
          trailing: Icon(Icons.open_in_new_rounded, color: scheme.onTertiaryContainer),
          onTap: () => launchUrl(githubReleasesUri, mode: LaunchMode.externalApplication),
        ),
      ),
    );
  }
}

/// カード内の区切りつきリスト。
class TileGroup extends StatelessWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const Divider(height: 1, indent: 20, endIndent: 20),
            child,
          ],
          if (children.isEmpty) const Gap(0),
        ],
      ),
    );
  }
}
