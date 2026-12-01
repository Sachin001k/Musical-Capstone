import 'package:flutter_test/flutter_test.dart';
import 'package:musical_capstone/features/home/presentation/home_screen.dart';
import 'package:musical_capstone/features/home/presentation/widgets/mood_tile.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('Journey 1: language → guest sign-in → skip questions → home', (
    tester,
  ) async {
    final app = TestHarness();
    await app.pump(tester);

    // 1. Welcome / language
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    // 2. Sign in as guest (no Supabase in tests)
    expect(find.text('Phone sign-in will be available soon.'), findsOneWidget);
    await tester.tap(find.text('Continue without phone number'));
    await tester.pumpAndSettle();

    // 3. Picture questions
    expect(find.text('What music do you like?'), findsOneWidget);
    await tester.tap(find.text('Sleep'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Months 4–6'));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // 4. Home
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(MoodTile), findsNWidgets(4));
  });
}
