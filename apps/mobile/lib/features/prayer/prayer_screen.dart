import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/settings.dart';
import '../../l10n/gen/app_localizations.dart';
import '../location/location_picker.dart';
import '../qibla/qibla_screen.dart';
import 'prayer_names.dart';
import 'prayer_service.dart';
import 'prayer_widgets.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  int _dayOffset = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = AppScope.of(context);
    final fmt = Fmt.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.modulePrayerTimes),
        actions: [
          IconButton(
            tooltip: l.moduleQibla,
            icon: const Icon(Icons.explore_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QiblaScreen())),
          ),
        ],
      ),
      body: !settings.hasLocation
          ? const Padding(padding: EdgeInsets.all(16), child: LocationNeededCard())
          : Builder(builder: (context) {
              final now = DateTime.now();
              final date = DateTime(now.year, now.month, now.day).add(Duration(days: _dayOffset));
              final service = PrayerService.fromSettings(settings);
              final day = service.day(date);
              final highlight = _dayOffset == 0 ? service.next(now).name : null;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: l.previousDay,
                        // Les flèches suivent le sens de lecture (inversées en arabe).
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => setState(() => _dayOffset--),
                      ),
                      Expanded(
                        child: Text(fmt.longDate(date), textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      IconButton(
                        tooltip: l.nextDay,
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () => setState(() => _dayOffset++),
                      ),
                    ],
                  ),
                  if (_dayOffset != 0)
                    Center(
                      child: TextButton(onPressed: () => setState(() => _dayOffset = 0), child: Text(l.today)),
                    ),
                  const SizedBox(height: 8),
                  PrayerTimesList(day: day, highlight: highlight),
                  const SizedBox(height: 16),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.place_outlined),
                          title: Text(l.location),
                          subtitle: Text(placeName(settings, l)),
                          trailing: const Icon(Icons.edit_outlined),
                          onTap: () => showLocationPicker(context),
                        ),
                        ListTile(
                          leading: const Icon(Icons.calculate_outlined),
                          title: Text(l.calculationMethod),
                          subtitle: Text(calcMethodName(l, settings.calcMethod)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(l.prayerTimesLocalNote, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
                ],
              );
            }),
    );
  }
}
