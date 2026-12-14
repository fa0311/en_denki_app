import 'dart:convert';

import 'package:en_denki/data/models.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

part 'stores.freezed.dart';

/// ログイン情報を Android Keystore で暗号化して端末内にだけ保存する。
class CredentialStore {
  const new([this._storage = const FlutterSecureStorage()]);

  static const _idKey = 'customer_id';
  static const _passwordKey = 'password';

  final FlutterSecureStorage _storage;

  Future<Credentials?> read() async {
    final id = await _storage.read(key: _idKey);
    final password = await _storage.read(key: _passwordKey);
    if (id == null || password == null) return null;
    return Credentials(customerId: id, password: password);
  }

  Future<void> write(Credentials credentials) async {
    await _storage.write(key: _idKey, value: credentials.customerId);
    await _storage.write(key: _passwordKey, value: credentials.password);
  }

  Future<void> clear() async {
    await _storage.delete(key: _idKey);
    await _storage.delete(key: _passwordKey);
  }
}

/// 最後に取得した明細。オフライン表示と新着判定に使う。
class StatementCache {
  new([SharedPreferencesAsync? prefs]) : _prefs = prefs ?? SharedPreferencesAsync();

  static const _key = 'statement_v1';

  final SharedPreferencesAsync _prefs;

  Future<Statement?> read() async {
    final raw = await _prefs.getString(_key);
    if (raw == null) return null;
    try {
      return Statement.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      // 壊れている・古い形式のキャッシュは捨てて取り直す。
      await _prefs.remove(_key);
      return null;
    }
  }

  Future<void> write(Statement statement) => _prefs.setString(_key, jsonEncode(statement.toJson()));

  Future<void> clear() => _prefs.remove(_key);
}

/// アプリ設定。
@freezed
abstract class AppSettings with _$AppSettings {
  const factory({
    @Default(ThemeMode.system) ThemeMode themeMode,

    /// 新しい月の明細が出たら通知する。
    @Default(true) bool notifyNewBill,
  }) = _AppSettings;
}

class SettingsStore {
  new([SharedPreferencesAsync? prefs]) : _prefs = prefs ?? SharedPreferencesAsync();

  static const _themeKey = 'theme_mode';
  static const _notifyKey = 'notify_new_bill';

  final SharedPreferencesAsync _prefs;

  Future<AppSettings> read() async {
    const defaults = AppSettings();
    final theme = await _prefs.getString(_themeKey);
    return AppSettings(
      themeMode: ThemeMode.values.asNameMap()[theme] ?? defaults.themeMode,
      notifyNewBill: await _prefs.getBool(_notifyKey) ?? defaults.notifyNewBill,
    );
  }

  Future<void> write(AppSettings settings) async {
    await _prefs.setString(_themeKey, settings.themeMode.name);
    await _prefs.setBool(_notifyKey, settings.notifyNewBill);
  }
}
