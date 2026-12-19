import 'package:flutter/material.dart';

import '../../core/content.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import 'surah_reader_screen.dart';

class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.moduleQuran)),
      body: FutureBuilder<QuranData>(
        future: content.quran(),
        builder: (context, snap) => futureState(snap, errorText: l.loadError, (q) {
          final query = _query.trim();
          // Recherche par numéro (« 18 », « ١٨ ») ou par nom arabe, avec ou sans voyelles.
          final asNumber = int.tryParse(localizeDigits(query, arabicIndic: false));
          final surahs = q.surahs.where((s) {
            if (query.isEmpty) return true;
            if (asNumber != null) return s.number == asNumber;
            return _strip(s.name).contains(_strip(query));
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchSurah),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: surahs.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
                  itemBuilder: (context, i) {
                    final s = surahs[i];
                    return ListTile(
                      leading: _NumberBadge(fmt.number(s.number)),
                      title: ArabicContent(s.name, fontSize: 22, textAlign: TextAlign.start, height: 1.4),
                      subtitle: Text(l.surahInfo(s.isMeccan ? l.meccan : l.medinan, fmt.number(s.verses.length))),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => SurahReaderScreen(surahNumber: s.number)),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  /// Retire voyelles et signes coraniques pour comparer des noms arabes.
  static String _strip(String s) => s
      .replaceAll(RegExp('[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'), '')
      .replaceAll(RegExp('[إأآٱ]'), 'ا');
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: MuslemColors.gold, width: 1.5),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}
