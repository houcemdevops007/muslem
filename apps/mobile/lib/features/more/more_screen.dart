import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../about/about_screen.dart';
import '../adhkar/adhkar_screen.dart';
import '../hijri/hijri_screen.dart';
import '../qibla/qibla_screen.dart';
import '../settings/settings_screen.dart';
import '../tasbih/tasbih_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    void push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

    Widget tile(IconData icon, String label, Widget page) => Card(
          child: ListTile(
            leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
            title: Text(label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => push(page),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.navMore)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          tile(Icons.explore_outlined, l.moduleQibla, const QiblaScreen()),
          tile(Icons.touch_app_outlined, l.moduleTasbih, const TasbihScreen()),
          tile(Icons.calendar_month_outlined, l.moduleHijri, const HijriScreen()),
          tile(Icons.volunteer_activism_outlined, l.moduleDouaa, const AdhkarScreen(initialDouaa: true, standalone: true)),
          const SizedBox(height: 16),
          tile(Icons.settings_outlined, l.moduleSettings, const SettingsScreen()),
          tile(Icons.info_outline, l.moduleAbout, const AboutScreen()),
        ],
      ),
    );
  }
}
