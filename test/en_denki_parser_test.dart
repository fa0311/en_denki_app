import 'package:en_denki/data/en_denki_parser.dart';
import 'package:en_denki/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  group('ログインページ', () {
    test('CSRF トークンを取り出す', () {
      expect(EnDenkiParser.csrfToken(fixture('login.html')), 'TESTTOKEN');
      expect(EnDenkiParser.csrfToken('<html></html>'), isNull);
    });

    test('ログインページかどうかを判定する', () {
      expect(EnDenkiParser.isLoginPage(fixture('login.html')), isTrue);
      expect(EnDenkiParser.isLoginPage(fixture('home.html')), isFalse);
    });

    test('ログイン失敗時だけエラーメッセージが取れる', () {
      expect(EnDenkiParser.loginError(fixture('login.html')), isNull);
      expect(EnDenkiParser.loginError(fixture('login_error.html')), 'ログイン情報をご確認してください');
    });

    test('お知らせを取り出す', () {
      final news = EnDenkiParser.parseNews(fixture('login.html'));
      expect(news, isNotEmpty);
      expect(news.first.title, 'ご利用明細を更新いたしました');
      expect(news.first.date, DateTime(2026, 12, 14));
      expect(news.first.content, startsWith('2026年11月のご利用明細'));
    });
  });

  group('ご利用明細ページ', () {
    final statement = statementFixture();

    test('契約者情報を取り出す', () {
      expect(statement.account, const Account(customerId: 'CAF0000000000', email: 'user@example.com', status: '契約中'));
    });

    test('PC 用とスマホ用の重複をまとめ、新しい月から並べる', () {
      expect(statement.bills.map((b) => b.key), ['2026-11', '2026-10']);
    });

    test('合計・使用量・内訳を取り出す', () {
      final november = statement.bills.first;
      expect(november.total, 16585.8);
      expect(november.usageKwh, 435.2);
      expect(november.effectiveUnitPrice, closeTo(38.11, 0.01));
      expect(november.items, const [
        BillItem(label: 'enひかり電気基本料', amount: 1500),
        BillItem(label: 'ご利用料金', amount: 13267.5, usageKwh: 435.2),
        BillItem(label: '再エネ賦課金', amount: 1818.3, unitPrice: 4.18),
      ]);
    });

    test('マイナスの値引き行も取り出す', () {
      final october = statement.bills.last;
      expect(october.total, 6239.36);
      expect(october.items.last, const BillItem(label: '政府の支援による値引き', amount: -532, unitPrice: -3.5));
    });

    test('スマホ用レイアウトだけでも同じ結果になる', () {
      final mobileOnly = fixture('home.html')
          .replaceAll(RegExp(r'<!-- PC version -->[\s\S]*?(?=<!-- mobile version)'), '');
      expect(mobileOnly, isNot(contains('id="p_1"')));
      final parsed = EnDenkiParser.parseStatement(mobileOnly, fetchedAt: statement.fetchedAt);
      expect(parsed.bills, statement.bills);
    });

    test('前月・前年同月を引ける', () {
      final [november, october] = statement.bills;
      expect(statement.previousOf(november), october);
      expect(statement.previousOf(october), isNull);
      expect(statement.lastYearOf(november), isNull);
    });

    test('JSON に保存して復元できる', () {
      expect(Statement.fromJson(statement.toJson()), statement);
    });

    test('明細ページでなければ FormatException', () {
      expect(
        () => EnDenkiParser.parseStatement(fixture('login.html'), fetchedAt: DateTime(2026)),
        throwsFormatException,
      );
    });
  });
}
