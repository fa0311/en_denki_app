import 'dart:async';

import 'package:en_denki/background/bill_watcher.dart';
import 'package:en_denki/data/en_denki_client.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/data/stores.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
CredentialStore credentialStore(Ref ref) => const CredentialStore();

@Riverpod(keepAlive: true)
StatementCache statementCache(Ref ref) => StatementCache();

@Riverpod(keepAlive: true)
SettingsStore settingsStore(Ref ref) => SettingsStore();

@Riverpod(keepAlive: true)
EnDenkiClient enDenkiClient(Ref ref) => EnDenkiClient();

/// 起動時に読み込んだ設定。`main` で上書きして渡す。
@Riverpod(keepAlive: true)
AppSettings initialSettings(Ref ref) => const AppSettings();

/// アプリ設定。
@Riverpod(keepAlive: true)
class Settings extends _$Settings {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  Future<void> setThemeMode(ThemeMode mode) => _update(state.copyWith(themeMode: mode));

  Future<void> setNotifyNewBill({required bool enabled}) => _update(state.copyWith(notifyNewBill: enabled));

  Future<void> _update(AppSettings next) {
    state = next;
    return ref.read(settingsStoreProvider).write(next);
  }
}

/// ログイン状態。値が null なら未ログイン。
@Riverpod(keepAlive: true)
class Auth extends _$Auth {
  @override
  Future<Credentials?> build() => ref.watch(credentialStoreProvider).read();

  /// ログインを試し、成功したらログイン情報を保存する。
  ///
  /// 失敗時は [EnDenkiException] を投げる。
  Future<void> login(Credentials credentials) async {
    final statement = await ref.read(enDenkiClientProvider).fetchStatement(credentials);
    await ref.read(statementCacheProvider).write(statement);
    await ref.read(credentialStoreProvider).write(credentials);
    state = AsyncData(credentials);
  }

  Future<void> logout() async {
    await ref.read(credentialStoreProvider).clear();
    await ref.read(statementCacheProvider).clear();
    state = const AsyncData(null);
  }
}

/// ご利用明細。キャッシュを先に表示し、古ければ裏で取り直す。
@Riverpod(keepAlive: true)
class StatementController extends _$StatementController {
  static const _staleAfter = Duration(minutes: 30);

  @override
  Future<Statement?> build() async {
    final credentials = await ref.watch(authProvider.future);
    if (credentials == null) return null;

    final cache = ref.watch(statementCacheProvider);
    final cached = await cache.read();
    if (cached == null) return await _fetch(credentials);

    if (DateTime.now().difference(cached.fetchedAt) > _staleAfter) {
      // build 完了後に再取得する。
      unawaited(Future(refresh));
    }
    return cached;
  }

  /// サイトから取り直す。失敗しても表示中のデータは残る。
  Future<void> refresh() async {
    if (!ref.mounted || state.isLoading) return;
    final credentials = ref.read(authProvider).value;
    if (credentials == null) return;

    state = const AsyncLoading<Statement?>();
    final next = await AsyncValue.guard(() => _fetch(credentials));
    if (ref.mounted) state = next;
  }

  Future<Statement> _fetch(Credentials credentials) async {
    final statement = await ref.read(enDenkiClientProvider).fetchStatement(credentials);
    await ref.read(statementCacheProvider).write(statement);
    return statement;
  }
}

/// ログイン状態と設定に合わせて、新着明細の定期チェックを登録・解除する。
@Riverpod(keepAlive: true)
Future<void> billWatcherSync(Ref ref) async {
  final loggedIn = await ref.watch(
    authProvider.selectAsync((credentials) => credentials != null),
  );
  final notify = ref.watch(settingsProvider.select((s) => s.notifyNewBill));
  await (loggedIn && notify ? BillWatcher.enable() : BillWatcher.disable());
}
