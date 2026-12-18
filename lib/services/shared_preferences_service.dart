import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  static const String _keyUser = 'user_email';
  static const String _keyIsLogged = 'is_logged';
  static const String _keyUsuarios =
      'usuarios'; // Lista de usuarios registrados

  // ============================================================
  //  SHAREDPREFERENCES - Guardar datos en el dispositivo
  // ============================================================
  /*
    ¿Qué es SharedPreferences?
    Es una herramienta de Flutter para guardar datos pequeños
    de forma persistente en el dispositivo.

    ¿Cómo funciona?
    1. Se guardan datos como clave-valor (key-value)
    2. Los datos persisten incluso si cierras la app
    3. Se usan para guardar preferencias del usuario

    En mi código lo uso para:
    - Guardar la sesión del usuario
    - Guardar usuarios registrados
    - Verificar credenciales
  */

  //  Guardar sesión actual
  static Future<void> guardarSesion(String usuario) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUser, usuario);
    await prefs.setBool(_keyIsLogged, true);
  }

  //  Verificar si está logueado
  static Future<bool> isLogged() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLogged) ?? false;
  }

  //  Obtener usuario guardado
  static Future<String?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUser);
  }

  //  Cerrar sesión
  static Future<void> cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUser);
    await prefs.remove(_keyIsLogged);
  }

  // ============================================================
  //  REGISTRO DE USUARIOS (GUARDAR EN SHAREDPREFERENCES)
  // ============================================================

  //  Guardar un nuevo usuario
  static Future<void> guardarUsuario({
    required String usuario,
    required String clave,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Obtener la lista de usuarios existentes
    Map<String, dynamic> usuarios = {};
    final String? usuariosString = prefs.getString(_keyUsuarios);

    if (usuariosString != null && usuariosString.isNotEmpty) {
      try {
        // Decodificar el JSON guardado
        usuarios = Map<String, dynamic>.from(jsonDecode(usuariosString));
      } catch (e) {
        // Si hay error, empezar con lista vacía
        usuarios = {};
      }
    }

    // 2. Verificar si el usuario ya existe
    if (usuarios.containsKey(usuario)) {
      throw Exception("El usuario '$usuario' ya está registrado");
    }

    // 3. Guardar el nuevo usuario
    usuarios[usuario] = {
      'clave': clave,
      'password': password,
      'fechaRegistro': DateTime.now().toString(),
    };

    // 4. Guardar la lista actualizada en SharedPreferences
    await prefs.setString(_keyUsuarios, jsonEncode(usuarios));
  }

  //  Verificar credenciales (SIN USUARIOS FIJOS)
  static Future<bool> verificarCredenciales({
    required String usuario,
    required String clave,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final String? usuariosString = prefs.getString(_keyUsuarios);

    // Si no hay usuarios registrados, no puede iniciar sesión
    if (usuariosString == null || usuariosString.isEmpty) {
      return false;
    }

    try {
      // Decodificar la lista de usuarios
      Map<String, dynamic> usuarios = Map<String, dynamic>.from(
        jsonDecode(usuariosString),
      );

      // Buscar el usuario en la lista
      if (usuarios.containsKey(usuario)) {
        final datosUsuario = usuarios[usuario];

        // Verificar clave y contraseña
        if (datosUsuario['clave'] == clave &&
            datosUsuario['password'] == password) {
          return true;
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  //  Obtener todos los usuarios registrados (para depuración)
  static Future<Map<String, dynamic>> obtenerTodosLosUsuarios() async {
    final prefs = await SharedPreferences.getInstance();
    final String? usuariosString = prefs.getString(_keyUsuarios);

    if (usuariosString == null || usuariosString.isEmpty) {
      return {};
    }

    try {
      return Map<String, dynamic>.from(jsonDecode(usuariosString));
    } catch (e) {
      return {};
    }
  }

  //  Eliminar un usuario (opcional)
  static Future<void> eliminarUsuario(String usuario) async {
    final prefs = await SharedPreferences.getInstance();
    final String? usuariosString = prefs.getString(_keyUsuarios);

    if (usuariosString == null || usuariosString.isEmpty) return;

    try {
      Map<String, dynamic> usuarios = Map<String, dynamic>.from(
        jsonDecode(usuariosString),
      );

      usuarios.remove(usuario);

      await prefs.setString(_keyUsuarios, jsonEncode(usuarios));
    } catch (e) {
      // Error al eliminar
    }
  }
}
