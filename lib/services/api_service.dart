import 'dart:convert';
import 'package:http/http.dart' as http;

// CONSUMO DE API REST
class ApiService {
  // buscar por nombre
  static Future<List<dynamic>> buscarProducto(String nombre) async {
    final url = Uri.parse(
      'https://world.openfoodfacts.org/cgi/search.pl?search_terms=$nombre&search_simple=1&action=process&json=1',
    );

    final respuesta = await http.get(url);

    if (respuesta.statusCode == 200) {
      final datos = jsonDecode(respuesta.body);
      return datos["products"] ?? [];
    } else {
      throw Exception("Error al buscar productos");
    }
  }

  //buscar por codigo de barras
  static Future<Map<String, dynamic>?> buscarPorCodigo(String codigo) async {
    final url = Uri.parse(
      'https://world.openfoodfacts.org/api/v2/product/$codigo.json',
    );

    final respuesta = await http.get(url);

    if (respuesta.statusCode == 200) {
      final datos = jsonDecode(respuesta.body);

      if (datos["status"] == 1) {
        return datos["product"];
      } else {
        return null;
      }
    } else {
      throw Exception("Error al consultar el producto");
    }
  }
}
