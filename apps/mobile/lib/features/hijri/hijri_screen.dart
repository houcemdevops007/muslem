import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import 'hijri.dart';

class _Event {
  const _Event(this.month, this.day, this.label);
  final int month;
  final int day;
  final String Function(AppLocalizations) label;
}

final _events = <_Event>[
  _Event(1, 1, (l) => l.eventNewYear),
  _Event(1, 10, (l) => l.eventAshura),
  _Event(9, 1, (l) => l.eventRamadan),
  _Event(10, 1, (l) => l.eventEidFitr),
  _Event(12, 9, (l) => l.eventArafah),
  _Event(12, 10, (l) => l.eventEidAdha),
];

class HijriScreen extends StatefulWidget {
  const HijriScreen({super.key});

  @override
  State<HijriScreen> createState() => _HijriScreenState();
}

class _HijriScreenState extends State<HijriScreen> {
  DateTime _picked = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = AppScope.of(context);
    final fmt = Fmt.of(context);
    final offset = settings.hijriOffset;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final h = hijriFor(today, offset: offset);

    // Prochaine occurrence de chaque événement (cette année hégirienne ou la suivante).
    final upcoming = _events.map((e) {
      var g = gregorianFor(h.year, e.month, e.day, offset: offset);
      var year = h.year;
      if (g.isBefore(today)) {
        year++;
        g = gregorianFor(year, e.month, e.day, offset: offset);
      }
      return (event: e, date: g, hijri: HijriDate(year, e.month, e.day));
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final pickedHijri = hijriFor(_picked, offset: offset);

    return Scaffold(
      appBar: AppBar(title: Text(l.moduleHijri)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          HeroCard(
            child: Column(
              children: [
                Text(fmt.number(h.day),
                    style: const TextStyle(color: MuslemColors.gold, fontSize: 56, fontWeight: FontWeight.w700)),
                Text('${hijriMonthName(l, h.month)} ${fmt.number(h.year)}',
                    style: const TextStyle(color: MuslemColors.ivory, fontSize: 22)),
                const SizedBox(height: 4),
                Text(fmt.longDate(today), style: TextStyle(color: MuslemColors.ivory.withValues(alpha: 0.8))),
              ],
            ),
          ),
          SectionTitle(l.upcomingEvents),
          Card(
            child: Column(
              children: [
                for (final u in upcoming)
                  ListTile(
                    leading: const Icon(Icons.star_border, color: MuslemColors.gold),
                    title: Text(u.event.label(l)),
                    subtitle: Text('${formatHijri(u.hijri, l, fmt)} — ${fmt.longDate(u.date)}'),
                    trailing: Text(l.inDays(u.date.difference(today).inDays)),
                  ),
              ],
            ),
          ),
          SectionTitle(l.dateConverter),
          Card(
            child: ListTile(
              leading: const Icon(Icons.edit_calendar_outlined),
              title: Text(fmt.longDate(_picked)),
              subtitle: Text(formatHijri(pickedHijri, l, fmt)),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _picked,
                  firstDate: DateTime(1937),
                  lastDate: DateTime(2076),
                );
                if (d != null) setState(() => _picked = d);
              },
            ),
          ),
          const SizedBox(height: 12),
          Text(l.hijriNote, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
