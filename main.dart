import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'models/stone.dart';
import 'models/project.dart';
import 'providers/stones_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/stone_details_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/add_stone_screen.dart';
import 'screens/compare_screen.dart';
import 'screens/suppliers_screen.dart';
import 'providers/suppliers_provider.dart';
import 'screens/projects_screen.dart';
import 'screens/project_details_screen.dart';
import 'localization/app_localizations.dart';
import 'theme/app_theme.dart';


void main() {
  runApp(const StoneArtApp());
}

class StoneArtApp extends StatelessWidget {
  const StoneArtApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StonesProvider()),
        ChangeNotifierProvider(create: (_) => SuppliersProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, _) {
          return MaterialApp(
            title: 'StoneArt Catalog',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const SplashScreen(),
            routes: {
              '/home': (context) => const HomeScreen(),
              '/favorites': (context) => const FavoritesScreen(),
              '/compare': (context) => const CompareScreen(),
              '/suppliers': (context) => const SuppliersScreen(),
              '/projects': (context) => const ProjectsScreen(),
              '/add-stone': (context) {
                final stone = ModalRoute.of(context)?.settings.arguments as Stone?;
                return AddStoneScreen(stoneToEdit: stone);
              },
              '/stone-details': (context) {
                final stone = ModalRoute.of(context)!.settings.arguments as Stone;
                return StoneDetailsScreen(stone: stone);
              },
              '/project-details': (context) {
                final project = ModalRoute.of(context)!.settings.arguments as Project;
                return ProjectDetailsScreen(project: project);
              },
            },
            locale: languageProvider.locale,
            supportedLocales: const [
              Locale('en'),
              Locale('ar'),
              Locale('he'),
            ],
            localizationsDelegates: [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              AppLocalizations.delegate,
            ],
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
