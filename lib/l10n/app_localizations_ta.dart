// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'தாய் இசை';

  @override
  String get welcomeTitle => 'வணக்கம்';

  @override
  String get chooseLanguage => 'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get welcomeSpoken =>
      'வணக்கம். அமைதியான இசையைக் கேட்க பெரிய பச்சை பொத்தானைத் தொடவும்.';

  @override
  String get loginTitle => 'உள்நுழைக';

  @override
  String get phoneNumber => 'தொலைபேசி எண்';

  @override
  String get sendCode => 'குறியீட்டை அனுப்பு';

  @override
  String get enterCode => '6 இலக்க குறியீட்டை உள்ளிடவும்';

  @override
  String get verify => 'உறுதிசெய்';

  @override
  String get continueAsGuest => 'தொலைபேசி எண் இல்லாமல் தொடரவும்';

  @override
  String get phoneLoginUnavailable => 'தொலைபேசி உள்நுழைவு விரைவில் வரும்.';

  @override
  String get ngoHelp => 'NGO பணியாளர் உங்களுக்கு உதவுவார்.';

  @override
  String get prefsMoodsQuestion => 'உங்களுக்கு எந்த இசை பிடிக்கும்?';

  @override
  String get prefsTrimesterQuestion =>
      'கர்ப்பத்தின் எந்த மாதத்தில் இருக்கிறீர்கள்?';

  @override
  String get trimester1 => 'மாதம் 1–3';

  @override
  String get trimester2 => 'மாதம் 4–6';

  @override
  String get trimester3 => 'மாதம் 7–9';

  @override
  String get next => 'அடுத்து';

  @override
  String get skip => 'தவிர்';

  @override
  String get done => 'முடிந்தது';

  @override
  String get playCalmMusic => 'அமைதியான இசை';

  @override
  String get moodCalm => 'அமைதி';

  @override
  String get moodSleep => 'தூக்கம்';

  @override
  String get moodMorning => 'காலை';

  @override
  String get moodDevotional => 'பக்தி';

  @override
  String get myDownloads => 'என் பாடல்கள்';

  @override
  String get sendToDevice => 'சாதனத்திற்கு அனுப்பு';

  @override
  String get nowPlaying => 'இப்போது ஒலிக்கிறது';

  @override
  String get howDoYouFeel => 'நீங்கள் எப்படி உணர்கிறீர்கள்?';

  @override
  String get thankYou => 'நன்றி!';

  @override
  String get playAll => 'அனைத்தையும் இயக்கு';

  @override
  String get downloadAll => 'அனைத்தையும் சேமி';

  @override
  String get deleteDownload => 'நீக்கு';

  @override
  String get noDownloads =>
      'இன்னும் சேமித்த பாடல்கள் இல்லை. இணையம் இருக்கும்போது பாடலின் அருகிலுள்ள அம்புக்குறியைத் தொடவும்.';

  @override
  String get noSongs => 'இங்கே இன்னும் பாடல்கள் இல்லை.';

  @override
  String get offlineBanner => 'இணையம் இல்லை – சேமித்த பாடல்கள் ஒலிக்கும்';

  @override
  String get loadError => 'பாடல்களை ஏற்ற முடியவில்லை.';

  @override
  String get retry => 'மீண்டும் முயற்சி';

  @override
  String get playbackError =>
      'இந்தப் பாடலுக்கு இணையம் தேவை. இணையம் இருக்கும்போது சேமிக்கவும்.';

  @override
  String get deviceComingSoon =>
      'இசைக் கருவி வந்தவுடன் பாடல்களை அனுப்பும் வசதி தயாராகும்.';

  @override
  String get deviceStep1 =>
      'நீல விளக்கு மின்னும் வரை கருவியின் புளூடூத் பொத்தானை அழுத்திப் பிடிக்கவும்.';

  @override
  String get deviceStep2 =>
      'உங்கள் தொலைபேசி கருவியைக் கண்டுபிடித்து அதன் பெயரைக் காட்டும்.';

  @override
  String get deviceStep3 =>
      'பாடல்களை அனுப்பு என்பதைத் தொடவும். புதிய பாடல்கள் மட்டுமே அனுப்பப்படும்.';

  @override
  String get deviceStep4 => 'முடிந்ததும் கருவி ஒரு மணி ஓசையை ஒலிக்கும்.';

  @override
  String get volume => 'ஒலியளவு';

  @override
  String get changeLanguage => 'மொழி';

  @override
  String get listenGuide => 'உதவியைக் கேளுங்கள்';

  @override
  String get homeSpokenGuide =>
      'அமைதியான இசைக்கு பெரிய பொத்தானைத் தொடவும். அல்லது உங்கள் மனநிலைக்கான படத்தைத் தொடவும்.';

  @override
  String get favourite => 'பிடித்தது';

  @override
  String get saveForOffline => 'சேமி';

  @override
  String get feedbackHappy => 'மகிழ்ச்சி';

  @override
  String get feedbackCalm => 'அமைதி';

  @override
  String get feedbackOkay => 'பரவாயில்லை';

  @override
  String get feedbackSad => 'சரியில்லை';

  @override
  String storageUsed(int count, String size) {
    return '$count பாடல்கள் · $size MB';
  }
}
