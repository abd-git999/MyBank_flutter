import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  bool isDarkMode = false;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool('setting_dark_mode') ?? false;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    isDarkMode = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('setting_dark_mode', value);

    notifyListeners();
  }

  ThemeMode get themeMode => isDarkMode ? ThemeMode.dark : ThemeMode.light;
}
