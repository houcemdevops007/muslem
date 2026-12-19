import 'package:flutter/material.dart';

import '../../core/content.dart';
import '../../core/format.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../location/location_picker.dart';
import '../prayer/prayer_names.dart';
import '../prayer/reminders.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = AppScope.of(context);
    final fmt = Fmt.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.moduleSettings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionTitle(l.settingsLanguage),
          Card(
            child: Column(
              children: [
                RadioListTile<String>(
                  value: 'fr',
                  groupValue: s.languageCode,
                  title: Text(l.languageFrench),
                  onChanged: (v) => s.setLanguage(v!),
                ),
                RadioListTile<String>(
                  value: 'ar',
                  groupValue: s.languageCode,
                  title: Text(l.languageArabic),
                  onChanged: (v) => s.setLanguage(v!),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(l.settingsContentArabicOnly, style: Theme.of(context).textTheme.bodySmall),
          ),
          if (s.isArabic)
            SwitchListTile(
              title: Text(l.settingsArabicDigits),
              subtitle: Text(fmt.digits('0123456789')),
              value: s.arabicIndicDigits,
              onChanged: s.setArabicIndicDigits,
            ),

          SectionTitle(l.settingsAppearance),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(value: ThemeMode.system, label: Text(l.themeSystem)),
                  ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight)),
                  ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
                ],
                selected: {s.themeMode},
                onSelectionChanged: (v) => s.setThemeMode(v.first),
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.settingsQuranFontSize),
                  Slider(
                    value: s.quranFontSize,
                    min: 20,
                    max: 44,
                    divisions: 12,
                    label: fmt.number(s.quranFontSize.round()),
                    onChanged: s.setQuranFontSize,
                  ),
                  // Aperçu tiré du texte de la Fatiha (aucun texte coranique n'est saisi à la main).
                  const _QuranPreview(),
                ],
              ),
            ),
          ),

          SectionTitle(l.settingsPrayer),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(l.location),
                  subtitle: Text(s.hasLocation ? placeName(s, l) : l.locationNotSet),
                  onTap: () => showLocationPicker(context),
                ),
                ListTile(
                  leading: const Icon(Icons.calculate_outlined),
                  title: Text(l.calculationMethod),
                  trailing: DropdownButton<CalcMethod>(
                    value: s.calcMethod,
                    underline: const SizedBox.shrink(),
                    onChanged: (m) => s.setCalcMethod(m!),
                    items: [
                      for (final m in CalcMethod.values)
                        DropdownMenuItem(value: m, child: Text(calcMethodName(l, m))),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.wb_sunny_outlined),
                  title: Text(l.asrMethod),
                  trailing: DropdownButton<AsrMadhab>(
                    value: s.asrMadhab,
                    underline: const SizedBox.shrink(),
                    onChanged: (m) => s.setAsrMadhab(m!),
                    items: [
                      DropdownMenuItem(value: AsrMadhab.shafi, child: Text(l.asrStandard)),
                      DropdownMenuItem(value: AsrMadhab.hanafi, child: Text(l.asrHanafi)),
                    ],
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: Text(l.prayerReminders),
                  subtitle: Text(l.prayerRemindersHint),
                  value: s.prayerReminders,
                  onChanged: (v) async {
                    if (v && !await PrayerReminders.instance.requestPermission()) return;
                    await s.setPrayerReminders(v);
                  },
                ),
              ],
            ),
          ),

          SectionTitle(l.moduleHijri),
          Card(
            child: ListTile(
              leading: const Icon(Icons.tune),
              title: Text(l.hijriAdjustment),
              subtitle: Text(l.hijriAdjustmentHint),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l.decrease,
                    icon: const Icon(Icons.remove),
                    onPressed: s.hijriOffset > -2 ? () => s.setHijriOffset(s.hijriOffset - 1) : null,
                  ),
                  Text(fmt.digits(s.hijriOffset > 0 ? '+${s.hijriOffset}' : '${s.hijriOffset}')),
                  IconButton(
                    tooltip: l.increase,
                    icon: const Icon(Icons.add),
                    onPressed: s.hijriOffset < 2 ? () => s.setHijriOffset(s.hijriOffset + 1) : null,
                  ),
                ],
              ),
            ),
          ),

          SectionTitle(l.settingsPrivacy),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l.privacySummary),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuranPreview extends StatelessWidget {
  const _QuranPreview();

  @override
  Widget build(BuildContext context) {
    final size = AppScope.of(context).quranFontSize;
    return FutureBuilder<QuranData>(
      future: content.quran(),
      builder: (context, snap) => snap.hasData
          ? ArabicContent(snap.data!.surah(1).verses[1], fontFamily: MuslemFonts.quran, fontSize: size, textAlign: TextAlign.center)
          : const SizedBox(height: 48),
    );
  }
}
