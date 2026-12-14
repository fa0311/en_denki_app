// 実際のサイトから明細を取得して表示する動作確認用スクリプト。
//
//   EN_DENKI_ID=... EN_DENKI_PASSWORD=... dart run tool/fetch.dart
//
// ignore_for_file: avoid_print

import 'dart:io';

import 'package:en_denki/data/en_denki_client.dart';
import 'package:en_denki/data/models.dart';

Future<void> main() async {
  final id = Platform.environment['EN_DENKI_ID'];
  final password = Platform.environment['EN_DENKI_PASSWORD'];
  if (id == null || password == null) {
    stderr.writeln('EN_DENKI_ID と EN_DENKI_PASSWORD を環境変数で指定してください');
    exitCode = 64;
    return;
  }

  try {
    final statement = await EnDenkiClient().fetchStatement(Credentials(customerId: id, password: password));
    print('契約状況: ${statement.account.status}');
    for (final bill in statement.bills) {
      print('${bill.key}: ${bill.total} 円 / ${bill.usageKwh} kWh');
      for (final item in bill.items) {
        print('  ${item.label}: ${item.amount} 円 (kWh=${item.usageKwh}, 単価=${item.unitPrice})');
      }
    }
    print('お知らせ: ${statement.news.length} 件');
  } on EnDenkiException catch (e) {
    stderr.writeln('取得失敗: ${e.message}');
    exitCode = 1;
  }
}
