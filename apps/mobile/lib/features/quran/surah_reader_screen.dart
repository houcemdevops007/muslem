import 'package:flutter/material.dart';

import '../../core/content.dart';
import '../../core/format.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// Lecture d'une sourate, texte arabe uniquement, tel que livré par la source.
class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({super.key, required this.surahNumber, this.initialVerse = 1});
  final int surahNumber;
  final int initialVerse;

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  final _centerKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppScope.read(context).setLastRead(widget.surahNumber, widget.initialVerse);
    });
  }

  void _bookmark(int verse) {
    final l = AppLocalizations.of(context);
    AppScope.read(context).setLastRead(widget.surahNumber, verse);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.bookmarkSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = AppScope.of(context);
    final fmt = Fmt.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.moduleQuran)),
      body: FutureBuilder<QuranData>(
        future: content.quran(),
        builder: (context, snap) => futureState(snap, errorText: l.loadError, (q) {
          final surah = q.surah(widget.surahNumber);
          final start = widget.initialVerse.clamp(1, surah.verses.length);
          final showBasmala = surah.number != 1 && surah.number != 9;

          Widget verse(int n) => _VerseTile(
                text: surah.verses[n - 1],
                number: n,
                fontSize: settings.quranFontSize,
                onLongPress: () => _bookmark(n),
              );

          final header = _Header(
            surah: surah,
            basmala: showBasmala ? q.surah(1).verses.first : null,
            info: l.surahInfo(surah.isMeccan ? l.meccan : l.medinan, fmt.number(surah.verses.length)),
          );
          final footer = SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l.longPressToBookmark, textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ),
          );

          if (start == 1) {
            return CustomScrollView(slivers: [
              SliverToBoxAdapter(child: header),
              SliverList.builder(itemCount: surah.verses.length, itemBuilder: (_, i) => verse(i + 1)),
              footer,
            ]);
          }

          // Reprise de lecture : deux listes de part et d'autre du verset, l'écran s'ouvre dessus.
          // La liste du haut se construit vers le haut : verset précédent d'abord, en-tête en dernier.
          return CustomScrollView(
            center: _centerKey,
            slivers: [
              SliverList.builder(
                itemCount: start,
                itemBuilder: (_, i) => i < start - 1 ? verse(start - 1 - i) : header,
              ),
              SliverList.builder(
                key: _centerKey,
                itemCount: surah.verses.length - start + 1,
                itemBuilder: (_, i) => verse(start + i),
              ),
              footer,
            ],
          );
        }),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.surah, required this.basmala, required this.info});
  final Surah surah;
  final String? basmala;
  final String info;

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          children: [
            HeroCard(
              child: Column(
                children: [
                  ArabicContent(surah.name, fontFamily: MuslemFonts.quran, fontSize: 32,
                      textAlign: TextAlign.center, color: MuslemColors.gold, height: 1.6),
                  Text(info, style: const TextStyle(color: MuslemColors.ivory)),
                ],
              ),
            ),
            if (basmala != null) ...[
              const SizedBox(height: 16),
              ArabicContent(basmala!, fontFamily: MuslemFonts.quran, fontSize: 26, textAlign: TextAlign.center),
            ],
          ],
        ),
    );
  }
}

class _VerseTile extends StatelessWidget {
  const _VerseTile({required this.text, required this.number, required this.fontSize, required this.onLongPress});
  final String text;
  final int number;
  final double fontSize;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    // Numéro de verset entre ornements, toujours en chiffres arabo-indiens comme dans le Mushaf.
    final marker = ' \uFD3F${localizeDigits('$number', arabicIndic: true)}\uFD3E';
    return InkWell(
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: MuslemColors.gold.withValues(alpha: 0.15))),
        ),
        child: ArabicContent('$text$marker', fontFamily: MuslemFonts.quran, fontSize: fontSize, height: 2.1),
      ),
    );
  }
}
