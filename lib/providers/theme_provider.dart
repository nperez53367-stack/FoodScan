import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/*
   THEME PROVIDER - Maneja el tema de la app

  ¿Qué hace?
  1. Controla si estamos en modo oscuro o claro
  2. Guarda la preferencia en SharedPreferences
  3. Notifica a toda la app cuando cambia el tema
*/
class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  static const String _keyDarkMode = 'dark_mode';

  ThemeProvider() {
    _cargarPreferencia();
  }

  bool get isDarkMode => _isDarkMode;

  //  Cambiar tema
  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, _isDarkMode);
    notifyListeners();
  }

  //  Cargar preferencia guardada
  Future<void> _cargarPreferencia() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_keyDarkMode) ?? false;
    notifyListeners();
  }

  //  Obtener tema actual
  ThemeData getThemeData() {
    return _isDarkMode ? _darkTheme : _lightTheme;
  }

  // Tema claro
  ThemeData get _lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.green,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      scaffoldBackgroundColor: const Color(0xFFF4F6F8),
      cardColor: Colors.white,
    );
  }

  // Tema oscuro (CORREGIDO)
  ThemeData get _darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.green,
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      scaffoldBackgroundColor: const Color(0xFF0D0D1A),
      cardColor: const Color(0xFF1A1A2E),
      //  CardTheme → CardThemeData
      cardTheme: const CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    );
  }
}
