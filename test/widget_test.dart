import 'package:flutter_test/flutter_test.dart';
import 'package:test123/main.dart';

void main() {
  testWidgets('Onboarding screen shows the first page and Next button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('page 1'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}
