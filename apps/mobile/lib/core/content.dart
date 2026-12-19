import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Sourate du Mushaf. Le texte arabe est conservé tel qu'il est livré par la source.
class Surah {
  const Surah({required this.number, required this.name, required this.isMeccan, required this.verses});

  final int number;
  final String name;
  final bool isMeccan;
  final List<String> verses;

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
        number: j['n'] as int,
        name: j['name'] as String,
        isMeccan: j['type'] == 'meccan',
        verses: (j['verses'] as List).cast<String>(),
      );
}

class Dhikr {
  const Dhikr({required this.id, required this.text});
  final String id;
  final String text;
}

class DhikrCategory {
  const DhikrCategory({required this.id, required this.isAdhkar, required this.title, required this.items});

  final String id;
  final bool isAdhkar;
  final String title;
  final List<Dhikr> items;
}

class ContentSource {
  const ContentSource({required this.name, required this.license});
  final String name;
  final String license;
}

class QuranData {
  const QuranData({required this.surahs, required this.source});
  final List<Surah> surahs;
  final ContentSource source;

  Surah surah(int number) => surahs[number - 1];
}

class AdhkarData {
  const AdhkarData({required this.categories, required this.source, required this.reviewPending});
  final List<DhikrCategory> categories;
  final ContentSource source;
  final bool reviewPending;

  Iterable<DhikrCategory> get adhkar => categories.where((c) => c.isAdhkar);
  Iterable<DhikrCategory> get douaa => categories.where((c) => !c.isAdhkar);
}

Map<String, dynamic> _decode(String s) => jsonDecode(s) as Map<String, dynamic>;

ContentSource _source(Map<String, dynamic> j) =>
    ContentSource(name: j['name'] as String, license: j['license'] as String);

/// Charge les contenus embarqués dans l'application (fonctionne hors connexion).
class ContentRepository {
  ContentRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  Future<QuranData>? _quran;
  Future<AdhkarData>? _adhkar;

  Future<QuranData> quran() => _quran ??= _loadQuran();
  Future<AdhkarData> adhkar() => _adhkar ??= _loadAdhkar();

  Future<QuranData> _loadQuran() async {
    final raw = await _bundle.loadString('assets/data/quran.json');
    final j = await compute(_decode, raw);
    return QuranData(
      surahs: (j['surahs'] as List).map((s) => Surah.fromJson(s as Map<String, dynamic>)).toList(growable: false),
      source: _source(j['source'] as Map<String, dynamic>),
    );
  }

  Future<AdhkarData> _loadAdhkar() async {
    final raw = await _bundle.loadString('assets/data/adhkar.json');
    final j = await compute(_decode, raw);
    final cats = (j['categories'] as List).map((c) {
      final m = c as Map<String, dynamic>;
      return DhikrCategory(
        id: m['id'] as String,
        isAdhkar: m['kind'] == 'adhkar',
        title: m['title'] as String,
        items: (m['items'] as List)
            .map((i) => Dhikr(id: (i as Map<String, dynamic>)['id'] as String, text: i['text'] as String))
            .toList(growable: false),
      );
    }).toList(growable: false);
    return AdhkarData(
      categories: cats,
      source: _source(j['source'] as Map<String, dynamic>),
      reviewPending: (j['review'] as Map<String, dynamic>?)?['status'] != 'approved',
    );
  }
}

/// Instance partagée par l'application.
final content = ContentRepository();
