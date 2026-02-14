import 'package:flutter/material.dart';
import '../services/database_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeProvider() {
    _loadTheme();
  }

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void _loadTheme() {
    final savedTheme = DatabaseService.getThemeMode();
    _themeMode = savedTheme == 'dark' 
        ? ThemeMode.dark 
        : savedTheme == 'system'
            ? ThemeMode.system
            : ThemeMode.light;
    notifyListeners();
  }

  void toggleTheme() async {
    _themeMode = _themeMode == ThemeMode.light 
        ? ThemeMode.dark 
        : ThemeMode.light;
    notifyListeners();
    
    // Save to database
    await DatabaseService.saveThemeMode(
      _themeMode == ThemeMode.dark ? 'dark' : 'light'
    );
  }

  void setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    
    // Save to database
    final modeString = mode == ThemeMode.dark 
        ? 'dark' 
        : mode == ThemeMode.system
            ? 'system'
            : 'light';
    await DatabaseService.saveThemeMode(modeString);
  }
}
