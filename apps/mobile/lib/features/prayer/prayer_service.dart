import 'package:adhan/adhan.dart' as adhan;

import '../../core/settings.dart';

enum PrayerName { fajr, sunrise, dhuhr, asr, maghrib, isha }

/// Les prières qui déclenchent un rappel (le lever du soleil n'en est pas une).
const obligatoryPrayers = [PrayerName.fajr, PrayerName.dhuhr, PrayerName.asr, PrayerName.maghrib, PrayerName.isha];

class PrayerDay {
  const PrayerDay(this.date, this.times);
  final DateTime date;
  final Map<PrayerName, DateTime> times;

  DateTime operator [](PrayerName p) => times[p]!;
}

class NextPrayer {
  const NextPrayer(this.name, this.time);
  final PrayerName name;
  final DateTime time;
}

/// Calcul local des horaires et de la Qibla : aucune donnée n'est envoyée à un serveur.
class PrayerService {
  const PrayerService({
    required this.latitude,
    required this.longitude,
    required this.method,
    required this.madhab,
  });

  factory PrayerService.fromSettings(AppSettings s) => PrayerService(
        latitude: s.latitude!,
        longitude: s.longitude!,
        method: s.calcMethod,
        madhab: s.asrMadhab,
      );

  final double latitude;
  final double longitude;
  final CalcMethod method;
  final AsrMadhab madhab;

  adhan.Coordinates get _coords => adhan.Coordinates(latitude, longitude);

  adhan.CalculationParameters _params() {
    final p = switch (method) {
      CalcMethod.mwl => adhan.CalculationMethod.muslim_world_league.getParameters(),
      // Union des organisations islamiques de France : 12° pour le Fajr et l'Icha.
      CalcMethod.uoif => adhan.CalculationMethod.other.getParameters()
        ..fajrAngle = 12
        ..ishaAngle = 12,
      CalcMethod.egyptian => adhan.CalculationMethod.egyptian.getParameters(),
      CalcMethod.karachi => adhan.CalculationMethod.karachi.getParameters(),
      CalcMethod.ummAlQura => adhan.CalculationMethod.umm_al_qura.getParameters(),
      CalcMethod.dubai => adhan.CalculationMethod.dubai.getParameters(),
      CalcMethod.qatar => adhan.CalculationMethod.qatar.getParameters(),
      CalcMethod.kuwait => adhan.CalculationMethod.kuwait.getParameters(),
      CalcMethod.isna => adhan.CalculationMethod.north_america.getParameters(),
      CalcMethod.singapore => adhan.CalculationMethod.singapore.getParameters(),
      CalcMethod.turkey => adhan.CalculationMethod.turkey.getParameters(),
      CalcMethod.moonsighting => adhan.CalculationMethod.moon_sighting_committee.getParameters(),
    };
    p.madhab = madhab == AsrMadhab.hanafi ? adhan.Madhab.hanafi : adhan.Madhab.shafi;
    return p;
  }

  PrayerDay day(DateTime date) {
    final t = adhan.PrayerTimes(_coords, adhan.DateComponents(date.year, date.month, date.day), _params());
    return PrayerDay(DateTime(date.year, date.month, date.day), {
      PrayerName.fajr: t.fajr,
      PrayerName.sunrise: t.sunrise,
      PrayerName.dhuhr: t.dhuhr,
      PrayerName.asr: t.asr,
      PrayerName.maghrib: t.maghrib,
      PrayerName.isha: t.isha,
    });
  }

  /// Prochaine prière obligatoire après [now] (le Fajr du lendemain après l'Icha).
  NextPrayer next(DateTime now) {
    final today = day(now);
    for (final p in obligatoryPrayers) {
      if (today[p].isAfter(now)) return NextPrayer(p, today[p]);
    }
    final tomorrow = day(now.add(const Duration(days: 1)));
    return NextPrayer(PrayerName.fajr, tomorrow[PrayerName.fajr]);
  }

  /// Direction de La Mecque, en degrés depuis le nord géographique.
  double qibla() => adhan.Qibla(_coords).direction;
}
