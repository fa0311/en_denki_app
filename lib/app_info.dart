import 'package:en_denki/data/en_denki_client.dart';
import 'package:github/github.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_info.g.dart';

const appName = 'enでんき明細';

final githubRepository = RepositorySlug('fa0311', 'en_denki_app');
final githubRepositoryUri = Uri.https('github.com', '/${githubRepository.fullName}');
final githubReleasesUri = Uri.https('github.com', '/${githubRepository.fullName}/releases/latest');
final Uri officialSiteUri = EnDenkiClient.siteUri;

/// `main` で読み込んだ値で上書きして渡す。
@Riverpod(keepAlive: true)
PackageInfo packageInfo(Ref ref) => throw UnimplementedError('packageInfoProvider must be overridden');

/// GitHub Releases にある最新バージョン。
@Riverpod(keepAlive: true)
Future<Version> latestRelease(Ref ref) async {
  final github = GitHub();
  try {
    final release = await github.repositories.getLatestRelease(githubRepository);
    return Version.parse((release.tagName ?? '').replaceFirst(RegExp('^v'), ''));
  } finally {
    github.dispose();
  }
}

/// インストール中のものより新しいバージョン (無ければ null)。
@riverpod
Version? availableUpdate(Ref ref) {
  final current = Version.parse(ref.watch(packageInfoProvider).version);
  final latest = ref.watch(latestReleaseProvider).value;
  return latest != null && latest > current ? latest : null;
}
