import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// Contenu religieux : toujours en arabe, toujours de droite à gauche, quelle que soit la langue de l'interface.
class ArabicContent extends StatelessWidget {
  const ArabicContent(
    this.text, {
    super.key,
    this.fontFamily = MuslemFonts.arabicContent,
    this.fontSize = 22,
    this.textAlign = TextAlign.right,
    this.color,
    this.height = 1.9,
  });

  final String text;
  final String fontFamily;
  final double fontSize;
  final TextAlign textAlign;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text(
        text,
        textAlign: textAlign,
        locale: const Locale('ar'),
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: fontSize,
          height: height,
          color: color ?? Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

/// En-tête de section discret (titre + filet doré).
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 8),
      child: Row(
        children: [
          Container(width: 4, height: 18, color: MuslemColors.gold),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

/// Motif géométrique discret (étoiles à huit branches) pour les cartes principales.
class GeometricPattern extends CustomPainter {
  const GeometricPattern({required this.color, this.cell = 56});
  final Color color;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (double y = 0; y < size.height + cell; y += cell) {
      for (double x = 0; x < size.width + cell; x += cell) {
        _star(canvas, Offset(x, y), cell * 0.36, paint);
      }
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint p) {
    for (final rot in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = rot + i * math.pi / 2;
        final pt = c + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
      }
      path.close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(GeometricPattern old) => old.color != color || old.cell != cell;
}

/// Carte vert émeraude avec motif, utilisée pour la prochaine prière.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [MuslemColors.emerald, MuslemColors.emeraldDark],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: GeometricPattern(color: MuslemColors.gold.withValues(alpha: 0.12))),
            ),
            Padding(padding: const EdgeInsets.all(20), child: child),
          ],
        ),
      ),
    );
  }
}

/// Affichage d'attente / d'erreur pour un FutureBuilder.
Widget futureState<T>(AsyncSnapshot<T> snap, Widget Function(T data) builder, {required String errorText}) {
  if (snap.hasError) return Center(child: Text(errorText));
  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
  return builder(snap.data as T);
}
