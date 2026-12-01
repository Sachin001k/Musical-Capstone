import '../../../l10n/app_localizations.dart';
import '../domain/mood.dart';

extension MoodLabel on Mood {
  String label(AppLocalizations l10n) => switch (this) {
    Mood.calm => l10n.moodCalm,
    Mood.sleep => l10n.moodSleep,
    Mood.morning => l10n.moodMorning,
    Mood.devotional => l10n.moodDevotional,
  };
}
