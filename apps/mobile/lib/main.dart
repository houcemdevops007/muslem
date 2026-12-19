import 'package:flutter/material.dart';

import 'app.dart';
import 'core/settings.dart';
import 'features/prayer/reminders.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await AppSettings.load();

  // Les rappels dépendent de la langue, du lieu et de la méthode : on ne les replanifie
  // que lorsque l'un de ces réglages change (pas à chaque tap du Tasbih).
  String signature() => [
        settings.languageCode,
        settings.latitude,
        settings.longitude,
        settings.calcMethod.name,
        settings.asrMadhab.name,
        settings.prayerReminders,
      ].join('|');
  var last = signature();
  settings.addListener(() {
    final now = signature();
    if (now == last) return;
    last = now;
    PrayerReminders.instance.reschedule(settings);
  });
  PrayerReminders.instance.reschedule(settings);

  runApp(MuslemApp(settings: settings));
}
