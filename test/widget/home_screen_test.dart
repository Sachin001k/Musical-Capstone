import 'package:flutter_test/flutter_test.dart';
import 'package:musical_capstone/core/network/network_status.dart';
import 'package:musical_capstone/features/home/presentation/widgets/play_calm_button.dart';
import 'package:musical_capstone/features/library/domain/mood.dart';
import 'package:musical_capstone/features/player/presentation/now_playing_screen.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('big button plays calm music first and opens Now Playing', (
    tester,
  ) async {
    final app = TestHarness();
    await app.completeOnboarding();
    await app.pump(tester);

    await tester.tap(find.byType(PlayCalmButton));
    await tester.pumpAndSettle();

    expect(app.player.state.playing, isTrue);
    expect(app.player.state.current!.mood, Mood.calm);
    expect(find.byType(NowPlayingScreen), findsOneWidget);
  });

  testWidgets("mood tile opens that mood's song list", (tester) async {
    final app = TestHarness();
    await app.completeOnboarding();
    await app.pump(tester);

    await tester.tap(find.text('Sleep'));
    await tester.pumpAndSettle();

    expect(find.text('Moonlit Lullaby'), findsOneWidget);
  });

  testWidgets('offline: shows banner and only saved songs', (tester) async {
    final app = TestHarness();
    await app.completeOnboarding();
    app.network.type = NetworkType.none;
    await app.pump(tester);

    expect(
      find.text('No internet – your saved songs still play'),
      findsOneWidget,
    );
    await tester.tap(find.text('Sleep'));
    await tester.pumpAndSettle();

    expect(find.text('No songs here yet.'), findsOneWidget);
  });
}
