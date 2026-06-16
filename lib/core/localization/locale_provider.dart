import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Manages app locale/language with runtime switching and persistence.
///
/// Usage:
/// ```dart
/// context.read<LocaleProvider>().setLocale(const Locale('ar'));
/// ```
class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  bool get isArabic => _locale.languageCode == 'ar';

  /// BCP-47 tag used as the `Accept-Language` header value.
  /// Produces strings such as `ar-KW`, `en-US`, `ar`, `en`.
  String get acceptLanguage {
    final tag = _locale.toLanguageTag(); // e.g. "en" or "en-US"
    return tag;
  }

  /// Load persisted locale on startup.
  Future<void> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(AppConstants.localeKey) ?? AppConstants.defaultLocale;
    _locale = Locale(code);
    notifyListeners();
  }

  /// Set locale by language code (e.g. 'en', 'ar').
  Future<void> setLocale(Locale locale) async {
    if (!AppConstants.supportedLocales.contains(locale.languageCode)) return;
    if (_locale == locale) return;
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.localeKey, locale.languageCode);
    notifyListeners();
  }

  /// Toggle between English and Arabic.
  Future<void> toggleLocale() async {
    final next = isArabic ? const Locale('en') : const Locale('ar');
    await setLocale(next);
  }
}
