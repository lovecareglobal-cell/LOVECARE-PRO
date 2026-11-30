import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Global language service - compatible with existing main.dart:
//   LanguageService.instance.load()
//   LanguageService.instance.locale
//   LanguageService.supportedLocales
//   LanguageService.languageNames
//   LanguageService.instance.setLanguage('fr')
class LanguageService extends ChangeNotifier {
  LanguageService._();
  static final LanguageService instance = LanguageService._();

  String _code = 'en';
  String get code => _code;
  Locale get locale => Locale(_code);

  static const Map<String, String> languageNames = {
    'en': 'English',
    'fr': 'Français',
    'es': 'Español',
    'pt': 'Português',
    'de': 'Deutsch',
    'ar': 'العربية',
    'zh': '中文',
    'hi': 'हिन्दी',
    'sw': 'Kiswahili',
    'tw': 'Twi',
  };

  static List<Locale> get supportedLocales =>
      languageNames.keys.map((c) => Locale(c)).toList();

  static const List<String> supportedCodes = [
    'en','fr','es','pt','de','ar','zh','hi','sw','tw',
  ];

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('app_language') ?? 'en';
      if (languageNames.containsKey(saved)) _code = saved;
    } catch (_) {}
  }

  Future<void> setLanguage(String code) async {
    if (!languageNames.containsKey(code)) return;
    if (_code == code) return;
    _code = code;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_language', code);
    } catch (_) {}
  }
}
