// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Thaai Isai';

  @override
  String get welcomeTitle => 'Welcome';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get welcomeSpoken =>
      'Welcome. Tap the big green button to listen to calming music.';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get sendCode => 'Send code';

  @override
  String get enterCode => 'Enter the 6-digit code';

  @override
  String get verify => 'Confirm';

  @override
  String get continueAsGuest => 'Continue without phone number';

  @override
  String get phoneLoginUnavailable => 'Phone sign-in will be available soon.';

  @override
  String get ngoHelp => 'An NGO worker can help you sign in.';

  @override
  String get prefsMoodsQuestion => 'What music do you like?';

  @override
  String get prefsTrimesterQuestion => 'Which month of pregnancy are you in?';

  @override
  String get trimester1 => 'Months 1–3';

  @override
  String get trimester2 => 'Months 4–6';

  @override
  String get trimester3 => 'Months 7–9';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get done => 'Done';

  @override
  String get playCalmMusic => 'Play calm music';

  @override
  String get moodCalm => 'Calm';

  @override
  String get moodSleep => 'Sleep';

  @override
  String get moodMorning => 'Morning';

  @override
  String get moodDevotional => 'Devotional';

  @override
  String get myDownloads => 'My Downloads';

  @override
  String get sendToDevice => 'Send to Device';

  @override
  String get nowPlaying => 'Now Playing';

  @override
  String get howDoYouFeel => 'How do you feel?';

  @override
  String get thankYou => 'Thank you!';

  @override
  String get playAll => 'Play all';

  @override
  String get downloadAll => 'Save all for offline';

  @override
  String get deleteDownload => 'Remove';

  @override
  String get noDownloads =>
      'No saved songs yet. When you have internet, tap the arrow next to a song to save it.';

  @override
  String get noSongs => 'No songs here yet.';

  @override
  String get offlineBanner => 'No internet – your saved songs still play';

  @override
  String get loadError => 'Could not load songs.';

  @override
  String get retry => 'Try again';

  @override
  String get playbackError =>
      'This song needs internet. Save it when you are online.';

  @override
  String get deviceComingSoon =>
      'Sending songs to the music player will be ready when the device arrives.';

  @override
  String get deviceStep1 =>
      'Hold the Bluetooth button on the device until the blue light blinks.';

  @override
  String get deviceStep2 => 'Your phone finds the device and shows its name.';

  @override
  String get deviceStep3 => 'Tap Send songs. Only new songs are sent.';

  @override
  String get deviceStep4 => 'The device plays a chime when it is done.';

  @override
  String get volume => 'Volume';

  @override
  String get changeLanguage => 'Language';

  @override
  String get listenGuide => 'Listen to help';

  @override
  String get homeSpokenGuide =>
      'Tap the big button to play calm music. Or tap a picture for your mood.';

  @override
  String get favourite => 'Favourite';

  @override
  String get saveForOffline => 'Save for offline';

  @override
  String get feedbackHappy => 'Happy';

  @override
  String get feedbackCalm => 'Calm';

  @override
  String get feedbackOkay => 'Okay';

  @override
  String get feedbackSad => 'Not good';

  @override
  String storageUsed(int count, String size) {
    return '$count songs · $size MB';
  }
}
