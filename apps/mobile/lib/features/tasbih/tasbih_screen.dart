import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// Compteur de Tasbih plein écran : un tap n'importe où ajoute un dhikr.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  int _count = 0;
  int _rounds = 0;

  /// 0 = sans objectif.
  static const _goals = [33, 99, 100, 0];

  void _tap(AppSettings settings) {
    final goal = settings.tasbihGoal;
    setState(() => _count++);
    settings.addTasbih(1);
    if (goal > 0 && _count >= goal) {
      HapticFeedback.heavyImpact();
      setState(() {
        _count = 0;
        _rounds++;
      });
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = AppScope.of(context);
    final fmt = Fmt.of(context);
    final goal = settings.tasbihGoal;
    final progress = goal > 0 ? _count / goal : null;

    return Scaffold(
      backgroundColor: MuslemColors.emeraldDark,
      appBar: AppBar(
        title: Text(l.moduleTasbih),
        backgroundColor: MuslemColors.emeraldDark,
        foregroundColor: MuslemColors.ivory,
        actions: [
          IconButton(
            tooltip: l.reset,
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {
              _count = 0;
              _rounds = 0;
            }),
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tap(settings),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: GeometricPattern(color: MuslemColors.gold.withValues(alpha: 0.08))),
            ),
            Column(
              children: [
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final g in _goals)
                      ChoiceChip(
                        label: Text(g == 0 ? l.tasbihNoGoal : fmt.number(g)),
                        selected: goal == g,
                        onSelected: (_) {
                          settings.setTasbihGoal(g);
                          setState(() => _count = 0);
                        },
                      ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: progress ?? 0,
                          strokeWidth: 6,
                          color: MuslemColors.gold,
                          backgroundColor: MuslemColors.ivory.withValues(alpha: 0.15),
                        ),
                      ),
                      Text(
                        fmt.number(_count),
                        style: const TextStyle(
                          color: MuslemColors.gold,
                          fontSize: 72,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (goal > 0)
                  Text(l.tasbihRounds(fmt.number(_rounds)), style: const TextStyle(color: MuslemColors.ivory, fontSize: 16)),
                const Spacer(),
                Text(l.tasbihTapAnywhere, style: TextStyle(color: MuslemColors.ivory.withValues(alpha: 0.7))),
                const SizedBox(height: 8),
                Text(l.tasbihTotal(fmt.number(settings.tasbihTotal)),
                    style: TextStyle(color: MuslemColors.ivory.withValues(alpha: 0.7), fontSize: 13)),
                const SizedBox(height: 32),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
