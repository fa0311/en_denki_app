// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(credentialStore)
final credentialStoreProvider = CredentialStoreProvider._();

final class CredentialStoreProvider
    extends
        $FunctionalProvider<CredentialStore, CredentialStore, CredentialStore>
    with $Provider<CredentialStore> {
  CredentialStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'credentialStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$credentialStoreHash();

  @$internal
  @override
  $ProviderElement<CredentialStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CredentialStore create(Ref ref) {
    return credentialStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CredentialStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CredentialStore>(value),
    );
  }
}

String _$credentialStoreHash() => r'868fa6f949a3ccc9965b1ea1c4b6d01376367575';

@ProviderFor(statementCache)
final statementCacheProvider = StatementCacheProvider._();

final class StatementCacheProvider
    extends $FunctionalProvider<StatementCache, StatementCache, StatementCache>
    with $Provider<StatementCache> {
  StatementCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statementCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statementCacheHash();

  @$internal
  @override
  $ProviderElement<StatementCache> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StatementCache create(Ref ref) {
    return statementCache(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StatementCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StatementCache>(value),
    );
  }
}

String _$statementCacheHash() => r'2cac61a9faa9497b050fb17cad3311a203befaa4';

@ProviderFor(settingsStore)
final settingsStoreProvider = SettingsStoreProvider._();

final class SettingsStoreProvider
    extends $FunctionalProvider<SettingsStore, SettingsStore, SettingsStore>
    with $Provider<SettingsStore> {
  SettingsStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsStoreHash();

  @$internal
  @override
  $ProviderElement<SettingsStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SettingsStore create(Ref ref) {
    return settingsStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsStore>(value),
    );
  }
}

String _$settingsStoreHash() => r'9d410979354e321ba6655ce185bcbf3d495ef560';

@ProviderFor(enDenkiClient)
final enDenkiClientProvider = EnDenkiClientProvider._();

final class EnDenkiClientProvider
    extends $FunctionalProvider<EnDenkiClient, EnDenkiClient, EnDenkiClient>
    with $Provider<EnDenkiClient> {
  EnDenkiClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'enDenkiClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$enDenkiClientHash();

  @$internal
  @override
  $ProviderElement<EnDenkiClient> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  EnDenkiClient create(Ref ref) {
    return enDenkiClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EnDenkiClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EnDenkiClient>(value),
    );
  }
}

String _$enDenkiClientHash() => r'a0a66bc199606a17312de2dbbc6e50bf2644845e';

/// 起動時に読み込んだ設定。`main` で上書きして渡す。

@ProviderFor(initialSettings)
final initialSettingsProvider = InitialSettingsProvider._();

/// 起動時に読み込んだ設定。`main` で上書きして渡す。

final class InitialSettingsProvider
    extends $FunctionalProvider<AppSettings, AppSettings, AppSettings>
    with $Provider<AppSettings> {
  /// 起動時に読み込んだ設定。`main` で上書きして渡す。
  InitialSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'initialSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$initialSettingsHash();

  @$internal
  @override
  $ProviderElement<AppSettings> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppSettings create(Ref ref) {
    return initialSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppSettings>(value),
    );
  }
}

String _$initialSettingsHash() => r'0ee52d46bb01b76efc2bfb545a6b92daac0db17e';

/// アプリ設定。

@ProviderFor(Settings)
final settingsProvider = SettingsProvider._();

/// アプリ設定。
final class SettingsProvider extends $NotifierProvider<Settings, AppSettings> {
  /// アプリ設定。
  SettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsHash();

  @$internal
  @override
  Settings create() => Settings();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppSettings>(value),
    );
  }
}

String _$settingsHash() => r'049c47b8a6143c16cde2c73b3946d1ca098a5ed2';

/// アプリ設定。

abstract class _$Settings extends $Notifier<AppSettings> {
  AppSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppSettings, AppSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppSettings, AppSettings>,
              AppSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// ログイン状態。値が null なら未ログイン。

@ProviderFor(Auth)
final authProvider = AuthProvider._();

/// ログイン状態。値が null なら未ログイン。
final class AuthProvider extends $AsyncNotifierProvider<Auth, Credentials?> {
  /// ログイン状態。値が null なら未ログイン。
  AuthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authHash();

  @$internal
  @override
  Auth create() => Auth();
}

String _$authHash() => r'908d579478e343bdf997c456d3177de1092ffb66';

/// ログイン状態。値が null なら未ログイン。

abstract class _$Auth extends $AsyncNotifier<Credentials?> {
  FutureOr<Credentials?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Credentials?>, Credentials?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Credentials?>, Credentials?>,
              AsyncValue<Credentials?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// ご利用明細。キャッシュを先に表示し、古ければ裏で取り直す。

@ProviderFor(StatementController)
final statementControllerProvider = StatementControllerProvider._();

/// ご利用明細。キャッシュを先に表示し、古ければ裏で取り直す。
final class StatementControllerProvider
    extends $AsyncNotifierProvider<StatementController, Statement?> {
  /// ご利用明細。キャッシュを先に表示し、古ければ裏で取り直す。
  StatementControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statementControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statementControllerHash();

  @$internal
  @override
  StatementController create() => StatementController();
}

String _$statementControllerHash() =>
    r'39e82aac6a06d0f554d40fdc32558fce014242a2';

/// ご利用明細。キャッシュを先に表示し、古ければ裏で取り直す。

abstract class _$StatementController extends $AsyncNotifier<Statement?> {
  FutureOr<Statement?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Statement?>, Statement?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Statement?>, Statement?>,
              AsyncValue<Statement?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// ログイン状態と設定に合わせて、新着明細の定期チェックを登録・解除する。

@ProviderFor(billWatcherSync)
final billWatcherSyncProvider = BillWatcherSyncProvider._();

/// ログイン状態と設定に合わせて、新着明細の定期チェックを登録・解除する。

final class BillWatcherSyncProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// ログイン状態と設定に合わせて、新着明細の定期チェックを登録・解除する。
  BillWatcherSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'billWatcherSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$billWatcherSyncHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return billWatcherSync(ref);
  }
}

String _$billWatcherSyncHash() => r'b08d0c15d7b3b574db65384b580a2e10688b1bb6';
