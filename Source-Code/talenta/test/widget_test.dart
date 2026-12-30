import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:talenta/main.dart';

void main() {
  testWidgets('Bottom navigation switches between all 5 tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    // Starts on Home tab.
    expect(find.text('Welcome to Talenta'), findsOneWidget);

    // Switch to Explore.
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Explore'),
    ));
    await tester.pump();
    expect(find.text('Search talent or skills...'), findsOneWidget);

    // Switch to Create.
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Create'),
    ));
    await tester.pump();
    expect(find.text('New Listing'), findsOneWidget);

    // Switch to Request.
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Request'),
    ));
    await tester.pump();
    expect(find.text('Flutter Auth Integration'), findsOneWidget);

    // Switch to Profile.
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Profile'),
    ));
    await tester.pump();
    expect(find.text('Talenta Member'), findsOneWidget);
  });
}
