import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mon/app/mon_settings.dart';
import 'package:mon/core/l10n/mon_strings.dart';

void main() {
  test('settings emit only real changes and reject unsupported locales', () {
    final settings = MonSettings();
    addTearDown(settings.dispose);
    var count = 0;
    settings.addListener(() => count++);
    settings.setLocale(const Locale('vi'));
    settings.setLocale(const Locale('en'));
    settings.setThemeMode(ThemeMode.system);
    settings.setThemeMode(ThemeMode.dark);
    expect(count, 2);
    expect(settings.locale, const Locale('en'));
    expect(settings.themeMode, ThemeMode.dark);
    expect(() => settings.setLocale(const Locale('fr')), throwsArgumentError);
  });

  test('both supported locales have every copy key', () {
    for (final locale in MonSettings.supportedLocales) {
      final strings = MonStrings(locale);
      for (final key in Copy.values) {
        expect(strings.text(key).trim(), isNotEmpty);
      }
    }
  });
}
