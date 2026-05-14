import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

class LanguageMenu extends StatelessWidget {
  const LanguageMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, _) {
        return PopupMenuButton<String>(
          onSelected: (value) {
            languageProvider.setLanguage(value);
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'en',
              child: Text('English'),
            ),
            const PopupMenuItem<String>(
              value: 'ar',
              child: Text('العربية'),
            ),
            const PopupMenuItem<String>(
              value: 'he',
              child: Text('עברית'),
            ),
          ],
          child: Icon(
            Icons.language,
            color: Theme.of(context).appBarTheme.iconTheme?.color,
          ),
        );
      },
    );
  }
}
