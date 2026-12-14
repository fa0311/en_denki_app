import 'package:en_denki/data/en_denki_client.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/data/stores.dart';
import 'package:en_denki/util/format.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';

const _uniqueName = 'new-bill-check';
const _taskName = 'checkNewBill';

/// WorkManager から呼ばれるバックグラウンド処理の入口。
@pragma('vm:entry-point')
void billWatcherDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await NewBillCheck().run();
      return true;
    } on NetworkException {
      return false; // WorkManager に再試行させる。
    } on Object {
      return true; // ログイン不可などは再試行しても直らない。
    }
  });
}

/// 新しい月の明細が公開されたかを確認し、公開されていれば通知する。
class NewBillCheck {
  new({
    CredentialStore? credentials,
    StatementCache? cache,
    SettingsStore? settings,
    EnDenkiClient? client,
    Future<void> Function(MonthlyBill bill)? notify,
  }) : _credentials = credentials ?? const CredentialStore(),
       _cache = cache ?? StatementCache(),
       _settings = settings ?? SettingsStore(),
       _client = client ?? EnDenkiClient(),
       _notify = notify ?? BillNotifications.showNewBill;

  final CredentialStore _credentials;
  final StatementCache _cache;
  final SettingsStore _settings;
  final EnDenkiClient _client;
  final Future<void> Function(MonthlyBill bill) _notify;

  Future<void> run() async {
    if (!(await _settings.read()).notifyNewBill) return;
    final credentials = await _credentials.read();
    if (credentials == null) return;

    final previous = (await _cache.read())?.latest;
    final statement = await _client.fetchStatement(credentials);
    await _cache.write(statement);

    final latest = statement.latest;
    if (latest == null || previous == null) return;
    if (latest.key.compareTo(previous.key) > 0) await _notify(latest);
  }
}

/// 定期チェックの登録・解除。
abstract final class BillWatcher {
  static Future<void> initialize() => Workmanager().initialize(billWatcherDispatcher);

  static Future<void> enable() => Workmanager().registerPeriodicTask(
    _uniqueName,
    _taskName,
    frequency: const Duration(hours: 6),
    initialDelay: const Duration(hours: 1),
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );

  static Future<void> disable() => Workmanager().cancelByUniqueName(_uniqueName);
}

/// 新着明細のローカル通知。
abstract final class BillNotifications {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static var _initialized = false;

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_bolt'),
      ),
    );
    _initialized = true;
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// 通知の許可を求める (Android 13 以降)。許可されていれば true。
  static Future<bool> requestPermission() async {
    await _ensureInitialized();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  static Future<void> showNewBill(MonthlyBill bill) async {
    await _ensureInitialized();
    final usage = bill.usageKwh;
    await _plugin.show(
      id: bill.year * 100 + bill.month,
      title: '${bill.year}年${bill.month}月分の電気料金が確定しました',
      body: [
        '${formatYen(bill.total)}円',
        if (usage != null) '${formatKwh(usage)} kWh',
      ].join('・'),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'new_bill',
          '新しいご利用明細',
          channelDescription: '新しい月の電気料金が確認できるようになったときにお知らせします',
        ),
      ),
    );
  }
}
