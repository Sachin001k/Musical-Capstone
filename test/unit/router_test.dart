import 'package:flutter_test/flutter_test.dart';
import 'package:musical_capstone/app/router.dart';

void main() {
  test('onboarding goes language → login → preferences → done', () {
    expect(
      pendingOnboardingStep(
        hasLocale: false,
        signedIn: false,
        hasPreferences: false,
      ),
      Routes.welcome,
    );
    expect(
      pendingOnboardingStep(
        hasLocale: true,
        signedIn: false,
        hasPreferences: false,
      ),
      Routes.login,
    );
    expect(
      pendingOnboardingStep(
        hasLocale: true,
        signedIn: true,
        hasPreferences: false,
      ),
      Routes.preferences,
    );
    expect(
      pendingOnboardingStep(
        hasLocale: true,
        signedIn: true,
        hasPreferences: true,
      ),
      isNull,
    );
  });
}
