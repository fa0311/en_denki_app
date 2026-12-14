import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// ログイン情報。
@freezed
abstract class Credentials with _$Credentials {
  const factory({
    required String customerId,
    required String password,
  }) = _Credentials;
}

/// 明細の 1 行 (基本料・ご利用料金・再エネ賦課金・値引きなど)。
@freezed
abstract class BillItem with _$BillItem {
  const factory({
    required String label,
    required double amount,

    /// この行に紐づく使用量 (kWh)。「ご利用料金」行に付く。
    double? usageKwh,

    /// この行に紐づく単価 (円/kWh)。再エネ賦課金や値引き行に付く。
    double? unitPrice,
  }) = _BillItem;

  factory fromJson(Map<String, dynamic> json) => _$BillItemFromJson(json);
}

/// 1 か月分の電気料金。
@freezed
abstract class MonthlyBill with _$MonthlyBill {
  const factory({
    required int year,
    required int month,
    required double total,
    @Default(<BillItem>[]) List<BillItem> items,
  }) = _MonthlyBill;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$MonthlyBillFromJson(json);

  /// 並び替え・比較・ルーティング用のキー (例: `2026-11`)。
  String get key => '$year-${month.toString().padLeft(2, '0')}';

  /// 月の使用量 (kWh)。明細に使用量が無ければ null。
  double? get usageKwh {
    final values = items.map((e) => e.usageKwh).nonNulls;
    if (values.isEmpty) return null;
    return values.fold<double>(0, (a, b) => a + b);
  }

  /// 合計金額 ÷ 使用量で求めた実質単価 (円/kWh)。
  double? get effectiveUnitPrice {
    final usage = usageKwh;
    if (usage == null || usage <= 0) return null;
    return total / usage;
  }
}

/// 契約者情報。
@freezed
abstract class Account with _$Account {
  const factory({
    required String customerId,
    String? email,
    String? status,
  }) = _Account;

  factory fromJson(Map<String, dynamic> json) => _$AccountFromJson(json);
}

/// お知らせ。
@freezed
abstract class NewsItem with _$NewsItem {
  const factory({
    required String title,
    required String content,
    DateTime? date,
  }) = _NewsItem;

  factory fromJson(Map<String, dynamic> json) => _$NewsItemFromJson(json);
}

/// マイページから取得した情報一式。
@freezed
abstract class Statement with _$Statement {
  const factory({
    required Account account,

    /// 新しい月が先頭。
    required List<MonthlyBill> bills,
    required DateTime fetchedAt,
    @Default(<NewsItem>[]) List<NewsItem> news,
  }) = _Statement;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$StatementFromJson(json);

  MonthlyBill? get latest => bills.firstOrNull;

  MonthlyBill? billOf(String key) => bills.where((b) => b.key == key).firstOrNull;

  /// [bill] の 1 つ前の月の明細 (データが無ければ null)。
  MonthlyBill? previousOf(MonthlyBill bill) {
    final prev = DateTime(bill.year, bill.month - 1);
    return bills.where((b) => b.year == prev.year && b.month == prev.month).firstOrNull;
  }

  /// [bill] の前年同月の明細 (データが無ければ null)。
  MonthlyBill? lastYearOf(MonthlyBill bill) =>
      bills.where((b) => b.year == bill.year - 1 && b.month == bill.month).firstOrNull;
}
