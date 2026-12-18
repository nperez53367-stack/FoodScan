import 'package:flutter/material.dart';
import '../models/product_model.dart';

// PRODUCT SCREEN (Detalle del producto)
class ProductScreen extends StatelessWidget {
  final ProductModel producto;

  const ProductScreen({super.key, required this.producto});

  // función para colores de NutriScore
  Color getNutriScoreColor(String score) {
    switch (score) {
      case 'A':
        return Colors.green;
      case 'B':
        return Colors.lightGreen;
      case 'C':
        return Colors.orange;
      case 'D':
        return Colors.deepOrange;
      case 'E':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final nutriments = producto.nutriments;

    final String calorias = _obtenerValor(nutriments["energy-kcal_100g"]);
    final String grasas = _obtenerValor(nutriments["fat_100g"]);
    final String grasasSat = _obtenerValor(nutriments["saturated-fat_100g"]);
    final String carbohidratos =
        _obtenerValor(nutriments["carbohydrates_100g"]);
    final String azucares = _obtenerValor(nutriments["sugars_100g"]);
    final String proteinas = _obtenerValor(nutriments["proteins_100g"]);
    final String sal = _obtenerValor(nutriments["salt_100g"]);
    final String sodio = _obtenerValor(nutriments["sodium_100g"]);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text(
          "Información Nutricional",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // imagen del producto (desde API)
            if (producto.imagen.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  producto.imagen,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      height: 220,
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported, size: 120),
                    );
                  },
                ),
              ),
            const SizedBox(height: 20),
            Text(
              producto.nombre,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              producto.marca,
              style: const TextStyle(color: Colors.grey, fontSize: 18),
            ),
            const SizedBox(height: 25),
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    const Text(
                      "Información Nutricional (100 g)",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    // nutriScore con color
                    ListTile(
                      leading: const Icon(Icons.health_and_safety),
                      title: const Text("Nutri-Score"),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: getNutriScoreColor(producto.nutriScore),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          producto.nutriScore,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const Divider(),
                    //lista de nutrientes
                    _buildNutrientTile(
                      icon: Icons.scale,
                      label: "Cantidad",
                      value: producto.cantidad,
                    ),
                    _buildNutrientTile(
                      icon: Icons.local_fire_department,
                      label: "Calorías",
                      value: "$calorias kcal",
                    ),
                    _buildNutrientTile(
                      icon: Icons.water_drop,
                      label: "Grasas",
                      value: "$grasas g",
                    ),
                    _buildNutrientTile(
                      icon: Icons.opacity,
                      label: "Grasas Saturadas",
                      value: "$grasasSat g",
                    ),
                    _buildNutrientTile(
                      icon: Icons.bakery_dining,
                      label: "Carbohidratos",
                      value: "$carbohidratos g",
                    ),
                    _buildNutrientTile(
                      icon: Icons.cake,
                      label: "Azúcares",
                      value: "$azucares g",
                    ),
                    _buildNutrientTile(
                      icon: Icons.fitness_center,
                      label: "Proteínas",
                      value: "$proteinas g",
                    ),
                    _buildNutrientTile(
                      icon: Icons.water,
                      label: "Sodio",
                      value: "$sodio g",
                    ),
                    _buildNutrientTile(
                      icon: Icons.restaurant,
                      label: "Sal",
                      value: "$sal g",
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // boton para volver
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text("Volver a resultados"),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.green),
                  foregroundColor: Colors.green,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _obtenerValor(dynamic valor, {String defecto = "No disponible"}) {
    if (valor == null) return defecto;
    if (valor.toString().trim().isEmpty) return defecto;
    return valor.toString();
  }

  Widget _buildNutrientTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Colors.green[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 15),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}


// EXPLICACIÓN DEL SWITCH 
/*
  ¿Qué es? Un widget que permite alternar entre dos estados (ON/OFF).
  ¿Para qué sirve? Para activar/desactivar configuraciones.

  En mi código lo uso para alternar entre vista de lista y vista de grid.
  Cuando el switch está ON → muestra GridView
  Cuando el switch está OFF → muestra ListView

  Alternativa sin switch: Podría usar un botón con IconButton,
  pero el switch es más visual para el usuario.
*/