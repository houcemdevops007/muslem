import 'package:flutter/material.dart';

import '../../core/content.dart';
import '../../core/format.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../adhkar/adhkar_screen.dart';
import '../hijri/hijri.dart';
import '../hijri/hijri_screen.dart';
import '../prayer/prayer_service.dart';
import '../prayer/prayer_widgets.dart';
import '../qibla/qibla_screen.dart';
import '../quran/surah_reader_screen.dart';
import '../tasbih/tasbih_screen.dart';

/// Index des onglets de la navigation basse.
abstract final class Tabs {
  static const quran = 1;
  static const prayer = 2;
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = AppScope.of(context);
    final fmt = Fmt.of(context);
    final now = DateTime.now();
    final hijri = hijriFor(now, offset: settings.hijriOffset);

    void push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(l.greeting, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(fmt.longDate(now), style: Theme.of(context).textTheme.bodyMedium),
          Text(formatHijri(hijri, l, fmt),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: MuslemColors.gold)),
          const SizedBox(height: 16),
          const NextPrayerCard(),
          if (settings.hasLocation) ...[
            const SizedBox(height: 12),
            InkWell(
              onTap: () => onOpenTab(Tabs.prayer),
              borderRadius: BorderRadius.circular(16),
              child: PrayerTimesList(
                day: PrayerService.fromSettings(settings).day(now),
                highlight: PrayerService.fromSettings(settings).next(now).name,
              ),
            ),
          ],
          SectionTitle(l.quickAccess),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.85,
            children: [
              _QuickAction(icon: Icons.explore_outlined, label: l.moduleQibla, onTap: () => push(const QiblaScreen())),
              _QuickAction(icon: Icons.touch_app_outlined, label: l.moduleTasbih, onTap: () => push(const TasbihScreen())),
              _QuickAction(icon: Icons.calendar_month_outlined, label: l.moduleHijri, onTap: () => push(const HijriScreen())),
              _QuickAction(
                icon: Icons.volunteer_activism_outlined,
                label: l.moduleDouaa,
                onTap: () => push(const AdhkarScreen(initialDouaa: true, standalone: true)),
              ),
            ],
          ),
          if (settings.lastSurah != null) ...[
            SectionTitle(l.continueReading),
            _ContinueReading(surah: settings.lastSurah!, verse: settings.lastVerse),
          ],
          SectionTitle(l.verseOfTheDay),
          const _VerseOfTheDay(),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: scheme.primary, size: 28),
              const SizedBox(height: 6),
              Text(label, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContinueReading extends StatelessWidget {
  const _ContinueReading({required this.surah, required this.verse});
  final int surah;
  final int verse;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    return FutureBuilder<QuranData>(
      future: content.quran(),
      builder: (context, snap) => futureState(snap, errorText: l.loadError, (q) {
        final s = q.surah(surah);
        return Card(
          child: ListTile(
            leading: const Icon(Icons.bookmark_outline, color: MuslemColors.gold),
            title: ArabicContent(s.name, fontSize: 22, textAlign: TextAlign.start, height: 1.4),
            subtitle: Text(l.verseReference(fmt.number(surah), fmt.number(verse))),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SurahReaderScreen(surahNumber: surah, initialVerse: verse)),
            ),
          ),
        );
      }),
    );
  }
}

class _VerseOfTheDay extends StatelessWidget {
  const _VerseOfTheDay();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final settings = AppScope.of(context);
    final now = DateTime.now();
    final dayIndex = now.difference(DateTime(2000)).inDays;
    return FutureBuilder<QuranData>(
      future: content.quran(),
      builder: (context, snap) => futureState(snap, errorText: l.loadError, (q) {
        // Choix déterministe : le même verset pour tout le monde un jour donné.
        final total = q.surahs.fold<int>(0, (a, s) => a + s.verses.length);
        var k = (dayIndex * 97) % total;
        var s = 0;
        while (k >= q.surahs[s].verses.length) {
          k -= q.surahs[s].verses.length;
          s++;
        }
        final surah = q.surahs[s];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ArabicContent(
                  surah.verses[k],
                  fontFamily: MuslemFonts.quran,
                  fontSize: settings.quranFontSize - 4,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    '${surah.name} • ${fmt.number(k + 1)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: MuslemColors.gold, fontFamily: MuslemFonts.arabicUi),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
