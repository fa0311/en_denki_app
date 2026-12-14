import 'dart:math';

import 'package:en_denki/data/en_denki_client.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/data/stores.dart';

/// `--dart-define=USE_MOCK=true` でビルドすると、サイトへ接続せず架空のデータで動く。
///
/// 画面の確認やスクリーンショット撮影用。
// ビルド時に切り替えるための定数。
// ignore: do_not_use_environment
const useMock = bool.fromEnvironment('USE_MOCK');

const mockCredentials = Credentials(customerId: 'CAF0000000000', password: 'mock');

/// 直近 [months] か月分の架空の明細。同じ月なら毎回同じ値になる。
Statement mockStatement(DateTime now, {int months = 14}) {
  final bills = [
    for (var i = 1; i <= months; i++) _mockBill(DateTime(now.year, now.month - i)),
  ];
  return Statement(
    account: Account(customerId: mockCredentials.customerId, email: 'user@example.com', status: '利用中'),
    bills: bills,
    fetchedAt: now,
    news: [
      NewsItem(
        title: 'これはモックデータです',
        content: '実際の enひかり電気のサイトには接続していません。表示されている金額や使用量はすべて架空のものです。',
        date: DateTime(now.year, now.month),
      ),
    ],
  );
}

MonthlyBill _mockBill(DateTime month) {
  double round1(double value) => (value * 10).roundToDouble() / 10;

  // 夏と冬に使用量が増える。
  final seasonal = cos((month.month - 1) / 12 * 4 * pi);
  final noise = Random(month.year * 100 + month.month).nextDouble();
  final usage = round1(260 + 120 * seasonal + 60 * noise);

  const renewableUnit = 4.18;
  final items = [
    const BillItem(label: 'enひかり電気基本料', amount: 1500),
    BillItem(label: 'ご利用料金', amount: round1(usage * 30.5), usageKwh: usage),
    BillItem(label: '再エネ賦課金', amount: round1(usage * renewableUnit), unitPrice: renewableUnit),
    if (const {1, 2, 3, 8, 9, 10}.contains(month.month))
      BillItem(label: '政府の支援による値引き', amount: -(usage * 2.5).roundToDouble(), unitPrice: -2.5),
  ];
  return MonthlyBill(
    year: month.year,
    month: month.month,
    total: round1(items.fold(0, (sum, item) => sum + item.amount)),
    items: items,
  );
}

class MockEnDenkiClient implements EnDenkiClient {
  @override
  Future<Statement> fetchStatement(
    Credentials credentials, {
    DateTime Function() now = DateTime.now,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return mockStatement(now());
  }
}

/// 端末に何も保存しないログイン情報ストア。最初からログイン済みにする。
class MemoryCredentialStore implements CredentialStore {
  Credentials? _value = mockCredentials;

  @override
  Future<Credentials?> read() async => _value;

  @override
  Future<void> write(Credentials credentials) async => _value = credentials;

  @override
  Future<void> clear() async => _value = null;
}

/// 実データのキャッシュと混ざらないよう、メモリにだけ保持する。
class MemoryStatementCache implements StatementCache {
  Statement? _value;

  @override
  Future<Statement?> read() async => _value;

  @override
  Future<void> write(Statement statement) async => _value = statement;

  @override
  Future<void> clear() async => _value = null;
}
