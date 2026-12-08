import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travelbalance/services/app_translation.dart';

void main() {
  testWidgets('loads each language and replaces placeholders', (tester) async {
    final translations = {
      const Locale('de', 'DE'): 'Einstellungen',
      const Locale('en', 'US'): 'Settings',
      const Locale('fr', 'FR'): 'Paramètres',
      const Locale('es', 'ES'): 'Ajustes',
    };
    for (final entry in translations.entries) {
      final localizations = await AppLocalizations.load(entry.key);
      expect(localizations.translate('Einstellungen'), entry.value);
    }

    final french = await AppLocalizations.load(const Locale('fr', 'FR'));
    expect(
      french.translate('Exportiert nach {path}', {'path': '/backups'}),
      'Exporté vers /backups',
    );
  });

  testWidgets('system language leaves locale selection to the device', (
    tester,
  ) async {
    expect(AppLanguage.system.locale, isNull);
  });
}
