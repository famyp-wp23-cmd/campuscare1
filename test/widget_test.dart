// Basic Flutter widget test for CampusCareApp.

import 'package:flutter_test/flutter_test.dart';
import 'package:campuscare/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build CampusCareApp and trigger a frame.
    await tester.pumpWidget(const CampusCareApp());

    // Verify CampusCare title is present
    expect(find.text('CampusCare'), findsWidgets);
  });
}
