import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import 'app_translations.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  String tr(String key) {
    return AppTranslations.translate(key, locale.languageCode);
  }

  String trCategory(String categoryName) {
    // Same logic as extension
    if (categoryName == 'All') return tr('all');
    if (categoryName == 'Marble') return tr('marble');
    if (categoryName == 'Granite') return tr('granite');
    if (categoryName == 'Limestone') return tr('limestone');
    if (categoryName == 'Travertine') return tr('travertine');
    return categoryName;
  }

  String trColor(String colorName) {
    if (colorName == 'All') return tr('all');
    if (colorName == 'White') return tr('white_color');
    if (colorName == 'Black') return tr('black_color');
    if (colorName == 'Grey') return tr('grey_color');
    if (colorName == 'Beige') return tr('beige_color');
    if (colorName == 'Red') return tr('red_color');
    if (colorName == 'Blue') return tr('blue_color');
    if (colorName == 'Green') return tr('green_color');
    if (colorName == 'Other') return tr('other_color');
    return colorName;
  }

  String trSortOption(String sortOption) {
    if (sortOption == 'Newest') return tr('newest');
    if (sortOption == 'Name (A-Z)') return tr('name_a_z');
    if (sortOption == 'Name (Z-A)') return tr('name_z_a');
    return sortOption;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar', 'he'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    // Use LanguageProvider locale if available, else passed locale
return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
