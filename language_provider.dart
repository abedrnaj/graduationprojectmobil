import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');
  Locale get locale => _locale;

  String get languageCode => _locale.languageCode;

  static const String _languageKey = 'app_language';

  LanguageProvider() {
    _loadLanguage();
  }

  void setLanguage(String languageCode) async {
    _locale = Locale(languageCode);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString(_languageKey) ?? 'en';
    _locale = Locale(savedLanguage);
    notifyListeners();
  }

  // Helper methods
  bool get isArabic => _locale.languageCode == 'ar';
  bool get isHebrew => _locale.languageCode == 'he';
  bool get isEnglish => _locale.languageCode == 'en';

  TextDirection get textDirection => isArabic || isHebrew ? TextDirection.rtl : TextDirection.ltr;
}
