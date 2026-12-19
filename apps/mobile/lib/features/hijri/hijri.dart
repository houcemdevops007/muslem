import 'package:hijri/hijri_calendar.dart';

import '../../core/format.dart';
import '../../l10n/gen/app_localizations.dart';

class HijriDate {
  const HijriDate(this.year, this.month, this.day);
  final int year;
  final int month;
  final int day;
}

/// Date hégirienne (Umm al-Qura) avec l'ajustement manuel choisi par l'utilisateur.
HijriDate hijriFor(DateTime date, {int offset = 0}) {
  final h = HijriCalendar.fromDate(DateTime(date.year, date.month, date.day).add(Duration(days: offset)));
  return HijriDate(h.hYear, h.hMonth, h.hDay);
}

/// Date grégorienne correspondant à une date hégirienne (inverse de [hijriFor]).
DateTime gregorianFor(int year, int month, int day, {int offset = 0}) {
  final g = HijriCalendar().hijriToGregorian(year, month, day);
  return DateTime(g.year, g.month, g.day).subtract(Duration(days: offset));
}

String hijriMonthName(AppLocalizations l, int m) => switch (m) {
      1 => l.hijriMonth1,
      2 => l.hijriMonth2,
      3 => l.hijriMonth3,
      4 => l.hijriMonth4,
      5 => l.hijriMonth5,
      6 => l.hijriMonth6,
      7 => l.hijriMonth7,
      8 => l.hijriMonth8,
      9 => l.hijriMonth9,
      10 => l.hijriMonth10,
      11 => l.hijriMonth11,
      _ => l.hijriMonth12,
    };

String formatHijri(HijriDate h, AppLocalizations l, Fmt fmt) =>
    l.hijriDate(fmt.number(h.day), hijriMonthName(l, h.month), fmt.number(h.year));
