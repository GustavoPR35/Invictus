import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeManager extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  ThemeManager() {
    _loadThemeFromPrefs();
  }

  // Alterna entre os temas e salva no SharedPreferences
  void toggleTheme() async {
    if (_themeMode == ThemeMode.system) {
      _themeMode = ThemeMode.light;
    } else if (_themeMode == ThemeMode.light) {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }

    await _saveThemeToPrefs(_themeMode);
    notifyListeners();
  }

  // Retorna string legível
  String themeSelected() {
    switch (_themeMode) {
      case ThemeMode.light:
        return "Claro";
      case ThemeMode.dark:
        return "Escuro";
      case ThemeMode.system:
      default:
        return "Sistema";
    }
  }

  // --- SharedPreferences ---
  Future<void> _saveThemeToPrefs(ThemeMode theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', theme.toString());
  }

  Future<void> _loadThemeFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final themeString = prefs.getString('themeMode') ?? ThemeMode.system.toString();

    switch (themeString) {
      case 'ThemeMode.light':
        _themeMode = ThemeMode.light;
        break;
      case 'ThemeMode.dark':
        _themeMode = ThemeMode.dark;
        break;
      default:
        _themeMode = ThemeMode.system;
    }

    notifyListeners();
  }
}