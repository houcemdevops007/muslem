import 'package:flutter/material.dart';

import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// Premier lancement : choix de la langue de l'interface. Modifiable ensuite dans les paramètres.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = AppScope.of(context);
    return Scaffold(
      backgroundColor: MuslemColors.emeraldDark,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: GeometricPattern(color: MuslemColors.gold.withValues(alpha: 0.10))),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.appName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: MuslemFonts.latinUi,
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 6,
                      color: MuslemColors.gold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Les deux slogans restent visibles quelle que soit la langue du système.
                  Text(
                    l.sloganFr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: MuslemFonts.latinUi, fontSize: 15, color: MuslemColors.ivory),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.sloganAr,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(fontFamily: MuslemFonts.arabicUi, fontSize: 17, color: MuslemColors.ivory),
                  ),
                  const SizedBox(height: 48),
                  _LanguageButton(label: l.languageFrench, onTap: () => settings.setLanguage('fr')),
                  const SizedBox(height: 16),
                  _LanguageButton(
                    label: l.languageArabic,
                    fontFamily: MuslemFonts.arabicUi,
                    onTap: () => settings.setLanguage('ar'),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    l.freeForAllBilingual,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: MuslemColors.ivory.withValues(alpha: 0.8), fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.label, required this.onTap, this.fontFamily = MuslemFonts.latinUi});
  final String label;
  final VoidCallback onTap;
  final String fontFamily;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: MuslemColors.gold,
        foregroundColor: MuslemColors.night,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: onTap,
      child: Text(label, style: TextStyle(fontFamily: fontFamily, fontSize: 20, fontWeight: FontWeight.w600)),
    );
  }
}
