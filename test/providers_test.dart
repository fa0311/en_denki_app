import 'dart:async';

import 'package:en_denki/background/bill_watcher.dart';
import 'package:en_denki/data/en_denki_client.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/data/stores.dart';
import 'package:en_denki/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'fixtures.dart';

class _MockClient extends Mock implements EnDenkiClient;

class _MockCredentialStore extends Mock implements CredentialStore;

class _MockCache extends Mock implements StatementCache;

class _MockSettingsStore extends Mock implements SettingsStore;

void main() {
  late _MockClient client;
  late _MockCredentialStore credentialStore;
  late _MockCache cache;

  setUpAll(() {
    registerFallbackValue(credentials);
    registerFallbackValue(statementFixture());
  });

  setUp(() {
    client = _MockClient();
    credentialStore = _MockCredentialStore();
    cache = _MockCache();
    when(() => credentialStore.read()).thenAnswer((_) async => credentials);
    when(() => credentialStore.write(any())).thenAnswer((_) async {});
    when(() => credentialStore.clear()).thenAnswer((_) async {});
    when(() => cache.read()).thenAnswer((_) async => null);
    when(() => cache.write(any())).thenAnswer((_) async {});
    when(() => cache.clear()).thenAnswer((_) async {});
  });

  ProviderContainer createContainer() => ProviderContainer.test(
    retry: (_, _) => null,
    overrides: [
      enDenkiClientProvider.overrideWithValue(client),
      credentialStoreProvider.overrideWithValue(credentialStore),
      statementCacheProvider.overrideWithValue(cache),
    ],
  );

  group('Auth', () {
    test('ログイン成功でログイン情報と明細を保存する', () async {
      final statement = statementFixture();
      when(() => credentialStore.read()).thenAnswer((_) async => null);
      when(() => client.fetchStatement(any())).thenAnswer((_) async => statement);
      final container = createContainer();
      expect(await container.read(authProvider.future), isNull);

      await container.read(authProvider.notifier).login(credentials);

      expect(container.read(authProvider).value, credentials);
      verify(() => credentialStore.write(credentials)).called(1);
      verify(() => cache.write(statement)).called(1);
    });

    test('ログイン失敗では何も保存しない', () async {
      when(() => credentialStore.read()).thenAnswer((_) async => null);
      when(() => client.fetchStatement(any())).thenThrow(const InvalidCredentialsException());
      final container = createContainer();
      await container.read(authProvider.future);

      await expectLater(
        container.read(authProvider.notifier).login(credentials),
        throwsA(isA<InvalidCredentialsException>()),
      );
      expect(container.read(authProvider).value, isNull);
      verifyNever(() => credentialStore.write(any()));
    });

    test('ログアウトで保存内容を消す', () async {
      final container = createContainer();
      await container.read(authProvider.future);

      await container.read(authProvider.notifier).logout();

      expect(container.read(authProvider).value, isNull);
      verify(() => credentialStore.clear()).called(1);
      verify(() => cache.clear()).called(1);
    });
  });

  group('StatementController', () {
    test('未ログインなら取得しない', () async {
      when(() => credentialStore.read()).thenAnswer((_) async => null);
      final container = createContainer();

      expect(await container.read(statementControllerProvider.future), isNull);
      verifyNever(() => client.fetchStatement(any()));
    });

    test('キャッシュが無ければ取得して保存する', () async {
      final statement = statementFixture();
      when(() => client.fetchStatement(any())).thenAnswer((_) async => statement);
      final container = createContainer();

      expect(await container.read(statementControllerProvider.future), statement);
      verify(() => cache.write(statement)).called(1);
    });

    test('新しいキャッシュがあれば通信しない', () async {
      final cached = statementFixture(fetchedAt: DateTime.now());
      when(() => cache.read()).thenAnswer((_) async => cached);
      final container = createContainer();

      expect(await container.read(statementControllerProvider.future), cached);
      await pumpEventQueue();
      verifyNever(() => client.fetchStatement(any()));
    });

    test('古いキャッシュは先に表示し、裏で取り直す', () async {
      final cached = statementFixture(fetchedAt: DateTime(2026, 12));
      final fresh = statementFixture(fetchedAt: DateTime.now());
      final fetching = Completer<Statement>();
      when(() => cache.read()).thenAnswer((_) async => cached);
      when(() => client.fetchStatement(any())).thenAnswer((_) => fetching.future);
      final container = createContainer();
      container.listen(statementControllerProvider, (_, _) {});

      expect(await container.read(statementControllerProvider.future), cached);
      await pumpEventQueue();
      // 取り直している間も古い内容を表示し続ける。
      expect(container.read(statementControllerProvider).isLoading, isTrue);
      expect(container.read(statementControllerProvider).value, cached);

      fetching.complete(fresh);
      await pumpEventQueue();
      expect(container.read(statementControllerProvider), isA<AsyncData<Statement?>>());
      expect(container.read(statementControllerProvider).value, fresh);
    });

    test('更新に失敗しても表示中の内容は残る', () async {
      final cached = statementFixture(fetchedAt: DateTime.now());
      when(() => cache.read()).thenAnswer((_) async => cached);
      when(() => client.fetchStatement(any())).thenThrow(const NetworkException());
      final container = createContainer();
      container.listen(statementControllerProvider, (_, _) {});
      await container.read(statementControllerProvider.future);

      await container.read(statementControllerProvider.notifier).refresh();

      final state = container.read(statementControllerProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<NetworkException>());
      expect(state.value, cached);
    });
  });

  group('NewBillCheck', () {
    late _MockSettingsStore settings;
    late List<MonthlyBill> notified;

    Statement withLatest(int year, int month) => statementFixture().copyWith(bills: [bill(year, month)]);

    NewBillCheck createCheck() => NewBillCheck(
      credentials: credentialStore,
      cache: cache,
      settings: settings,
      client: client,
      notify: (bill) async => notified.add(bill),
    );

    setUp(() {
      settings = _MockSettingsStore();
      notified = [];
      when(() => settings.read()).thenAnswer((_) async => const AppSettings());
    });

    test('新しい月が増えたら通知してキャッシュを更新する', () async {
      final fresh = withLatest(2026, 12);
      when(() => cache.read()).thenAnswer((_) async => withLatest(2026, 11));
      when(() => client.fetchStatement(any())).thenAnswer((_) async => fresh);

      await createCheck().run();

      expect(notified, [bill(2026, 12)]);
      verify(() => cache.write(fresh)).called(1);
    });

    test('年をまたいでも新しい月として扱う', () async {
      when(() => cache.read()).thenAnswer((_) async => withLatest(2026, 12));
      when(() => client.fetchStatement(any())).thenAnswer((_) async => withLatest(2027, 1));

      await createCheck().run();

      expect(notified, [bill(2027, 1)]);
    });

    test('最新月が変わらなければ通知しない', () async {
      when(() => cache.read()).thenAnswer((_) async => withLatest(2026, 11));
      when(() => client.fetchStatement(any())).thenAnswer((_) async => withLatest(2026, 11));

      await createCheck().run();

      expect(notified, isEmpty);
    });

    test('通知がオフなら通信しない', () async {
      when(() => settings.read()).thenAnswer((_) async => const AppSettings(notifyNewBill: false));

      await createCheck().run();

      verifyNever(() => client.fetchStatement(any()));
    });

    test('未ログインなら通信しない', () async {
      when(() => credentialStore.read()).thenAnswer((_) async => null);

      await createCheck().run();

      verifyNever(() => client.fetchStatement(any()));
    });
  });
}
