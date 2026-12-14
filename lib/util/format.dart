import 'package:intl/intl.dart';

final _yen = NumberFormat('#,##0.##');
final _yenRounded = NumberFormat('#,##0');
final _kwh = NumberFormat('#,##0.#');
final _unit = NumberFormat('#,##0.00');
final _percent = NumberFormat('+#,##0.0;-#,##0.0');
final _signedYen = NumberFormat('+#,##0;-#,##0');
final _dateTime = DateFormat('M/d HH:mm');
final _date = DateFormat('yyyy/MM/dd');

/// 金額 (サイトの表示どおり小数点以下も出す)。例: `16,585.8`
String formatYen(num value) => _yen.format(value);

/// 金額 (円未満を四捨五入)。例: `16,586`
String formatYenRounded(num value) => _yenRounded.format(value);

/// 符号つきの金額差。例: `+10,346`
String formatYenDiff(num value) => _signedYen.format(value);

/// 使用量。例: `435.2`
String formatKwh(num value) => _kwh.format(value);

/// 単価 (円/kWh)。例: `38.11`
String formatUnitPrice(num value) => _unit.format(value);

/// 符号つきの増減率。例: `+165.8`
String formatPercent(num value) => _percent.format(value);

String formatDateTime(DateTime value) => _dateTime.format(value);

String formatDate(DateTime value) => _date.format(value);
