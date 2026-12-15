import 'package:material_ui/material_ui.dart';

/// In-memory settings for M01. Persistence is intentionally deferred.
class MonSettings extends ChangeNotifier {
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
    notifyListeners();
  }

  void setThemeMode(ThemeMode value) {
    if (value == _themeMode) return;
    _themeMode = value;
    notifyListeners();
  }
}
