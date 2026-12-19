import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslem/core/format.dart';

void main() {
  group('chiffres', () {
    test('latins vers arabo-indiens et retour', () {
      expect(localizeDigits('12:05', arabicIndic: true), '١٢:٠٥');
      expect(localizeDigits('١٤٤٨', arabicIndic: false), '1448');
      expect(localizeDigits('Fajr 5', arabicIndic: true), 'Fajr ٥');
    });
  });

  group('contenus embarqués', () {
    final quran = jsonDecode(File('assets/data/quran.json').readAsStringSync()) as Map<String, dynamic>;
    final adhkar = jsonDecode(File('assets/data/adhkar.json').readAsStringSync()) as Map<String, dynamic>;

    test('Coran complet : 114 sourates, 6 236 versets, arabe uniquement', () {
      final surahs = quran['surahs'] as List;
      expect(surahs, hasLength(114));
      final verses = surahs.expand((s) => (s as Map)['verses'] as List).cast<String>().toList();
      expect(verses, hasLength(6236));
      // Aucune lettre latine : pas de traduction ni de translittération.
      expect(verses.any((v) => RegExp('[A-Za-z]').hasMatch(v)), isFalse);
    });

    test('Adhkar : sections principales présentes, textes en arabe', () {
      final cats = (adhkar['categories'] as List).cast<Map<String, dynamic>>();
      final ids = cats.map((c) => c['id']).toSet();
      expect(ids, containsAll(['morning-evening', 'after-prayer', 'sleep', 'waking', 'adhan']));
      for (final c in cats) {
        for (final i in (c['items'] as List).cast<Map<String, dynamic>>()) {
          expect(RegExp('[\u0600-\u06FF]').hasMatch(i['text'] as String), isTrue, reason: i['id'] as String);
        }
      }
    });

    test('chaque fichier déclare sa source et sa licence', () {
      for (final f in [quran, adhkar]) {
        final src = f['source'] as Map<String, dynamic>;
        expect(src['name'], isNotEmpty);
        expect(src['license'], isNotEmpty);
      }
    });
  });
}
