import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MonSettings extends ChangeNotifier {
  SharedPreferences? _store;

  void restore(SharedPreferences store) {
    if (_store != null) return;
    _store = store;
    final language = store.getString('language');
    final theme = store.getString('appearance');
    _locale = supportedLocales.firstWhere(
      (v) => v.languageCode == language,
      orElse: () => const Locale('vi'),
    );
    _themeMode = ThemeMode.values.firstWhere(
      (v) => v.name == theme,
      orElse: () => ThemeMode.system,
    );
    notifyListeners();
  }

  Locale _locale = const Locale('vi');
  ThemeMode _themeMode = ThemeMode.system;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;

  static const supportedLocales = <Locale>[Locale('vi'), Locale('en')];

  void setLocale(Locale locale) {
    if (!supportedLocales.contains(locale)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported MON locale');
    }
    if (locale == _locale) return;
    _locale = locale;
    _store?.setString('language', locale.languageCode);
    notifyListeners();
  }

  void setThemeMode(ThemeMode value) {
    if (value == _themeMode) return;
    _themeMode = value;
    _store?.setString('appearance', value.name);
    notifyListeners();
  }
}
