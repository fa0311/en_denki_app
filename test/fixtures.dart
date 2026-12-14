import 'dart:io';

import 'package:en_denki/data/en_denki_parser.dart';
import 'package:en_denki/data/models.dart';

/// 実際のページを保存し、個人情報を置き換えた HTML。
String fixture(String name) => File('test/fixtures/$name').readAsStringSync();

const credentials = Credentials(customerId: 'CAF0000000000', password: 'secret');

Statement statementFixture({DateTime? fetchedAt}) => EnDenkiParser.parseStatement(
  fixture('home.html'),
  news: EnDenkiParser.parseNews(fixture('login.html')),
  fetchedAt: fetchedAt ?? DateTime(2026, 12, 14, 21, 30),
);

MonthlyBill bill(int year, int month, {double total = 1000}) => MonthlyBill(year: year, month: month, total: total);
