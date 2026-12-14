import 'package:en_denki/ui/log_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker/talker.dart';

void main() {
  testWidgets('ログを新しい順に表示し、届いたら更新し、消去できる', (tester) async {
    final log = Talker(settings: TalkerSettings(useConsoleLogs: false))..info('明細を取得しました (2 か月分)');
    await tester.pumpWidget(MaterialApp(home: LogPage(talker: log)));
    expect(find.textContaining('明細を取得しました'), findsOneWidget);

    log.error('ご利用明細: .total-price が見つかりません');
    await tester.pump();
    await tester.pump();
    final newer = tester.getTopLeft(find.textContaining('.total-price'));
    final older = tester.getTopLeft(find.textContaining('明細を取得しました'));
    expect(newer.dy, lessThan(older.dy));

    await tester.tap(find.byTooltip('消去'));
    await tester.pump();
    expect(find.text('ログはありません'), findsOneWidget);
    expect(log.history, isEmpty);
  });
}
