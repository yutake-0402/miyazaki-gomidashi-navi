import 'package:flutter_test/flutter_test.dart';
import 'package:trash_alert/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TrashAlertApp());
    expect(find.text('宮崎ゴミ出しナビ'), findsWidgets);
  });
}
