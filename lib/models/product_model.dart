// MODELO DE DATOS
class ProductModel {
  final String nombre;
  final String marca;
  final String imagen;
  final String cantidad;
  final String nutriScore;
  final Map<String, dynamic> nutriments;

  ProductModel({
    required this.nombre,
    required this.marca,
    required this.imagen,
    required this.cantidad,
    required this.nutriScore,
    required this.nutriments,
  });

  //factory para convertir JSON a objeto
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final nutriments = json["nutriments"] ?? {};

    return ProductModel(
      nombre: json["product_name"] ?? "Sin nombre",
      marca: json["brands"] ?? "Marca desconocida",
      imagen: json["image_front_url"] ?? "",
      cantidad: json["quantity"] ?? "No disponible",
      nutriScore: (json["nutriscore_grade"] ?? "N/A").toString().toUpperCase(),
      nutriments: nutriments,
    );
  }
}
