import 'package:dio/dio.dart';
import 'package:en_denki/data/en_denki_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:talker/talker.dart';

import 'fixtures.dart';

void main() {
  // 最初のアクセスは baseUrl からの相対パス、リダイレクト先は絶対 URL で要求される。
  const loginPath = '/login';
  const loginUrl = '${EnDenkiClient.baseUrl}/login';
  const html = {
    Headers.contentTypeHeader: ['text/html; charset=UTF-8'],
  };

  late Dio dio;
  late DioAdapter server;
  late EnDenkiClient client;
  late Talker log;

  setUp(() {
    dio = Dio();
    log = Talker(settings: TalkerSettings(useConsoleLogs: false));
    client = EnDenkiClient(dio: dio, log: log);
    server = DioAdapter(dio: dio, matcher: const UrlRequestMatcher(matchMethod: true));
  });

  void redirectLoginTo(String location) => server.onPost(
    loginPath,
    (request) => request.reply(
      302,
      '',
      headers: {
        ...html,
        'location': [location],
      },
    ),
    data: Matchers.any,
  );

  test('ログインして明細を取得する', () async {
    server
      ..onGet(loginPath, (request) => request.reply(200, fixture('login.html'), headers: html))
      ..onGet(EnDenkiClient.baseUrl, (request) => request.reply(200, fixture('home.html'), headers: html));
    redirectLoginTo(EnDenkiClient.baseUrl);

    final now = DateTime(2026, 12, 14);
    final statement = await client.fetchStatement(credentials, now: () => now);

    expect(statement.fetchedAt, now);
    expect(statement.bills, hasLength(2));
    expect(statement.news, isNotEmpty);
    expect(statement.account.status, '契約中');
  });

  test('ログイン画面へ戻されたらサイトのメッセージつきで InvalidCredentialsException', () async {
    server
      ..onGet(loginPath, (request) => request.reply(200, fixture('login.html'), headers: html))
      ..onGet(loginUrl, (request) => request.reply(200, fixture('login_error.html'), headers: html));
    redirectLoginTo(loginUrl);

    await expectLater(
      client.fetchStatement(credentials),
      throwsA(isA<InvalidCredentialsException>().having((e) => e.message, 'message', 'ログイン情報をご確認してください')),
    );
  });

  test('サーバーエラーは UnexpectedResponseException', () async {
    server.onGet(loginPath, (request) => request.reply(503, 'maintenance', headers: html));
    await expectLater(
      client.fetchStatement(credentials),
      throwsA(isA<UnexpectedResponseException>().having((e) => e.detail, 'detail', 'HTTP 503')),
    );
  });

  test('ログインフォームが無いページは UnexpectedResponseException', () async {
    server.onGet(loginPath, (request) => request.reply(200, '<html><body>メンテナンス中</body></html>', headers: html));
    await expectLater(
      client.fetchStatement(credentials),
      throwsA(
        isA<UnexpectedResponseException>()
            .having((e) => e.detail, 'detail', 'ログイン: input[name="_token"] が見つかりません')
            .having((e) => '$e', 'toString', contains('input[name="_token"]')),
      ),
    );
  });

  test('明細ページの構造が変わったら、見つからない要素をエラーとログに残す', () async {
    server
      ..onGet(loginPath, (request) => request.reply(200, fixture('login.html'), headers: html))
      ..onGet(EnDenkiClient.baseUrl, (request) => request.reply(200, '<html><body>改修後</body></html>', headers: html));
    redirectLoginTo(EnDenkiClient.baseUrl);

    await expectLater(
      client.fetchStatement(credentials),
      throwsA(isA<UnexpectedResponseException>().having((e) => e.detail, 'detail', contains('#charge-history'))),
    );
    expect(log.history.map((e) => e.message), contains(contains('#charge-history')));
  });

  test('ログに ID・パスワード・明細の中身を残さない', () async {
    server
      ..onGet(loginPath, (request) => request.reply(200, fixture('login.html'), headers: html))
      ..onGet(EnDenkiClient.baseUrl, (request) => request.reply(200, fixture('home.html'), headers: html));
    redirectLoginTo(EnDenkiClient.baseUrl);
    await client.fetchStatement(credentials);

    final text = log.history.map((e) => e.generateTextMessage()).join('\n');
    expect(text, contains('明細を取得しました (2 か月分)'));
    expect(text, isNot(contains(credentials.customerId)));
    expect(text, isNot(contains(credentials.password)));
    expect(text, isNot(contains('TESTTOKEN')));
    expect(text, isNot(contains('user@example.com')));
    expect(text, isNot(contains('16585')));
  });

  test('通信できないときは NetworkException', () async {
    server.onGet(
      loginPath,
      (request) => request.throws(
        0,
        DioException.connectionError(
          requestOptions: RequestOptions(path: loginUrl),
          reason: 'offline',
        ),
      ),
    );
    await expectLater(client.fetchStatement(credentials), throwsA(isA<NetworkException>()));
  });
}
