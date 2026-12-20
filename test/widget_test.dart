import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_app_6/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('Field Hockey Platform navigation, tournament filters, and submit flow', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(milliseconds: 250));

    // 1. Home screen & updated quick action (Tournaments instead of Explore Matches)
    expect(find.text('MODERN\nFIELD HOCKEY.'), findsOneWidget);
    expect(find.text('Explore Matches'), findsNothing);
    expect(find.text('Tournaments'), findsOneWidget);
    expect(find.text('Explore Players'), findsOneWidget);
    expect(find.text('Submit Tournament'), findsOneWidget);
    expect(find.text('Ask AI Coach'), findsWidgets);

    // 2. Open Tournaments page from Home quick action and check Location + Match Level filters
    await tester.tap(find.text('Tournaments'));
    await tester.pumpAndSettle();
    expect(find.text('MATCH LEVEL'), findsOneWidget);
    expect(find.text('LOCATION'), findsOneWidget);
    expect(find.text('State Level'), findsWidgets);
    expect(find.text('District Level'), findsWidgets);
    expect(find.text('Inter-College'), findsWidgets);

    // Open Submit Tournament page and verify Match Level, Location, and optional Registration Link & Match Poster
    await tester.tap(find.text('Submit Tournament'));
    await tester.pumpAndSettle();
    expect(find.text('MATCH LEVEL / CATEGORY *'), findsOneWidget);
    expect(find.text('Location / City *'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Registration Link (Optional)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Registration Link (Optional)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Upload Match Poster (Optional)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Upload Match Poster (Optional)'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 3. Matches tab (Upcoming / Live / Completed)
    await tester.tap(find.text('Matches'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.textContaining('Upcoming ('), findsOneWidget);
    expect(find.textContaining('Live ('), findsOneWidget);
    expect(find.textContaining('Completed ('), findsOneWidget);

    // 4. Players tab
    await tester.tap(find.text('Players'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Akshay Kumar'), findsOneWidget);

    // 5. AI Coach tab
    await tester.tap(find.text('AI Coach'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      find.text('How can I improve my defensive skills?'),
      findsOneWidget,
    );

    // 6. Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Favourite Players'), findsOneWidget);
    expect(find.text('Submitted Tournaments'), findsOneWidget);
    expect(find.text('Admin Dashboard (Local Demo)'), findsOneWidget);
  });
}
