import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/device_sync/presentation/send_to_device_screen.dart';
import '../features/downloads/presentation/downloads_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/library/domain/mood.dart';
import '../features/library/presentation/mood_songs_screen.dart';
import '../features/onboarding/presentation/language_screen.dart';
import '../features/onboarding/presentation/locale_controller.dart';
import '../features/player/presentation/now_playing_screen.dart';
import '../features/preferences/presentation/preferences_controller.dart';
import '../features/preferences/presentation/preferences_screen.dart';

abstract final class Routes {
  static const welcome = '/welcome';
  static const login = '/login';
  static const preferences = '/preferences';
  static const home = '/';
  static const player = '/player';
  static const downloads = '/downloads';
  static const device = '/device';
  static String mood(Mood mood) => '/mood/${mood.name}';
}

/// Journey 1 order: language → sign in → picture questions → home.
/// Returns the onboarding step still missing, or null when finished.
@visibleForTesting
String? pendingOnboardingStep({
  required bool hasLocale,
  required bool signedIn,
  required bool hasPreferences,
}) {
  if (!hasLocale) return Routes.welcome;
  if (!signedIn) return Routes.login;
  if (!hasPreferences) return Routes.preferences;
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever onboarding state changes.
  final refresh = ValueNotifier(0);
  void bump(_, _) => refresh.value++;
  ref
    ..listen(localeControllerProvider, bump)
    ..listen(authControllerProvider, bump)
    ..listen(preferencesControllerProvider, bump)
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final step = pendingOnboardingStep(
        hasLocale: ref.read(localeControllerProvider) != null,
        signedIn: ref.read(authControllerProvider) != null,
        hasPreferences: ref.read(preferencesControllerProvider) != null,
      );
      if (step != null) {
        // The language screen is always reachable so she can change language.
        return location == step || location == Routes.welcome ? null : step;
      }
      if (location == Routes.login || location == Routes.preferences) {
        return Routes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: Routes.welcome, builder: (_, _) => const LanguageScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: Routes.preferences,
        builder: (_, _) => const PreferencesScreen(),
      ),
      GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: '/mood/:mood',
        builder: (_, state) =>
            MoodSongsScreen(mood: Mood.parse(state.pathParameters['mood'])),
      ),
      GoRoute(path: Routes.player, builder: (_, _) => const NowPlayingScreen()),
      GoRoute(
        path: Routes.downloads,
        builder: (_, _) => const DownloadsScreen(),
      ),
      GoRoute(
        path: Routes.device,
        builder: (_, _) => const SendToDeviceScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
