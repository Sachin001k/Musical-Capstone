import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Thaai Isai'**
  String get appTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeTitle;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @welcomeSpoken.
  ///
  /// In en, this message translates to:
  /// **'Welcome. Tap the big green button to listen to calming music.'**
  String get welcomeSpoken;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get enterCode;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get verify;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue without phone number'**
  String get continueAsGuest;

  /// No description provided for @phoneLoginUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Phone sign-in will be available soon.'**
  String get phoneLoginUnavailable;

  /// No description provided for @ngoHelp.
  ///
  /// In en, this message translates to:
  /// **'An NGO worker can help you sign in.'**
  String get ngoHelp;

  /// No description provided for @prefsMoodsQuestion.
  ///
  /// In en, this message translates to:
  /// **'What music do you like?'**
  String get prefsMoodsQuestion;

  /// No description provided for @prefsTrimesterQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which month of pregnancy are you in?'**
  String get prefsTrimesterQuestion;

  /// No description provided for @trimester1.
  ///
  /// In en, this message translates to:
  /// **'Months 1–3'**
  String get trimester1;

  /// No description provided for @trimester2.
  ///
  /// In en, this message translates to:
  /// **'Months 4–6'**
  String get trimester2;

  /// No description provided for @trimester3.
  ///
  /// In en, this message translates to:
  /// **'Months 7–9'**
  String get trimester3;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @playCalmMusic.
  ///
  /// In en, this message translates to:
  /// **'Play calm music'**
  String get playCalmMusic;

  /// No description provided for @moodCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get moodCalm;

  /// No description provided for @moodSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get moodSleep;

  /// No description provided for @moodMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get moodMorning;

  /// No description provided for @moodDevotional.
  ///
  /// In en, this message translates to:
  /// **'Devotional'**
  String get moodDevotional;

  /// No description provided for @myDownloads.
  ///
  /// In en, this message translates to:
  /// **'My Downloads'**
  String get myDownloads;

  /// No description provided for @sendToDevice.
  ///
  /// In en, this message translates to:
  /// **'Send to Device'**
  String get sendToDevice;

  /// No description provided for @nowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now Playing'**
  String get nowPlaying;

  /// No description provided for @howDoYouFeel.
  ///
  /// In en, this message translates to:
  /// **'How do you feel?'**
  String get howDoYouFeel;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get thankYou;

  /// No description provided for @playAll.
  ///
  /// In en, this message translates to:
  /// **'Play all'**
  String get playAll;

  /// No description provided for @downloadAll.
  ///
  /// In en, this message translates to:
  /// **'Save all for offline'**
  String get downloadAll;

  /// No description provided for @deleteDownload.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get deleteDownload;

  /// No description provided for @noDownloads.
  ///
  /// In en, this message translates to:
  /// **'No saved songs yet. When you have internet, tap the arrow next to a song to save it.'**
  String get noDownloads;

  /// No description provided for @noSongs.
  ///
  /// In en, this message translates to:
  /// **'No songs here yet.'**
  String get noSongs;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'No internet – your saved songs still play'**
  String get offlineBanner;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load songs.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @playbackError.
  ///
  /// In en, this message translates to:
  /// **'This song needs internet. Save it when you are online.'**
  String get playbackError;

  /// No description provided for @deviceComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Sending songs to the music player will be ready when the device arrives.'**
  String get deviceComingSoon;

  /// No description provided for @deviceStep1.
  ///
  /// In en, this message translates to:
  /// **'Hold the Bluetooth button on the device until the blue light blinks.'**
  String get deviceStep1;

  /// No description provided for @deviceStep2.
  ///
  /// In en, this message translates to:
  /// **'Your phone finds the device and shows its name.'**
  String get deviceStep2;

  /// No description provided for @deviceStep3.
  ///
  /// In en, this message translates to:
  /// **'Tap Send songs. Only new songs are sent.'**
  String get deviceStep3;

  /// No description provided for @deviceStep4.
  ///
  /// In en, this message translates to:
  /// **'The device plays a chime when it is done.'**
  String get deviceStep4;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get changeLanguage;

  /// No description provided for @listenGuide.
  ///
  /// In en, this message translates to:
  /// **'Listen to help'**
  String get listenGuide;

  /// No description provided for @homeSpokenGuide.
  ///
  /// In en, this message translates to:
  /// **'Tap the big button to play calm music. Or tap a picture for your mood.'**
  String get homeSpokenGuide;

  /// No description provided for @favourite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get favourite;

  /// No description provided for @saveForOffline.
  ///
  /// In en, this message translates to:
  /// **'Save for offline'**
  String get saveForOffline;

  /// No description provided for @feedbackHappy.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get feedbackHappy;

  /// No description provided for @feedbackCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get feedbackCalm;

  /// No description provided for @feedbackOkay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get feedbackOkay;

  /// No description provided for @feedbackSad.
  ///
  /// In en, this message translates to:
  /// **'Not good'**
  String get feedbackSad;

  /// No description provided for @storageUsed.
  ///
  /// In en, this message translates to:
  /// **'{count} songs · {size} MB'**
  String storageUsed(int count, String size);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
