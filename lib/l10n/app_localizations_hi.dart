// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Thaai Isai';

  @override
  String get welcomeTitle => 'नमस्ते';

  @override
  String get chooseLanguage => 'अपनी भाषा चुनें';

  @override
  String get welcomeSpoken =>
      'नमस्ते। शांत संगीत सुनने के लिए बड़ा हरा बटन दबाएँ।';

  @override
  String get loginTitle => 'साइन इन करें';

  @override
  String get phoneNumber => 'फ़ोन नंबर';

  @override
  String get sendCode => 'कोड भेजें';

  @override
  String get enterCode => '6 अंकों का कोड डालें';

  @override
  String get verify => 'पुष्टि करें';

  @override
  String get continueAsGuest => 'फ़ोन नंबर के बिना आगे बढ़ें';

  @override
  String get phoneLoginUnavailable => 'फ़ोन साइन-इन जल्द उपलब्ध होगा।';

  @override
  String get ngoHelp => 'NGO कार्यकर्ता आपकी मदद करेंगे।';

  @override
  String get prefsMoodsQuestion => 'आपको कौन सा संगीत पसंद है?';

  @override
  String get prefsTrimesterQuestion => 'आप गर्भावस्था के किस महीने में हैं?';

  @override
  String get trimester1 => 'महीने 1–3';

  @override
  String get trimester2 => 'महीने 4–6';

  @override
  String get trimester3 => 'महीने 7–9';

  @override
  String get next => 'आगे';

  @override
  String get skip => 'छोड़ें';

  @override
  String get done => 'हो गया';

  @override
  String get playCalmMusic => 'शांत संगीत';

  @override
  String get moodCalm => 'शांत';

  @override
  String get moodSleep => 'नींद';

  @override
  String get moodMorning => 'सुबह';

  @override
  String get moodDevotional => 'भक्ति';

  @override
  String get myDownloads => 'मेरे डाउनलोड';

  @override
  String get sendToDevice => 'डिवाइस पर भेजें';

  @override
  String get nowPlaying => 'अभी चल रहा है';

  @override
  String get howDoYouFeel => 'आप कैसा महसूस कर रही हैं?';

  @override
  String get thankYou => 'धन्यवाद!';

  @override
  String get playAll => 'सभी चलाएँ';

  @override
  String get downloadAll => 'सभी सहेजें';

  @override
  String get deleteDownload => 'हटाएँ';

  @override
  String get noDownloads =>
      'अभी कोई सहेजा गीत नहीं है। इंटरनेट होने पर गीत के पास वाले तीर को दबाएँ।';

  @override
  String get noSongs => 'यहाँ अभी कोई गीत नहीं है।';

  @override
  String get offlineBanner => 'इंटरनेट नहीं – सहेजे गीत चलेंगे';

  @override
  String get loadError => 'गीत लोड नहीं हो सके।';

  @override
  String get retry => 'फिर से कोशिश करें';

  @override
  String get playbackError =>
      'इस गीत के लिए इंटरनेट चाहिए। ऑनलाइन होने पर सहेजें।';

  @override
  String get deviceComingSoon =>
      'संगीत डिवाइस आने पर गीत भेजने की सुविधा तैयार होगी।';

  @override
  String get deviceStep1 =>
      'नीली बत्ती टिमटिमाने तक डिवाइस का ब्लूटूथ बटन दबाकर रखें।';

  @override
  String get deviceStep2 => 'आपका फ़ोन डिवाइस ढूँढकर उसका नाम दिखाएगा।';

  @override
  String get deviceStep3 => 'गीत भेजें दबाएँ। केवल नए गीत भेजे जाएँगे।';

  @override
  String get deviceStep4 => 'पूरा होने पर डिवाइस एक घंटी बजाएगा।';

  @override
  String get volume => 'आवाज़';

  @override
  String get changeLanguage => 'भाषा';

  @override
  String get listenGuide => 'मदद सुनें';

  @override
  String get homeSpokenGuide =>
      'शांत संगीत के लिए बड़ा बटन दबाएँ। या अपने मन का चित्र दबाएँ।';

  @override
  String get favourite => 'पसंदीदा';

  @override
  String get saveForOffline => 'सहेजें';

  @override
  String get feedbackHappy => 'खुश';

  @override
  String get feedbackCalm => 'शांत';

  @override
  String get feedbackOkay => 'ठीक';

  @override
  String get feedbackSad => 'अच्छा नहीं';

  @override
  String storageUsed(int count, String size) {
    return '$count गीत · $size MB';
  }
}
