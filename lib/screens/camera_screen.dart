import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io';

// FUNCIONES NATIVAS (Cámara + GPS)
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  File? _imagen;
  String _ubicacion = "Esperando ubicación...";
  bool _cargando = false;

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _tomarFoto() async {
    setState(() {
      _cargando = true;
    });

    try {
      // 1. Verificar permisos de ubicacion
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _mostrarError("Permiso de ubicación denegado");
          return;
        }
      }

      // 2. Obtener ubicacion
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      String ubicacion =
          "Lat: ${position.latitude}\n📍 Lon: ${position.longitude}";

      // 3. Tomar foto con cámara
      final ImagePicker picker = ImagePicker();
      final XFile? foto = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 80,
      );

      if (foto == null) {
        _mostrarError("Foto cancelada");
        return;
      }

      setState(() {
        _imagen = File(foto.path);
        _ubicacion = ubicacion;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Foto capturada correctamente"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _mostrarError("Error: ${e.toString()}");
    } finally {
      setState(() {
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fotografia producto"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Mostrar imagen o placeholder
            _imagen != null
                ? Image.file(
                    _imagen!,
                    height: 300,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 300,
                    width: double.infinity,
                    color: Colors.grey[200],
                    child: const Icon(
                      Icons.photo_camera,
                      size: 80,
                      color: Colors.grey,
                    ),
                  ),
            const SizedBox(height: 20),

            // mostrar ubicacion
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Text(
                _ubicacion,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),

            // boton tomar foto
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: _cargando ? null : _tomarFoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text("Tomar Foto con Ubicación"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Botón para borrar
            if (_imagen != null)
              TextButton(
                onPressed: () {
                  setState(() {
                    _imagen = null;
                    _ubicacion = "Esperando ubicación...";
                  });
                },
                child: const Text(
                  "Borrar foto",
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
