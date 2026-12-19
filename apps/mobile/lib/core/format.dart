import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'settings.dart';

const _latin = '0123456789';
const _indic = '٠١٢٣٤٥٦٧٨٩';

/// Convertit les chiffres d'une chaîne vers le système choisi par l'utilisateur.
String localizeDigits(String input, {required bool arabicIndic}) {
  final from = arabicIndic ? _latin : _indic;
  final to = arabicIndic ? _indic : _latin;
  final b = StringBuffer();
  for (final ch in input.characters) {
    final i = from.indexOf(ch);
    b.write(i >= 0 ? to[i] : ch);
  }
  return b.toString();
}

/// Formats de dates, heures et nombres qui respectent la langue et le choix des chiffres.
class Fmt {
  Fmt(this.settings);

  factory Fmt.of(BuildContext context) => Fmt(AppScope.of(context));

  final AppSettings settings;

  String get _locale => settings.languageCode ?? 'fr';
  bool get _indic => settings.isArabic && settings.arabicIndicDigits;

  String digits(String s) => localizeDigits(s, arabicIndic: _indic);
  String number(num n) => digits(n.toString());
  String time(DateTime t) => digits(DateFormat.Hm(_locale).format(t.toLocal()));
  String longDate(DateTime d) => digits(DateFormat.yMMMMEEEEd(_locale).format(d));

  /// Durée lisible « 1 h 05 » / « 1:05:30 ».
  String countdown(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return digits(h > 0 ? '$h:$m:$s' : '$m:$s');
  }
}
