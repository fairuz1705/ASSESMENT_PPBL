import 'package:flutter_test/flutter_test.dart';
import 'package:tubesppbl/main.dart';

void main() {
  testWidgets('SportLinkApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SportLinkApp());

    // Verify that our app main text is shown.
    expect(find.text('Aktivitas Olahraga'), findsOneWidget);
  });
}
