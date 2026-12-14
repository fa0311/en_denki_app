// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BillItem _$BillItemFromJson(Map<String, dynamic> json) => _BillItem(
  label: json['label'] as String,
  amount: (json['amount'] as num).toDouble(),
  usageKwh: (json['usageKwh'] as num?)?.toDouble(),
  unitPrice: (json['unitPrice'] as num?)?.toDouble(),
);

Map<String, dynamic> _$BillItemToJson(_BillItem instance) => <String, dynamic>{
  'label': instance.label,
  'amount': instance.amount,
  'usageKwh': instance.usageKwh,
  'unitPrice': instance.unitPrice,
};

_MonthlyBill _$MonthlyBillFromJson(Map<String, dynamic> json) => _MonthlyBill(
  year: (json['year'] as num).toInt(),
  month: (json['month'] as num).toInt(),
  total: (json['total'] as num).toDouble(),
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => BillItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <BillItem>[],
);

Map<String, dynamic> _$MonthlyBillToJson(_MonthlyBill instance) =>
    <String, dynamic>{
      'year': instance.year,
      'month': instance.month,
      'total': instance.total,
      'items': instance.items.map((e) => e.toJson()).toList(),
    };

_Account _$AccountFromJson(Map<String, dynamic> json) => _Account(
  customerId: json['customerId'] as String,
  email: json['email'] as String?,
  status: json['status'] as String?,
);

Map<String, dynamic> _$AccountToJson(_Account instance) => <String, dynamic>{
  'customerId': instance.customerId,
  'email': instance.email,
  'status': instance.status,
};

_NewsItem _$NewsItemFromJson(Map<String, dynamic> json) => _NewsItem(
  title: json['title'] as String,
  content: json['content'] as String,
  date: json['date'] == null ? null : DateTime.parse(json['date'] as String),
);

Map<String, dynamic> _$NewsItemToJson(_NewsItem instance) => <String, dynamic>{
  'title': instance.title,
  'content': instance.content,
  'date': instance.date?.toIso8601String(),
};

_Statement _$StatementFromJson(Map<String, dynamic> json) => _Statement(
  account: Account.fromJson(json['account'] as Map<String, dynamic>),
  bills: (json['bills'] as List<dynamic>)
      .map((e) => MonthlyBill.fromJson(e as Map<String, dynamic>))
      .toList(),
  fetchedAt: DateTime.parse(json['fetchedAt'] as String),
  news:
      (json['news'] as List<dynamic>?)
          ?.map((e) => NewsItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <NewsItem>[],
);

Map<String, dynamic> _$StatementToJson(_Statement instance) =>
    <String, dynamic>{
      'account': instance.account.toJson(),
      'bills': instance.bills.map((e) => e.toJson()).toList(),
      'fetchedAt': instance.fetchedAt.toIso8601String(),
      'news': instance.news.map((e) => e.toJson()).toList(),
    };
