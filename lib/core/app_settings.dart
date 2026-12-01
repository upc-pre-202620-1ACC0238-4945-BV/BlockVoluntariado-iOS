import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted UI settings: defaults to English (en_US) and switches to Spanish (es_419).
class AppSettings extends ChangeNotifier {
  static const _keyLanguage = 'bv_language_code';
  static const _keyDarkMode = 'bv_dark_mode';

  String _languageCode = 'en';
  bool _darkMode = false;

  String get languageCode => _languageCode;
  bool get isSpanish => _languageCode == 'es';
  bool get isDarkMode => _darkMode;

  Locale get locale => _languageCode == 'es'
      ? const Locale('es', '419')
      : const Locale('en', 'US');

  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _languageCode = prefs.getString(_keyLanguage) ?? 'en';
      _darkMode = prefs.getBool(_keyDarkMode) ?? false;
    } catch (_) {}
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    _languageCode = _languageCode == 'en' ? 'es' : 'en';
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLanguage, _languageCode);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyDarkMode, _darkMode);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> toggleDarkMode() => setDarkMode(!_darkMode);

  /// Returns [en] by default (en_US) or [es] when switched to Spanish (es_419).
  String t(String en, String es) => isSpanish ? es : en;
}
