import 'package:en_denki/data/mock.dart';
import 'package:en_denki/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 14);

  test('モックの明細は先月から新しい順に並び、合計が内訳と一致する', () {
    final statement = mockStatement(now);
    expect(statement.bills, hasLength(14));
    expect(statement.latest?.key, '2026-11');
    expect(statement.bills.last.key, '2025-10');
    expect(statement.lastYearOf(statement.latest!)?.key, '2025-11');
    for (final bill in statement.bills) {
      expect(bill.total, closeTo(bill.items.fold<double>(0, (sum, item) => sum + item.amount), 0.06));
      expect(bill.usageKwh, greaterThan(100));
    }
  });

  test('同じ月なら毎回同じ値になり、保存形式とも互換', () {
    final statement = mockStatement(now);
    expect(mockStatement(now), statement);
    expect(Statement.fromJson(statement.toJson()), statement);
  });

  test('モックのクライアントとストアは通信も保存もせずに動く', () async {
    final credentials = MemoryCredentialStore();
    expect(await credentials.read(), mockCredentials);
    await credentials.clear();
    expect(await credentials.read(), isNull);

    final cache = MemoryStatementCache();
    final statement = await MockEnDenkiClient().fetchStatement(mockCredentials, now: () => now);
    await cache.write(statement);
    expect(await cache.read(), statement);
  });
}
