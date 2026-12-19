import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../../core/format.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../prayer/prayer_service.dart';
import '../prayer/prayer_widgets.dart';

/// Boussole Qibla : direction calculée localement, cap fourni par le magnétomètre.
class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  StreamSubscription<CompassEvent>? _sub;
  double? _heading;
  bool _aligned = false;
  bool _noSensor = false;

  /// Tolérance en degrés pour considérer l'appareil aligné.
  static const _tolerance = 3.0;

  @override
  void initState() {
    super.initState();
    final events = FlutterCompass.events;
    if (events == null) {
      _noSensor = true;
    } else {
      _sub = events.listen(_onCompass);
    }
  }

  void _onCompass(CompassEvent e) {
    final heading = e.heading;
    final settings = AppScope.read(context);
    if (heading != null && settings.hasLocation) {
      final aligned = _deltaTo(PrayerService.fromSettings(settings).qibla(), heading).abs() <= _tolerance;
      // Une vibration au moment où l'appareil s'aligne, pas à chaque mesure.
      if (aligned && !_aligned) HapticFeedback.mediumImpact();
      _aligned = aligned;
    }
    setState(() => _heading = heading);
  }

  /// Angle entre le haut du téléphone et la Qibla, ramené entre -180° et 180°.
  static double _deltaTo(double qibla, double heading) => ((qibla - heading + 540) % 360) - 180;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = AppScope.of(context);
    final fmt = Fmt.of(context);

    if (!settings.hasLocation) {
      return Scaffold(
        appBar: AppBar(title: Text(l.moduleQibla)),
        body: const Padding(padding: EdgeInsets.all(16), child: LocationNeededCard()),
      );
    }

    final qibla = PrayerService.fromSettings(settings).qibla();
    final heading = _heading;
    final aligned = heading != null && _deltaTo(qibla, heading).abs() <= _tolerance;

    return Scaffold(
      backgroundColor: MuslemColors.night,
      appBar: AppBar(
        title: Text(l.moduleQibla),
        backgroundColor: MuslemColors.night,
        foregroundColor: MuslemColors.ivory,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              // La boussole ne s'inverse pas en arabe : le nord reste le nord.
              Directionality(
                textDirection: TextDirection.ltr,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Transform.rotate(
                    angle: heading == null ? 0 : -heading * math.pi / 180,
                    child: CustomPaint(painter: _CompassPainter(qibla: qibla, aligned: aligned)),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: MuslemColors.gold.withValues(alpha: 0.6)),
                ),
                child: Text(
                  l.qiblaBearing(fmt.number(qibla.round())),
                  style: const TextStyle(color: MuslemColors.gold, fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _noSensor
                    ? l.qiblaNoSensor
                    : heading == null
                        ? l.qiblaCalibrate
                        : aligned
                            ? l.qiblaAligned
                            : l.qiblaTurn,
                textAlign: TextAlign.center,
                style: TextStyle(color: aligned ? MuslemColors.gold : MuslemColors.ivory, fontSize: 16),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({required this.qibla, required this.aligned});
  final double qibla;
  final bool aligned;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 8;
    final gold = Paint()
      ..color = MuslemColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(c, r, gold);
    canvas.drawCircle(c, r - 14, gold..strokeWidth = 1);

    // Graduations tous les 10°, plus longues tous les 30°.
    for (var d = 0; d < 360; d += 10) {
      final a = (d - 90) * math.pi / 180;
      final long = d % 30 == 0;
      final p1 = c + Offset(math.cos(a), math.sin(a)) * (r - 14);
      final p2 = c + Offset(math.cos(a), math.sin(a)) * (r - (long ? 30 : 22));
      canvas.drawLine(p1, p2, Paint()..color = MuslemColors.gold.withValues(alpha: long ? 0.9 : 0.5));
    }

    // Points cardinaux (lettres internationales).
    const labels = {0: 'N', 90: 'E', 180: 'S', 270: 'W'};
    labels.forEach((deg, txt) {
      final a = (deg - 90) * math.pi / 180;
      final tp = TextPainter(
        text: TextSpan(
          text: txt,
          style: TextStyle(color: deg == 0 ? Colors.redAccent : MuslemColors.ivory, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pos = c + Offset(math.cos(a), math.sin(a)) * (r - 48);
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    });

    // Aiguille de la Qibla avec la Kaaba à son extrémité.
    final a = (qibla - 90) * math.pi / 180;
    final tip = c + Offset(math.cos(a), math.sin(a)) * (r - 36);
    final needle = Paint()
      ..color = aligned ? MuslemColors.gold : MuslemColors.ivory
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c, tip, needle);
    canvas.drawCircle(c, 8, Paint()..color = MuslemColors.gold);
    final kaaba = Rect.fromCenter(center: tip, width: 22, height: 22);
    canvas.drawRRect(RRect.fromRectAndRadius(kaaba, const Radius.circular(3)), Paint()..color = Colors.black);
    canvas.drawRect(Rect.fromLTWH(kaaba.left, kaaba.top + 5, kaaba.width, 3), Paint()..color = MuslemColors.gold);
  }

  @override
  bool shouldRepaint(_CompassPainter old) => old.qibla != qibla || old.aligned != aligned;
}
