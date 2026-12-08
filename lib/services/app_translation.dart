import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

enum AppLanguage {
  system,
  german,
  english,
  french,
  spanish;

  Locale? get locale => switch (this) {
    AppLanguage.system => null,
    AppLanguage.german => const Locale('de', 'DE'),
    AppLanguage.english => const Locale('en', 'US'),
    AppLanguage.french => const Locale('fr', 'FR'),
    AppLanguage.spanish => const Locale('es', 'ES'),
  };
}

class AppLocalizations {
  const AppLocalizations(this.locale, this._translations);

  final Locale locale;
  final Map<String, String> _translations;

  static const supportedLocales = [
    Locale('de', 'DE'),
    Locale('en', 'US'),
    Locale('fr', 'FR'),
    Locale('es', 'ES'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  static Future<AppLocalizations> load(Locale locale) async {
    final languageCode = supportedLocales.any(
      (supported) => supported.languageCode == locale.languageCode,
    )
        ? locale.languageCode
        : 'de';
    final source = await rootBundle.loadString(
      'assets/locales/$languageCode.json',
    );
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Locale file must contain a JSON object.');
    }

    final translations = <String, String>{};
    for (final entry in decoded.entries) {
      if (entry.value is! String) {
        throw FormatException(
          'Translation for "${entry.key}" must be a string.',
        );
      }
      translations[entry.key] = entry.value as String;
    }
    return AppLocalizations(
      supportedLocales.firstWhere(
        (supported) => supported.languageCode == languageCode,
      ),
      translations,
    );
  }

  String translate(String source, [Map<String, Object?> parameters = const {}]) {
    var result = _translations[source] ?? source;
    for (final entry in parameters.entries) {
      result = result.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return result;
  }
}

extension AppLocalizationsContext on BuildContext {
  String tr(String source, [Map<String, Object?> parameters = const {}]) =>
      AppLocalizations.of(this).translate(source, parameters);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) =>
      AppLocalizations.load(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
