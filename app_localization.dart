import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import 'app_translations.dart';

extension Localization on BuildContext {
  String tr(String key) {
    final languageCode = read<LanguageProvider>().languageCode;
    return AppTranslations.translate(key, languageCode);
  }

  String trWithLanguage(String key, String languageCode) {
    return AppTranslations.translate(key, languageCode);
  }

  /// Translate category names
  String trCategory(String categoryName) {
    if (categoryName == 'All') return tr('all');
    if (categoryName == 'Marble') return tr('marble');
    if (categoryName == 'Granite') return tr('granite');
    if (categoryName == 'Limestone') return tr('limestone');
    if (categoryName == 'Travertine') return tr('travertine');
    return categoryName;
  }

  /// Translate color names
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

  /// Translate sort option names
  String trSortOption(String sortOption) {
    if (sortOption == 'Newest') return tr('newest');
    if (sortOption == 'Name (A-Z)') return tr('name_a_z');
    if (sortOption == 'Name (Z-A)') return tr('name_z_a');
    return sortOption;
  }
}
