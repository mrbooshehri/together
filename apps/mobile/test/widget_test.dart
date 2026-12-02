import 'package:flutter_test/flutter_test.dart';
import 'package:together/main.dart';

void main() {
  testWidgets('shows the Today placeholder', (tester) async {
    await tester.pumpWidget(const TogetherApp(showShowcase: false));
    await tester.pumpAndSettle();
    expect(find.text('Today.'), findsOneWidget);
    if (const bool.fromEnvironment('SHOW_TODAY_DEMO')) {
      expect(find.text('Bring her favorite chocolate.'), findsOneWidget);
      expect(find.text('Enjoy the moment.'), findsNothing);
    } else {
      expect(find.text('Enjoy the moment.'), findsOneWidget);
      expect(find.text('Bring her favorite chocolate.'), findsNothing);
    }
  });
}
