import 'package:flutter/material.dart';

import '../../core/content.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// Texte de mission en arabe, affiché à l'identique quelle que soit la langue (cahier des charges, section 9).
const _missionAr = '''بسم الله الرحمن الرحيم

تم تطوير تطبيق MUSLEM لوجه الله تعالى، بهدف خدمة المسلمين في جميع أنحاء العالم، وتسهيل أداء العبادات وتعلم الدين الإسلامي.

جميع خدمات التطبيق مجانية، دون إعلانات أو اشتراكات مدفوعة.

نسأل الله أن يتقبل هذا العمل وأن يجعله صدقة جارية، وأن ينفع به المسلمين في كل مكان.

اللهم تقبل منا إنك أنت السميع العليم.''';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = AppScope.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.moduleAbout)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          HeroCard(
            child: Column(
              children: [
                Text(l.appName,
                    style: const TextStyle(
                        color: MuslemColors.gold, fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: 4)),
                const SizedBox(height: 4),
                Text(settings.isArabic ? l.sloganAr : l.sloganFr,
                    textAlign: TextAlign.center, style: const TextStyle(color: MuslemColors.ivory)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ArabicContent(_missionAr, fontSize: 19, textAlign: TextAlign.center, height: 1.8),
            ),
          ),
          // La version française n'est affichée que dans l'interface française.
          if (!settings.isArabic)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l.aboutMissionTranslation, textAlign: TextAlign.center),
              ),
            ),
          SectionTitle(l.aboutCommitments),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l.aboutCommitmentsBody),
            ),
          ),
          SectionTitle(l.aboutSources),
          FutureBuilder<(QuranData, AdhkarData)>(
            future: Future.wait([content.quran(), content.adhkar()])
                .then((r) => (r[0] as QuranData, r[1] as AdhkarData)),
            builder: (context, snap) {
              if (!snap.hasData) return const SizedBox.shrink();
              final (quran, adhkar) = snap.data!;
              return Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.menu_book_outlined),
                      title: Text(l.moduleQuran),
                      subtitle: Text('${quran.source.name}\n${quran.source.license}'),
                      isThreeLine: true,
                    ),
                    ListTile(
                      leading: const Icon(Icons.auto_awesome_outlined),
                      title: Text(l.moduleAdhkar),
                      subtitle: Text('${adhkar.source.name}\n${adhkar.source.license}'),
                      isThreeLine: true,
                    ),
                    ListTile(
                      leading: const Icon(Icons.font_download_outlined),
                      title: Text(l.aboutFonts),
                      subtitle: Text(l.aboutFontsBody),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: Text(l.aboutReportError),
                  subtitle: Text(l.aboutReportErrorBody),
                ),
                ListTile(
                  leading: const Icon(Icons.gavel_outlined),
                  title: Text(l.aboutLicenses),
                  onTap: () => showLicensePage(context: context, applicationName: l.appName),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
