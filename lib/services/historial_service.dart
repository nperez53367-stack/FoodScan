import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/*
   HISTORIAL SERVICE - Guarda productos escaneados

  ¿Qué hace?
  1. Guarda cada producto que el usuario escanea
  2. Muestra el historial en una lista
  3. Permite limpiar el historial

  ¿Cómo funciona?
  - Usa SharedPreferences para guardar los datos
  - Guarda hasta 50 productos (los más recientes)
  - Cada producto guarda: datos + fecha
*/
class HistorialService {
  static const String _keyHistorial = 'historial';

  // Guardar producto escaneado
  static Future<void> guardarProducto(Map<String, dynamic> producto) async {
    final prefs = await SharedPreferences.getInstance();
    List<dynamic> historial = [];

    final String? historialString = prefs.getString(_keyHistorial);
    if (historialString != null && historialString.isNotEmpty) {
      try {
        historial = jsonDecode(historialString);
      } catch (e) {
        historial = [];
      }
    }

    // Evitar duplicados (por código de barras)
    final codigo = producto['code'];
    historial.removeWhere((item) => item['producto']['code'] == codigo);

    //Agregar al inicio (más reciente primero)
    historial.insert(0, {
      'producto': producto,
      'fecha': DateTime.now().toString(),
    });

    //Limitar a 50 productos
    if (historial.length > 50) {
      historial = historial.sublist(0, 50);
    }

    await prefs.setString(_keyHistorial, jsonEncode(historial));
  }

  // Obtener historial
  static Future<List<dynamic>> obtenerHistorial() async {
    final prefs = await SharedPreferences.getInstance();
    final String? historialString = prefs.getString(_keyHistorial);
    if (historialString == null || historialString.isEmpty) return [];

    try {
      return jsonDecode(historialString);
    } catch (e) {
      return [];
    }
  }

  // Limpiar historial
  static Future<void> limpiarHistorial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyHistorial);
  }

  // Eliminar un producto específico del historial
  static Future<void> eliminarProducto(int index) async {
    final historial = await obtenerHistorial();
    if (index < historial.length) {
      historial.removeAt(index);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyHistorial, jsonEncode(historial));
    }
  }
}
