import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/main.dart';

void main() {
  testWidgets('opens with an empty catalog', (tester) async {
    await tester.pumpWidget(const DocsWidgetbook());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Belum ada contoh.'), findsOneWidget);
  });
}
