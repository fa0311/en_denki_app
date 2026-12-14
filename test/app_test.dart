import 'package:en_denki/app.dart';
import 'package:en_denki/app_info.dart';
import 'package:en_denki/data/en_denki_client.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/data/stores.dart';
import 'package:en_denki/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';

import 'fixtures.dart';

class _MockClient extends Mock implements EnDenkiClient;

class _MockCredentialStore extends Mock implements CredentialStore;

class _MockCache extends Mock implements StatementCache;

class _MockSettingsStore extends Mock implements SettingsStore;

const screenSize = Size(412, 915);

void main() {
  late _MockClient client;
  late _MockCredentialStore credentialStore;
  late _MockCache cache;
  late _MockSettingsStore settingsStore;

  setUpAll(() {
    registerFallbackValue(credentials);
    registerFallbackValue(statementFixture());
    registerFallbackValue(const AppSettings());
  });

  setUp(() {
    client = _MockClient();
    credentialStore = _MockCredentialStore();
    cache = _MockCache();
    settingsStore = _MockSettingsStore();
    when(() => credentialStore.read()).thenAnswer((_) async => null);
    when(() => credentialStore.write(any())).thenAnswer((_) async {});
    when(() => credentialStore.clear()).thenAnswer((_) async {});
    when(() => cache.read()).thenAnswer((_) async => null);
    when(() => cache.write(any())).thenAnswer((_) async {});
    when(() => cache.clear()).thenAnswer((_) async {});
    when(() => settingsStore.write(any())).thenAnswer((_) async {});
  });

  Future<void> pumpApp(WidgetTester tester, {String latestVersion = '1.0.0'}) async {
    await tester.binding.setSurfaceSize(screenSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          enDenkiClientProvider.overrideWithValue(client),
          credentialStoreProvider.overrideWithValue(credentialStore),
          statementCacheProvider.overrideWithValue(cache),
          settingsStoreProvider.overrideWithValue(settingsStore),
          // 通知の許可ダイアログや WorkManager はプラグインが要るのでテストでは動かさない。
          initialSettingsProvider.overrideWithValue(const AppSettings(notifyNewBill: false)),
          billWatcherSyncProvider.overrideWith((ref) => Future.value()),
          packageInfoProvider.overrideWithValue(
            PackageInfo(appName: appName, packageName: 'test', version: '1.0.0', buildNumber: '1'),
          ),
          latestReleaseProvider.overrideWith((ref) => Future.value(Version.parse(latestVersion))),
        ],
        child: const EnDenkiApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  void loggedIn({Statement? cached}) {
    when(() => credentialStore.read()).thenAnswer((_) async => credentials);
    when(() => cache.read()).thenAnswer((_) async => cached ?? statementFixture(fetchedAt: DateTime.now()));
  }

  testWidgets('未ログインならログイン画面を出し、ログインするとホームへ進む', (tester) async {
    when(() => client.fetchStatement(any())).thenAnswer((_) async {
      // ログイン成功後はキャッシュから読めるようになる。
      loggedIn();
      return statementFixture(fetchedAt: DateTime.now());
    });
    await pumpApp(tester);
    expect(find.text('ログイン'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, ' CAF0000000000 ');
    await tester.enterText(find.byType(TextFormField).last, 'secret');
    await tester.tap(find.text('ログイン'));
    await tester.pumpAndSettle();

    verify(() => client.fetchStatement(credentials)).called(1);
    expect(find.text('2026年11月分'), findsOneWidget);
  });

  testWidgets('ログイン失敗ではエラーを表示して画面に留まる', (tester) async {
    when(() => client.fetchStatement(any())).thenThrow(const InvalidCredentialsException('ログイン情報をご確認してください'));
    await pumpApp(tester);

    await tester.tap(find.text('ログイン'));
    await tester.pump();
    expect(find.text('お客様IDを入力してください'), findsOneWidget);
    verifyNever(() => client.fetchStatement(any()));

    await tester.enterText(find.byType(TextFormField).first, 'CAF0000000000');
    await tester.enterText(find.byType(TextFormField).last, 'wrong');
    await tester.tap(find.text('ログイン'));
    await tester.pumpAndSettle();

    expect(find.text('ログイン情報をご確認してください'), findsOneWidget);
    expect(find.text('ログイン'), findsOneWidget);
  });

  testWidgets('ホームに最新月の料金・前月比・内訳を表示する', (tester) async {
    loggedIn();
    await pumpApp(tester);

    expect(find.text('2026年11月分'), findsOneWidget);
    expect(find.textContaining('16,585.8'), findsWidgets);
    expect(find.text('前月比 +10,346円 (+165.8%)'), findsOneWidget);
    expect(find.text('435.2 kWh × 30.49 円'), findsOneWidget);
    expect(find.textContaining('新しいバージョン'), findsNothing);
    verifyNever(() => client.fetchStatement(any()));
  });

  testWidgets('新しいリリースがあれば案内を出す', (tester) async {
    loggedIn();
    await pumpApp(tester, latestVersion: '1.2.0');

    expect(find.text('新しいバージョン 1.2.0 があります'), findsOneWidget);
  });

  testWidgets('明細タブから月の詳細を開ける', (tester) async {
    loggedIn();
    await pumpApp(tester);

    await tester.tap(find.text('明細'));
    await tester.pumpAndSettle();
    expect(find.text('2026年'), findsOneWidget);

    await tester.tap(find.text('10月'));
    await tester.pumpAndSettle();
    expect(find.text('2026年10月分'), findsOneWidget);
    expect(find.text('政府の支援による値引き'), findsOneWidget);
    expect(find.text('-532 円'), findsOneWidget);
  });

  testWidgets('月の詳細は最下部までスクロールするとシステムバーに隠れない', (tester) async {
    loggedIn();
    // 下 48px がジェスチャーバー、左右 24px が切り欠きの端末。
    tester.view
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(left: 24, right: 24, bottom: 48);
    addTearDown(tester.view.reset);
    await pumpApp(tester);
    await tester.tap(find.text('明細'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('11月'));
    await tester.pumpAndSettle();

    final list = find.descendant(of: find.byType(PageView), matching: find.byType(Scrollable)).last;
    await tester.drag(list, const Offset(0, -3000));
    await tester.pumpAndSettle();

    final lastCard = tester.getRect(find.widgetWithText(Card, '前月との比較'));
    expect(lastCard.bottom, lessThanOrEqualTo(screenSize.height - 48));
    expect(lastCard.left, greaterThanOrEqualTo(24));
    expect(lastCard.right, lessThanOrEqualTo(screenSize.width - 24));
  });

  testWidgets('取得に失敗したらエラーと再試行を出す', (tester) async {
    when(() => credentialStore.read()).thenAnswer((_) async => credentials);
    when(() => client.fetchStatement(any())).thenThrow(const NetworkException());
    await pumpApp(tester);

    expect(find.textContaining('通信に失敗しました'), findsOneWidget);

    when(() => client.fetchStatement(any())).thenAnswer((_) async => statementFixture(fetchedAt: DateTime.now()));
    await tester.tap(find.text('再試行'));
    await tester.pumpAndSettle();
    expect(find.text('2026年11月分'), findsOneWidget);
  });

  testWidgets('設定からログアウトするとログイン画面へ戻る', (tester) async {
    loggedIn();
    await pumpApp(tester);

    await tester.tap(find.text('設定'));
    await tester.pumpAndSettle();
    expect(find.text('user@example.com'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('ログアウト'), 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('ログアウト'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'ログアウト'));
    await tester.pumpAndSettle();

    verify(() => credentialStore.clear()).called(1);
    expect(find.text('ログイン'), findsOneWidget);
  });
}
