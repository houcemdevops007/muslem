import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslem/app.dart';
import 'package:muslem/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpApp(WidgetTester tester, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final settings = await AppSettings.load();
  await tester.pumpWidget(MuslemApp(settings: settings));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

TextDirection _directionOf(WidgetTester tester, Finder f) => Directionality.of(tester.element(f));

void main() {
  testWidgets('premier lancement : choix de la langue', (tester) async {
    await _pumpApp(tester, {});
    expect(find.text('Français'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('interface française : de gauche à droite', (tester) async {
    await _pumpApp(tester, {'language': 'fr'});
    expect(find.text('Accueil'), findsOneWidget);
    expect(_directionOf(tester, find.byType(NavigationBar)), TextDirection.ltr);
    await tester.pumpWidget(const SizedBox()); // arrête le compte à rebours
  });

  testWidgets('interface arabe : de droite à gauche', (tester) async {
    await _pumpApp(tester, {'language': 'ar'});
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(_directionOf(tester, find.byType(NavigationBar)), TextDirection.rtl);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('changer de langue sans redémarrer', (tester) async {
    SharedPreferences.setMockInitialValues({'language': 'fr'});
    final settings = await AppSettings.load();
    await tester.pumpWidget(MuslemApp(settings: settings));
    await tester.pump();
    expect(find.text('Accueil'), findsOneWidget);
    await settings.setLanguage('ar');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('الرئيسية'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
