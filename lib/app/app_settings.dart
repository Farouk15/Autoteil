import 'package:flutter/material.dart';

/// Presentation preferences (language and theme). Not part of demo data, so
/// "Reset demo data" keeps them.
class AppSettingsController extends ChangeNotifier {
  /// Light is the default theme (AutoTeil brand colour system).
  AppSettingsController({
    this._locale = const Locale('en'),
    this._themeMode = ThemeMode.light,
  });

  static const supportedLocales = [Locale('en'), Locale('ar')];

  Locale _locale;
  ThemeMode _themeMode;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get isArabic => _locale.languageCode == 'ar';

  void setLocale(Locale locale) {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
  }

  void toggleLanguage() =>
      setLocale(isArabic ? const Locale('en') : const Locale('ar'));

  void setThemeMode(ThemeMode mode) {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
  }
}

class AppSettingsScope extends InheritedNotifier<AppSettingsController> {
  const AppSettingsScope({
    super.key,
    required AppSettingsController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppSettingsController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppSettingsScope>()!.notifier!;

  static AppSettingsController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppSettingsScope>()!.notifier!;
}
