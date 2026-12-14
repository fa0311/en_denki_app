import 'package:en_denki/data/models.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;

/// ページの構造が想定と違う。サイト改修時に原因を特定できるよう、見つからなかった要素を持つ。
class PageStructureException extends FormatException {
  new(this.page, this.selector) : super('$page: $selector が見つかりません');

  /// どのページか (例: `ご利用明細`)。
  final String page;

  /// 見つからなかった要素の CSS セレクター。
  final String selector;
}

/// enひかり電気マイページの HTML を解析する。
///
/// サイト側に API は無いため、ブラウザが受け取るのと同じ HTML を読み取る。
abstract final class EnDenkiParser {
  static final _monthPattern = RegExp(r'(\d{4})\s*年\s*(\d{1,2})\s*月');
  static const _statementPage = 'ご利用明細';
  static final _numberPattern = RegExp(r'-?\d+(?:\.\d+)?');

  /// フォームに埋め込まれた CSRF トークン。
  static String? csrfToken(String source) {
    final doc = html.parse(source);
    return doc.querySelector('input[name="_token"]')?.attributes['value'] ??
        doc.querySelector('meta[name="csrf-token"]')?.attributes['content'];
  }

  /// ログインフォームを含むページかどうか。
  static bool isLoginPage(String source) => html.parse(source).querySelector('input[name="password"]') != null;

  /// ログイン失敗時にフォームへ表示されるエラーメッセージ。
  static String? loginError(String source) {
    final form = html.parse(source).querySelector('form.input-form');
    if (form == null) return null;
    for (final label in form.querySelectorAll('label')) {
      final style = (label.attributes['style'] ?? '').replaceAll(' ', '');
      if (style.contains('color:red')) {
        final text = _text(label);
        if (text.isNotEmpty) return text;
      }
    }
    final alert = form.querySelector('.alert, .error, .text-danger');
    final text = alert == null ? '' : _text(alert);
    return text.isEmpty ? null : text;
  }

  /// ログインページ下部の「お知らせ」。
  static List<NewsItem> parseNews(String source) {
    final doc = html.parse(source);
    return [
      for (final item in doc.querySelectorAll('.news-item'))
        if (item.querySelector('.title') case final title?)
          NewsItem(
            title: _text(title),
            content: _text(item.querySelector('.content')),
            date: DateTime.tryParse(_text(item.querySelector('.date'))),
          ),
    ];
  }

  /// ログイン後トップページ (ご利用明細) を解析する。
  ///
  /// 明細ページとして認識できない場合は [PageStructureException] を投げる。
  /// 一部の月だけ読めなかった場合は [onSkipped] に理由を渡して読み飛ばす。
  static Statement parseStatement(
    String source, {
    required DateTime fetchedAt,
    List<NewsItem> news = const [],
    void Function(String reason)? onSkipped,
  }) {
    final doc = html.parse(source);
    final history = doc.querySelector('#charge-history');
    final profile = doc.querySelector('#profile');
    if (history == null && profile == null) {
      throw PageStructureException(_statementPage, '#charge-history, #profile');
    }

    // 同じ明細が PC 用とスマホ用の 2 回出力されるため、月ごとに 1 つへまとめる。
    final bills = <String, MonthlyBill>{};
    final panels = doc.querySelectorAll('.charge-item');
    final skipped = <String>[];
    for (final panel in panels) {
      try {
        final bill = _parseBill(panel);
        bills.putIfAbsent(bill.key, () => bill);
      } on PageStructureException catch (e) {
        skipped.add(e.selector);
        onSkipped?.call(e.message);
      }
    }
    // 明細の枠はあるのに 1 件も読めないなら、サイトの構造が変わっている。
    if (bills.isEmpty && skipped.isNotEmpty) {
      throw PageStructureException(_statementPage, skipped.first);
    }
    final sorted = bills.values.toList()..sort((a, b) => b.key.compareTo(a.key));

    return Statement(
      account: _parseAccount(profile),
      bills: sorted,
      news: news,
      fetchedAt: fetchedAt,
    );
  }

  static Account _parseAccount(Element? profile) {
    String? byIcon(String icon) {
      final p = profile?.querySelector('i.$icon')?.parent;
      final text = p == null ? '' : _text(p);
      return text.isEmpty ? null : text;
    }

    return Account(
      customerId: byIcon('fa-user') ?? '',
      email: byIcon('fa-envelope'),
      status: byIcon('fa-info-circle'),
    );
  }

  static MonthlyBill _parseBill(Element panel) {
    final title = panel.querySelector('.panel-heading');
    final match = title == null ? null : _monthPattern.firstMatch(title.text);
    if (match == null) throw PageStructureException(_statementPage, '.charge-item .panel-heading (◯年◯月)');
    final total = _number(panel.querySelector('.total-price'));
    if (total == null) throw PageStructureException(_statementPage, '.charge-item .total-price');

    final items = <BillItem>[];
    for (final row in panel.querySelectorAll('tr')) {
      final cells = row.querySelectorAll('td');
      final price = _number(row.querySelector('td.price'));
      final usage = _number(row.querySelector('td.charge_data'));
      final unit = _number(row.querySelector('td.energy_data'));

      if (price != null && cells.isNotEmpty) {
        items.add(
          BillItem(
            label: _text(cells.first),
            amount: price,
            usageKwh: usage,
            unitPrice: unit,
          ),
        );
      } else if (items.isNotEmpty && (usage != null || unit != null)) {
        // スマホ用レイアウトでは使用量・単価が次の行に分かれている。
        final last = items.removeLast();
        items.add(
          last.copyWith(
            usageKwh: last.usageKwh ?? usage,
            unitPrice: last.unitPrice ?? unit,
          ),
        );
      }
    }

    return MonthlyBill(
      year: int.parse(match.group(1)!),
      month: int.parse(match.group(2)!),
      total: total,
      items: items,
    );
  }

  static String _text(Element? element) =>
      (element?.text ?? '').replaceAll(' ', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

  static double? _number(Element? element) {
    if (element == null) return null;
    final match = _numberPattern.firstMatch(element.text.replaceAll(',', ''));
    return match == null ? null : double.parse(match.group(0)!);
  }
}
