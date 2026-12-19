import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/settings.dart';
import '../../l10n/gen/app_localizations.dart';
import 'prayer_names.dart';
import 'prayer_service.dart';

/// Rappels de prière planifiés sur l'appareil : aucun serveur de notification.
class PrayerReminders {
  PrayerReminders._();
  static final instance = PrayerReminders._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Nombre de jours planifiés à l'avance (5 prières × 6 jours = 30, sous la limite iOS de 64).
  static const _days = 6;

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation(await FlutterTimezone.getLocalTimezone()));
    } catch (_) {
      // Fuseau inconnu de la base : on garde UTC, les heures restent justes car calculées en absolu.
    }
    const init = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(init);
    _ready = true;
  }

  Future<bool> requestPermission() async {
    await _init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission() ??
        await ios?.requestPermissions(alert: true, sound: true) ??
        false;
    return granted;
  }

  /// Replanifie tous les rappels selon les réglages actuels (langue, lieu, méthode).
  Future<void> reschedule(AppSettings settings) async {
    if (kIsWeb) return;
    await _init();
    await _plugin.cancelAll();
    if (!settings.prayerReminders || !settings.hasLocation) return;

    final l = lookupAppLocalizations(Locale(settings.languageCode ?? 'fr'));
    final service = PrayerService.fromSettings(settings);
    final now = DateTime.now();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'prayer_times',
        l.notificationChannelName,
        channelDescription: l.notificationChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    var id = 0;
    for (var d = 0; d < _days; d++) {
      final day = service.day(now.add(Duration(days: d)));
      for (final p in obligatoryPrayers) {
        final at = day[p];
        if (!at.isAfter(now)) continue;
        await _plugin.zonedSchedule(
          id++,
          prayerName(l, p),
          l.notificationPrayerBody(prayerName(l, p)),
          tz.TZDateTime.from(at, tz.local),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }
}
