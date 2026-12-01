import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/stores.dart';

const supportedLanguageCodes = ['ta', 'en', 'hi'];

/// The chosen app language; null until picked on the Welcome screen.
class LocaleController extends Notifier<Locale?> {
  static const _key = 'locale';

  @override
  Locale? build() {
    final code = ref.watch(storeProvider(StoreName.settings)).read(_key);
    return code == null ? null : Locale(code);
  }

  Future<void> select(String languageCode) async {
    await ref.read(storeProvider(StoreName.settings)).write(_key, languageCode);
    state = Locale(languageCode);
  }
}

final localeControllerProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);
