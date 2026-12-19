import '../../core/settings.dart';
import '../../l10n/gen/app_localizations.dart';
import 'prayer_service.dart';

String prayerName(AppLocalizations l, PrayerName p) => switch (p) {
      PrayerName.fajr => l.prayerFajr,
      PrayerName.sunrise => l.prayerSunrise,
      PrayerName.dhuhr => l.prayerDhuhr,
      PrayerName.asr => l.prayerAsr,
      PrayerName.maghrib => l.prayerMaghrib,
      PrayerName.isha => l.prayerIsha,
    };

String calcMethodName(AppLocalizations l, CalcMethod m) => switch (m) {
      CalcMethod.mwl => l.methodMwl,
      CalcMethod.uoif => l.methodUoif,
      CalcMethod.egyptian => l.methodEgyptian,
      CalcMethod.karachi => l.methodKarachi,
      CalcMethod.ummAlQura => l.methodUmmAlQura,
      CalcMethod.dubai => l.methodDubai,
      CalcMethod.qatar => l.methodQatar,
      CalcMethod.kuwait => l.methodKuwait,
      CalcMethod.isna => l.methodIsna,
      CalcMethod.singapore => l.methodSingapore,
      CalcMethod.turkey => l.methodTurkey,
      CalcMethod.moonsighting => l.methodMoonsighting,
    };
