import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/settings.dart';
import 'core/theme.dart';
import 'features/onboarding/language_screen.dart';
import 'features/shell/home_shell.dart';
import 'l10n/gen/app_localizations.dart';

class MuslemApp extends StatelessWidget {
  const MuslemApp({super.key, required this.settings});
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      settings: settings,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final arabic = settings.isArabic;
          return MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appName,
            debugShowCheckedModeBanner: false,
            // La langue choisie pilote la direction (LTR/RTL) de toute l'interface.
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: buildTheme(brightness: Brightness.light, arabicUi: arabic),
            darkTheme: buildTheme(brightness: Brightness.dark, arabicUi: arabic),
            themeMode: settings.themeMode,
            home: settings.languageCode == null ? const LanguageScreen() : const HomeShell(),
          );
        },
      ),
    );
  }
}
