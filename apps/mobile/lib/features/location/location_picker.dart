import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/settings.dart';
import '../../l10n/gen/app_localizations.dart';

class _City {
  const _City(this.fr, this.ar, this.lat, this.lng);
  final String fr;
  final String ar;
  final double lat;
  final double lng;
}

/// Villes proposées sans géolocalisation (la saisie manuelle évite de partager sa position).
const _cities = [
  _City('Paris', 'باريس', 48.8566, 2.3522),
  _City('Lyon', 'ليون', 45.7640, 4.8357),
  _City('Marseille', 'مرسيليا', 43.2965, 5.3698),
  _City('Lille', 'ليل', 50.6292, 3.0573),
  _City('Toulouse', 'تولوز', 43.6047, 1.4442),
  _City('Strasbourg', 'ستراسبورغ', 48.5734, 7.7521),
  _City('Bruxelles', 'بروكسل', 50.8503, 4.3517),
  _City('Genève', 'جنيف', 46.2044, 6.1432),
  _City('Montréal', 'مونتريال', 45.5019, -73.5674),
  _City('Tunis', 'تونس', 36.8065, 10.1815),
  _City('Sfax', 'صفاقس', 34.7406, 10.7603),
  _City('Sousse', 'سوسة', 35.8256, 10.6084),
  _City('Alger', 'الجزائر', 36.7538, 3.0588),
  _City('Oran', 'وهران', 35.6971, -0.6308),
  _City('Casablanca', 'الدار البيضاء', 33.5731, -7.5898),
  _City('Rabat', 'الرباط', 34.0209, -6.8416),
  _City('Le Caire', 'القاهرة', 30.0444, 31.2357),
  _City('La Mecque', 'مكة المكرمة', 21.4225, 39.8262),
  _City('Médine', 'المدينة المنورة', 24.4672, 39.6112),
  _City('Dubaï', 'دبي', 25.2048, 55.2708),
  _City('Istanbul', 'إسطنبول', 41.0082, 28.9784),
];

/// Nom du lieu dans la langue de l'interface (« Ma position » pour le GPS).
String placeName(AppSettings settings, AppLocalizations l) {
  final label = settings.placeLabel ?? '';
  final parts = label.split('|');
  if (label.isEmpty || parts.length != 2) return label.isEmpty ? l.locationCurrent : label;
  return settings.isArabic ? parts[1] : parts[0];
}

/// Ouvre le choix du lieu : position de l'appareil (facultative) ou ville de la liste.
Future<void> showLocationPicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _LocationSheet(),
  );
}

class _LocationSheet extends StatefulWidget {
  const _LocationSheet();

  @override
  State<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<_LocationSheet> {
  bool _locating = false;
  String _query = '';

  Future<void> _useDevice() async {
    final l = AppLocalizations.of(context);
    final settings = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw Exception();
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) throw Exception();
      final pos = await Geolocator.getCurrentPosition();
      await settings.setLocation(pos.latitude, pos.longitude, '');
      nav.pop();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.locationError)));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = AppScope.of(context);
    final arabic = settings.isArabic;
    final q = _query.trim().toLowerCase();
    final cities = _cities.where((c) => q.isEmpty || c.fr.toLowerCase().contains(q) || c.ar.contains(q)).toList();

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(l.locationTitle, style: Theme.of(context).textTheme.titleLarge),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(l.locationPrivacy, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            ),
            ListTile(
              leading: _locating
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location),
              title: Text(l.locationUseDevice),
              onTap: _locating ? null : _useDevice,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.locationSearchCity),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: cities.length,
                itemBuilder: (_, i) {
                  final c = cities[i];
                  return ListTile(
                    leading: const Icon(Icons.location_city_outlined),
                    title: Text(arabic ? c.ar : c.fr),
                    onTap: () async {
                      final nav = Navigator.of(context);
                      // Les deux noms sont gardés pour suivre un changement de langue.
                      await settings.setLocation(c.lat, c.lng, '${c.fr}|${c.ar}');
                      nav.pop();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
