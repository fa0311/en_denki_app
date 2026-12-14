import 'package:en_denki/app.dart';
import 'package:en_denki/app_info.dart';
import 'package:en_denki/background/bill_watcher.dart';
import 'package:en_denki/data/stores.dart';
import 'package:en_denki/providers.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SettingsStore().read();
  final packageInfo = await PackageInfo.fromPlatform();
  await BillWatcher.initialize();

  runApp(
    ProviderScope(
      // 失敗した取得を勝手に繰り返してサイトへ負荷をかけない。
      retry: (retryCount, error) => null,
      overrides: [
        initialSettingsProvider.overrideWithValue(settings),
        packageInfoProvider.overrideWithValue(packageInfo),
      ],
      child: const EnDenkiApp(),
    ),
  );
}
