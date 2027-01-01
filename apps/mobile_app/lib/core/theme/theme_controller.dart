
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';

class ThemeController extends ChangeNotifier {
  static const String _themeKey = 'is_dark_mode';
  static final ThemeController instance = ThemeController();

  bool _isDarkMode = true;
  bool _isInitialized = false;

  bool get isDarkMode => _isDarkMode;

  ThemeData get currentTheme =>
      _isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme;

  Future<void> loadTheme() async {
    if (_isInitialized) return;

    final preferences = await SharedPreferences.getInstance();

    _isDarkMode = preferences.getBool(_themeKey) ?? true;
    _isInitialized = true;

    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;

    notifyListeners();

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_themeKey, _isDarkMode);
  }

  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;

    _isDarkMode = value;
    notifyListeners();

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_themeKey, value);
  }
}
