import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cache/hive_service.dart';
import '../constants/app_constants.dart';

/// Drives the app's current [Locale]. Defaults to whatever was picked on the
/// language-select screen (persisted in Hive) so language choice survives
/// app restarts, and can be changed anytime from Settings per the spec.
class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(Locale(HiveService.languageCode ?? 'en'));

  Future<void> setLocale(String languageCode) async {
    if (!AppConstants.supportedLanguages.contains(languageCode)) return;
    await HiveService.setLanguageCode(languageCode);
    state = Locale(languageCode);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) => LocaleNotifier());

/// Whether the user has completed the first-run language-selection screen.
final hasSeenLanguageSelectProvider = StateProvider<bool>((ref) => HiveService.hasSeenLanguageSelect);
