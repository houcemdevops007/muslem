import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Méthodes de calcul proposées (voir PrayerService pour les paramètres).
enum CalcMethod { mwl, uoif, egyptian, karachi, ummAlQura, dubai, qatar, kuwait, isna, singapore, turkey, moonsighting }

enum AsrMadhab { shafi, hanafi }

/// Préférences de l'utilisateur, stockées uniquement sur l'appareil.
class AppSettings extends ChangeNotifier {
  AppSettings._(this._prefs);

  final SharedPreferences _prefs;

  static Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings._(prefs);
  }

  // --- Langue -------------------------------------------------------------
  /// null tant que l'utilisateur n'a pas choisi sa langue au premier lancement.
  String? get languageCode => _prefs.getString('language');
  Locale? get locale => languageCode == null ? null : Locale(languageCode!);
  bool get isArabic => languageCode == 'ar';

  Future<void> setLanguage(String code) async {
    assert(code == 'fr' || code == 'ar');
    await _prefs.setString('language', code);
    notifyListeners();
  }

  // --- Apparence ----------------------------------------------------------
  ThemeMode get themeMode => ThemeMode.values[_prefs.getInt('themeMode') ?? ThemeMode.system.index];
  Future<void> setThemeMode(ThemeMode mode) => _setInt('themeMode', mode.index);

  /// Chiffres indiens (٠١٢) plutôt qu'arabes (012) quand l'interface est en arabe.
  bool get arabicIndicDigits => _prefs.getBool('arabicIndicDigits') ?? true;
  Future<void> setArabicIndicDigits(bool v) => _setBool('arabicIndicDigits', v);

  double get quranFontSize => _prefs.getDouble('quranFontSize') ?? 28;
  Future<void> setQuranFontSize(double v) => _setDouble('quranFontSize', v);

  // --- Prière -------------------------------------------------------------
  CalcMethod get calcMethod => CalcMethod.values.byName(_prefs.getString('calcMethod') ?? CalcMethod.mwl.name);
  Future<void> setCalcMethod(CalcMethod m) => _setString('calcMethod', m.name);

  AsrMadhab get asrMadhab => AsrMadhab.values.byName(_prefs.getString('asrMadhab') ?? AsrMadhab.shafi.name);
  Future<void> setAsrMadhab(AsrMadhab m) => _setString('asrMadhab', m.name);

  bool get prayerReminders => _prefs.getBool('prayerReminders') ?? false;
  Future<void> setPrayerReminders(bool v) => _setBool('prayerReminders', v);

  // --- Lieu (jamais envoyé au serveur) -----------------------------------
  double? get latitude => _prefs.getDouble('lat');
  double? get longitude => _prefs.getDouble('lng');
  String? get placeLabel => _prefs.getString('placeLabel');
  bool get hasLocation => latitude != null && longitude != null;

  Future<void> setLocation(double lat, double lng, String label) async {
    await _prefs.setDouble('lat', lat);
    await _prefs.setDouble('lng', lng);
    await _prefs.setString('placeLabel', label);
    notifyListeners();
  }

  // --- Calendrier hégirien -----------------------------------------------
  /// Ajustement manuel en jours (-2 à +2) pour suivre l'annonce locale.
  int get hijriOffset => _prefs.getInt('hijriOffset') ?? 0;
  Future<void> setHijriOffset(int v) => _setInt('hijriOffset', v.clamp(-2, 2));

  // --- Lecture et compteurs ----------------------------------------------
  int? get lastSurah => _prefs.getInt('lastSurah');
  int get lastVerse => _prefs.getInt('lastVerse') ?? 1;
  Future<void> setLastRead(int surah, int verse) async {
    await _prefs.setInt('lastSurah', surah);
    await _prefs.setInt('lastVerse', verse);
    notifyListeners();
  }

  int get tasbihTotal => _prefs.getInt('tasbihTotal') ?? 0;
  Future<void> addTasbih(int n) => _setInt('tasbihTotal', tasbihTotal + n);

  int get tasbihGoal => _prefs.getInt('tasbihGoal') ?? 33;
  Future<void> setTasbihGoal(int v) => _setInt('tasbihGoal', v);

  Future<void> _setInt(String k, int v) async {
    await _prefs.setInt(k, v);
    notifyListeners();
  }

  Future<void> _setBool(String k, bool v) async {
    await _prefs.setBool(k, v);
    notifyListeners();
  }

  Future<void> _setDouble(String k, double v) async {
    await _prefs.setDouble(k, v);
    notifyListeners();
  }

  Future<void> _setString(String k, String v) async {
    await _prefs.setString(k, v);
    notifyListeners();
  }
}

/// Donne accès aux réglages dans tout l'arbre de widgets.
class AppScope extends InheritedNotifier<AppSettings> {
  const AppScope({super.key, required AppSettings settings, required super.child}) : super(notifier: settings);

  static AppSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Lecture sans abonnement (dans les callbacks).
  static AppSettings read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
