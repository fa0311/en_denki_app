import 'package:talker/talker.dart';

/// アプリ内のログ。メモリにだけ残り、端末の外へは送信しない。
///
/// ID・パスワード・明細の中身は記録しない。
final appLog = Talker(settings: TalkerSettings(maxHistoryItems: 300));
