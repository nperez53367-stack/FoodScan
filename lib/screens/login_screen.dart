import 'package:flutter/material.dart';
import '../services/shared_preferences_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  //  3 CAMPOS: Usuario, Clave, Contraseña
  final TextEditingController usuarioController = TextEditingController();
  final TextEditingController claveController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool ocultarPassword = true;
  bool cargando = false;
  bool esRegistro = false;

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _mostrarExito(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // REGISTRAR usuario (GUARDAR en SharedPreferences)
  void _registrarUsuario() async {
    final usuario = usuarioController.text.trim();
    final clave = claveController.text.trim();
    final password = passwordController.text.trim();

    // Validaciones
    if (usuario.isEmpty || clave.isEmpty || password.isEmpty) {
      _mostrarError("Completa todos los campos");
      return;
    }

    if (usuario.length < 3) {
      _mostrarError("El usuario debe tener al menos 3 caracteres");
      return;
    }

    if (clave.length < 4) {
      _mostrarError("La clave debe tener al menos 4 caracteres");
      return;
    }

    if (password.length < 6) {
      _mostrarError("La contraseña debe tener al menos 6 caracteres");
      return;
    }

    setState(() {
      cargando = true;
    });

    try {
      //  Guardar usuario en SharedPreferences
      await SharedPreferencesService.guardarUsuario(
        usuario: usuario,
        clave: clave,
        password: password,
      );

      _mostrarExito(" ¡Usuario registrado correctamente!");

      //  Cambiar a modo Login
      setState(() {
        esRegistro = false;
        usuarioController.clear();
        claveController.clear();
        passwordController.clear();
      });
    } catch (e) {
      _mostrarError("❌ Error: ${e.toString()}");
    } finally {
      setState(() {
        cargando = false;
      });
    }
  }

  //  INICIAR SESIÓN (VERIFICAR en SharedPreferences)
  void _iniciarSesion() async {
    final usuario = usuarioController.text.trim();
    final clave = claveController.text.trim();
    final password = passwordController.text.trim();

    if (usuario.isEmpty || clave.isEmpty || password.isEmpty) {
      _mostrarError("Completa todos los campos");
      return;
    }

    setState(() {
      cargando = true;
    });

    try {
      //  Verificar credenciales contra SharedPreferences
      bool credencialesValidas =
          await SharedPreferencesService.verificarCredenciales(
        usuario: usuario,
        clave: clave,
        password: password,
      );

      if (credencialesValidas) {
        await SharedPreferencesService.guardarSesion(usuario);
        _mostrarExito(" ¡Bienvenido a FoodScan!");
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        _mostrarError("❌ Usuario, clave o contraseña incorrectos");
      }
    } catch (e) {
      _mostrarError("❌ Error: ${e.toString()}");
    } finally {
      setState(() {
        cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Icon(Icons.restaurant_menu, size: 90, color: Colors.green),
              const SizedBox(height: 20),

              Text(
                esRegistro ? "Crear Cuenta" : "FoodScan",
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                esRegistro
                    ? "Regístrate para comenzar"
                    : "Inicia sesión para continuar",
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),

              const SizedBox(height: 50),

              //  CAMPO 1: Usuario
              TextField(
                controller: usuarioController,
                decoration: InputDecoration(
                  labelText: "Usuario",
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.green, width: 2),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // CAMPO 2: Clave
              TextField(
                controller: claveController,
                obscureText: ocultarPassword,
                decoration: InputDecoration(
                  labelText: "Clave",
                  prefixIcon: const Icon(Icons.vpn_key),
                  suffixIcon: IconButton(
                    icon: Icon(
                      ocultarPassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        ocultarPassword = !ocultarPassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.green, width: 2),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              //  CAMPO 3: Contraseña
              TextField(
                controller: passwordController,
                obscureText: ocultarPassword,
                decoration: InputDecoration(
                  labelText: "Contraseña",
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      ocultarPassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        ocultarPassword = !ocultarPassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.green, width: 2),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              //  BOTÓN 1: Iniciar / Registrar
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: cargando
                      ? null
                      : esRegistro
                          ? _registrarUsuario
                          : _iniciarSesion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cargando ? Colors.grey : Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: cargando
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              "Verificando...",
                              style:
                                  TextStyle(fontSize: 18, color: Colors.white),
                            ),
                          ],
                        )
                      : Text(
                          esRegistro ? "Registrar" : "Iniciar Sesión",
                          style: const TextStyle(
                              fontSize: 18, color: Colors.white),
                        ),
                ),
              ),

              const SizedBox(height: 15),

              //  BOTÓN 2: Cambiar modo (Login ↔ Registro)
              TextButton(
                onPressed: () {
                  setState(() {
                    esRegistro = !esRegistro;
                    usuarioController.clear();
                    claveController.clear();
                    passwordController.clear();
                  });
                },
                child: Text(
                  esRegistro
                      ? "¿Ya tienes cuenta? Inicia Sesión"
                      : "¿No tienes cuenta? Regístrate",
                  style: const TextStyle(color: Colors.green),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
