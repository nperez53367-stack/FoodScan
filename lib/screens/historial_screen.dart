import 'package:flutter/material.dart';
import '../services/historial_service.dart';
import '../models/product_model.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  List<dynamic> historial = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarHistorial();
  }

  Future<void> _cargarHistorial() async {
    setState(() {
      cargando = true;
    });
    historial = await HistorialService.obtenerHistorial();
    setState(() {
      cargando = false;
    });
  }

  Future<void> _limpiarHistorial() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Limpiar historial?'),
        content: Text('Se eliminarán ${historial.length} productos'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await HistorialService.limpiarHistorial();
              Navigator.pop(context);
              await _cargarHistorial();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Historial limpiado'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            child: const Text('Limpiar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _eliminarProducto(int index) async {
    await HistorialService.eliminarProducto(index);
    await _cargarHistorial();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Producto eliminado'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(' Historial'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          if (historial.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: _limpiarHistorial,
              tooltip: 'Limpiar historial',
            ),
        ],
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : historial.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No hay productos en el historial',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Escanea productos para verlos aquí',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: historial.length,
                  itemBuilder: (context, index) {
                    final item = historial[index];
                    final producto = item['producto'];
                    final String fecha = item['fecha'] ?? '';

                    // Formatear fecha
                    String fechaFormateada = 'Fecha desconocida';
                    if (fecha.isNotEmpty) {
                      try {
                        final DateTime fechaDateTime = DateTime.parse(fecha);
                        fechaFormateada =
                            '${fechaDateTime.day}/${fechaDateTime.month}/${fechaDateTime.year} ${fechaDateTime.hour}:${fechaDateTime.minute.toString().padLeft(2, '0')}';
                      } catch (e) {
                        fechaFormateada = fecha.split('T')[0];
                      }
                    }

                    return Dismissible(
                      key: Key(index.toString()),
                      onDismissed: (_) => _eliminarProducto(index),
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.history,
                            color: Colors.green,
                          ),
                          title: Text(
                            producto['product_name'] ?? 'Sin nombre',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                producto['brands'] ?? 'Marca desconocida',
                                style: const TextStyle(fontSize: 13),
                              ),
                              Text(
                                '📅 $fechaFormateada',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            final productModel =
                                ProductModel.fromJson(producto);
                            Navigator.pushNamed(
                              context,
                              '/producto',
                              arguments: productModel,
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
