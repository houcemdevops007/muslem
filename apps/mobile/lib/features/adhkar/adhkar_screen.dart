import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/content.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// Adhkar et Douaa (Hisn al-Muslim), en arabe uniquement.
class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key, this.initialDouaa = false, this.standalone = false});

  /// Ouvre directement l'onglet Douaa.
  final bool initialDouaa;

  /// Écran poussé par-dessus la navigation (affiche le bouton retour).
  final bool standalone;

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  late bool _douaa = widget.initialDouaa;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.standalone,
        title: Text(_douaa ? l.moduleDouaa : l.moduleAdhkar),
      ),
      body: FutureBuilder<AdhkarData>(
        future: content.adhkar(),
        builder: (context, snap) => futureState(snap, errorText: l.loadError, (data) {
          final q = _query.trim();
          final cats = (_douaa ? data.douaa : data.adhkar)
              .where((c) => q.isEmpty || c.title.contains(q) || c.items.any((i) => i.text.contains(q)))
              .toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l.moduleAdhkar), icon: const Icon(Icons.auto_awesome_outlined)),
                  ButtonSegment(value: true, label: Text(l.moduleDouaa), icon: const Icon(Icons.volunteer_activism_outlined)),
                ],
                selected: {_douaa},
                onSelectionChanged: (s) => setState(() => _douaa = s.first),
              ),
              if (data.reviewPending) ...[
                const SizedBox(height: 12),
                _ReviewBanner(text: l.contentReviewPending),
              ],
              if (_douaa) ...[
                const SizedBox(height: 12),
                TextField(
                  decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchDouaa),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ],
              const SizedBox(height: 12),
              for (final c in cats)
                Card(
                  child: ListTile(
                    title: ArabicContent(c.title, fontFamily: MuslemFonts.arabicReading, fontSize: 18,
                        textAlign: TextAlign.start, height: 1.5),
                    subtitle: Text(l.itemCount(c.items.length)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => DhikrCategoryScreen(category: c, source: data.source)),
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _ReviewBanner extends StatelessWidget {
  const _ReviewBanner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MuslemColors.gold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: MuslemColors.gold),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

/// Les invocations d'une catégorie, chacune avec son compteur.
class DhikrCategoryScreen extends StatelessWidget {
  const DhikrCategoryScreen({super.key, required this.category, required this.source});
  final DhikrCategory category;
  final ContentSource source;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(category.isAdhkar ? l.moduleAdhkar : l.moduleDouaa)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ArabicContent(category.title, fontFamily: MuslemFonts.arabicReading, fontSize: 22,
              textAlign: TextAlign.center, color: MuslemColors.gold),
          const SizedBox(height: 8),
          for (final d in category.items) _DhikrCard(dhikr: d),
          const SizedBox(height: 16),
          Text(l.sourceLabel(source.name), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _DhikrCard extends StatefulWidget {
  const _DhikrCard({required this.dhikr});
  final Dhikr dhikr;

  @override
  State<_DhikrCard> createState() => _DhikrCardState();
}

class _DhikrCardState extends State<_DhikrCard> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _count++);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ArabicContent(widget.dhikr.text, fontSize: 22),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(l.tapToCount, style: Theme.of(context).textTheme.bodySmall),
                  const Spacer(),
                  if (_count > 0)
                    IconButton(
                      tooltip: l.reset,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.refresh, size: 18),
                      onPressed: () => setState(() => _count = 0),
                    ),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: MuslemColors.gold.withValues(alpha: 0.2),
                    child: Text(fmt.number(_count), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
