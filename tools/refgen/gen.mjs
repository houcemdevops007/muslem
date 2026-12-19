// Génère des horaires de référence avec adhan-js pour les tests Dart (même algorithme que le paquet Dart adhan).
const adhan = await import('adhan');
const { Coordinates, CalculationMethod, PrayerTimes, Madhab, Qibla } = adhan.default ?? adhan;
const cases = [
  ['paris', 48.8566, 2.3522, 'MuslimWorldLeague', 'Europe/Paris'],
  ['tunis', 36.8065, 10.1815, 'MuslimWorldLeague', 'Africa/Tunis'],
  ['makkah', 21.4225, 39.8262, 'UmmAlQura', 'Asia/Riyadh'],
];
const dates = [[2026, 3, 20], [2026, 6, 21], [2026, 12, 21]];
const out = [];
for (const [name, lat, lng, method, tz] of cases) {
  const c = new Coordinates(lat, lng);
  const p = CalculationMethod[method]();
  p.madhab = Madhab.Shafi;
  for (const [y, m, d] of dates) {
    const t = new PrayerTimes(c, new Date(y, m - 1, d), p);
    const iso = (x) => x.toISOString().slice(0, 16);
    out.push({ name, lat, lng, method, date: `${y}-${String(m).padStart(2,'0')}-${String(d).padStart(2,'0')}`,
      utc: { fajr: iso(t.fajr), sunrise: iso(t.sunrise), dhuhr: iso(t.dhuhr), asr: iso(t.asr), maghrib: iso(t.maghrib), isha: iso(t.isha) } });
  }
  out.push({ name, qibla: Number(Qibla(c).toFixed(2)) });
}
console.log(JSON.stringify(out, null, 1));
