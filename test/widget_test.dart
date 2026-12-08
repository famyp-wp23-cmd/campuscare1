import 'package:flutter_test/flutter_test.dart';
import 'package:campuscare/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CampusCareApp());

    expect(find.text('CampusCare'), findsWidgets);
  });
}
