import 'package:flutter_test/flutter_test.dart';
import 'package:muslem/core/settings.dart';
import 'package:muslem/features/prayer/prayer_service.dart';

/// Valeurs de référence calculées avec adhan-js 4.4.6 (même algorithme que le paquet Dart adhan),
/// voir tools/refgen/gen.mjs. Tolérance : 2 minutes.
const _refs = [
  ('paris', 48.8566, 2.3522, CalcMethod.mwl, '2026-03-20',
      {'fajr': '2026-03-20T04:07', 'sunrise': '2026-03-20T05:54', 'dhuhr': '2026-03-20T11:59', 'asr': '2026-03-20T15:19', 'maghrib': '2026-03-20T18:03', 'isha': '2026-03-20T19:44'}),
  ('paris', 48.8566, 2.3522, CalcMethod.mwl, '2026-12-21',
      {'fajr': '2026-12-21T05:45', 'sunrise': '2026-12-21T07:41', 'dhuhr': '2026-12-21T11:50', 'asr': '2026-12-21T13:39', 'maghrib': '2026-12-21T15:56', 'isha': '2026-12-21T17:46'}),
  // Été à Paris : le soleil ne descend pas à -18°, la règle « milieu de la nuit » s'applique.
  ('paris', 48.8566, 2.3522, CalcMethod.mwl, '2026-06-21',
      {'fajr': '2026-06-20T23:52', 'sunrise': '2026-06-21T03:47', 'dhuhr': '2026-06-21T11:53', 'asr': '2026-06-21T16:10', 'maghrib': '2026-06-21T19:58', 'isha': '2026-06-21T23:07'}),
  ('tunis', 36.8065, 10.1815, CalcMethod.mwl, '2026-06-21',
      {'fajr': '2026-06-21T02:08', 'sunrise': '2026-06-21T04:00', 'dhuhr': '2026-06-21T11:22', 'asr': '2026-06-21T15:13', 'maghrib': '2026-06-21T18:42', 'isha': '2026-06-21T20:26'}),
  ('tunis', 36.8065, 10.1815, CalcMethod.mwl, '2026-12-21',
      {'fajr': '2026-12-21T04:55', 'sunrise': '2026-12-21T06:28', 'dhuhr': '2026-12-21T11:18', 'asr': '2026-12-21T13:49', 'maghrib': '2026-12-21T16:06', 'isha': '2026-12-21T17:34'}),
  ('makkah', 21.4225, 39.8262, CalcMethod.ummAlQura, '2026-03-20',
      {'fajr': '2026-03-20T02:09', 'sunrise': '2026-03-20T03:25', 'dhuhr': '2026-03-20T09:28', 'asr': '2026-03-20T12:53', 'maghrib': '2026-03-20T15:32', 'isha': '2026-03-20T17:02'}),
];

void main() {
  for (final (city, lat, lng, method, date, expected) in _refs) {
    test('horaires $city $date (${method.name})', () {
      final service = PrayerService(latitude: lat, longitude: lng, method: method, madhab: AsrMadhab.shafi);
      final day = service.day(DateTime.parse(date));
      for (final p in PrayerName.values) {
        final want = DateTime.parse('${expected[p.name]}:00Z');
        final got = day[p].toUtc();
        expect(got.difference(want).inMinutes.abs(), lessThanOrEqualTo(2), reason: '${p.name}: $got ≠ $want');
      }
    });
  }

  test('Qibla depuis Paris et Tunis', () {
    double q(double lat, double lng) =>
        PrayerService(latitude: lat, longitude: lng, method: CalcMethod.mwl, madhab: AsrMadhab.shafi).qibla();
    expect(q(48.8566, 2.3522), closeTo(119.16, 0.1));
    expect(q(36.8065, 10.1815), closeTo(112.67, 0.1));
  });

  test('la prochaine prière après l’Icha est le Fajr du lendemain', () {
    const s = PrayerService(latitude: 36.8065, longitude: 10.1815, method: CalcMethod.mwl, madhab: AsrMadhab.shafi);
    final day = s.day(DateTime(2026, 12, 21));
    final next = s.next(day[PrayerName.isha].add(const Duration(minutes: 1)));
    expect(next.name, PrayerName.fajr);
    expect(next.time.isAfter(day[PrayerName.isha]), isTrue);
  });

  test('l’Asr hanafite est plus tardif', () {
    PrayerService svc(AsrMadhab m) =>
        PrayerService(latitude: 48.8566, longitude: 2.3522, method: CalcMethod.mwl, madhab: m);
    final d = DateTime(2026, 3, 20);
    expect(svc(AsrMadhab.hanafi).day(d)[PrayerName.asr].isAfter(svc(AsrMadhab.shafi).day(d)[PrayerName.asr]), isTrue);
  });
}
