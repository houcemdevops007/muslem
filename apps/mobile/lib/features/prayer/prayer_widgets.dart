import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../location/location_picker.dart';
import 'prayer_names.dart';
import 'prayer_service.dart';

/// Carte « prochaine prière » avec compte à rebours mis à jour chaque seconde.
class NextPrayerCard extends StatefulWidget {
  const NextPrayerCard({super.key});

  @override
  State<NextPrayerCard> createState() => _NextPrayerCardState();
}

class _NextPrayerCardState extends State<NextPrayerCard> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _now = DateTime.now()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = AppScope.of(context);
    final fmt = Fmt.of(context);
    if (!settings.hasLocation) return const LocationNeededCard();

    final next = PrayerService.fromSettings(settings).next(_now);
    final remaining = next.time.difference(_now);
    const ivory = MuslemColors.ivory;

    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 16, color: ivory),
              const SizedBox(width: 4),
              Expanded(
                child: Text(placeName(settings, l), style: const TextStyle(color: ivory, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l.nextPrayer, style: TextStyle(color: ivory.withValues(alpha: 0.85))),
          Text(
            prayerName(l, next.name),
            style: const TextStyle(color: MuslemColors.gold, fontSize: 34, fontWeight: FontWeight.w700),
          ),
          Text(fmt.time(next.time), style: const TextStyle(color: ivory, fontSize: 18)),
          const SizedBox(height: 8),
          Text(
            l.inDuration(fmt.countdown(remaining)),
            style: const TextStyle(color: ivory, fontSize: 22, fontFeatures: [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}

class LocationNeededCard extends StatelessWidget {
  const LocationNeededCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.locationNeededTitle,
              style: const TextStyle(color: MuslemColors.gold, fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(l.locationNeededBody, style: const TextStyle(color: MuslemColors.ivory)),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: MuslemColors.gold, foregroundColor: MuslemColors.night),
            onPressed: () => showLocationPicker(context),
            icon: const Icon(Icons.place_outlined),
            label: Text(l.locationChoose),
          ),
        ],
      ),
    );
  }
}

/// Liste des six horaires d'une journée, la prochaine prière mise en avant.
class PrayerTimesList extends StatelessWidget {
  const PrayerTimesList({super.key, required this.day, this.highlight});
  final PrayerDay day;
  final PrayerName? highlight;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Column(
        children: [
          for (final p in PrayerName.values)
            ListTile(
              dense: p == PrayerName.sunrise,
              leading: Icon(_icon(p), color: p == highlight ? MuslemColors.gold : scheme.primary),
              title: Text(
                prayerName(l, p),
                style: TextStyle(
                  fontWeight: p == highlight ? FontWeight.w700 : FontWeight.w400,
                  color: p == PrayerName.sunrise ? scheme.onSurface.withValues(alpha: 0.6) : null,
                ),
              ),
              trailing: Text(
                fmt.time(day[p]),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: p == highlight ? FontWeight.w700 : FontWeight.w400,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
        ],
      ),
    );
  }

  IconData _icon(PrayerName p) => switch (p) {
        PrayerName.fajr => Icons.dark_mode_outlined,
        PrayerName.sunrise => Icons.wb_twilight,
        PrayerName.dhuhr => Icons.wb_sunny_outlined,
        PrayerName.asr => Icons.light_mode_outlined,
        PrayerName.maghrib => Icons.brightness_6_outlined,
        PrayerName.isha => Icons.bedtime_outlined,
      };
}
