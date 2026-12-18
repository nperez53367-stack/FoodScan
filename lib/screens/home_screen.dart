import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/shared_preferences_service.dart';
import '../services/historial_service.dart';
import '../models/product_model.dart';
import '../widgets/product_card.dart';
import '../widgets/loading_shimmer.dart';
import '../providers/theme_provider.dart'; //  NUEVO

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController buscarController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool cargando = false;
  List<ProductModel> productos = [];
  bool mostrarGrid = false;

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> buscarProducto() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final texto = buscarController.text.trim();

    setState(() {
      cargando = true;
      productos = [];
    });

    try {
      final resultado = await ApiService.buscarProducto(texto);

      final List<ProductModel> productosTemp = [];
      for (var item in resultado) {
        productosTemp.add(ProductModel.fromJson(item));
      }

      setState(() {
        productos = productosTemp;
      });

      if (productos.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("No se encontraron productos"),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Se encontraron ${productos.length} productos"),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 1),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        _mostrarError(e.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          cargando = false;
        });
      }
    }
  }

  Future<void> abrirScanner() async {
    final codigo = await Navigator.pushNamed(context, '/scanner');

    if (codigo == null) return;

    setState(() {
      cargando = true;
    });

    try {
      final producto = await ApiService.buscarPorCodigo(codigo as String);

      if (producto != null) {
        // Guardar en historial
        await HistorialService.guardarProducto(producto);

        if (!mounted) return;

        final productModel = ProductModel.fromJson(producto);

        Navigator.pushNamed(
          context,
          '/producto',
          arguments: productModel,
        );
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Producto no encontrado"),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      _mostrarError(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          cargando = false;
        });
      }
    }
  }

  void _cerrarSesion() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cerrar Sesión"),
        content: const Text("¿Estás seguro de que quieres salir?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () async {
              await SharedPreferencesService.cerrarSesion();
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: const Text("Salir", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Obtener el provider para el tema
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.green,
        centerTitle: true,
        title: const Text("FoodScan", style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _cerrarSesion,
            tooltip: "Cerrar Sesión",
          ),
        ],
      ),
      //  DRAWER con Dark Mode
      drawer: Drawer(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              color: Colors.green,
              child: const Column(
                children: [
                  Icon(Icons.restaurant, color: Colors.white, size: 60),
                  SizedBox(height: 12),
                  Text(
                    "FoodScan",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Conoce lo que comes",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Inicio"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text("Historial"),
              onTap: () {
                Navigator.pop(context);
                // Cambiar a la pestaña de historial en MainScreen
                // Esto se maneja con el BottomNavigationBar
              },
            ),
            const Divider(),
            // BOTON DARK MODE
            ListTile(
              leading: Icon(
                isDarkMode ? Icons.light_mode : Icons.dark_mode,
              ),
              title: Text(
                isDarkMode ? '☀️ Modo Claro' : '🌙 Modo Oscuro',
              ),
              onTap: () {
                themeProvider.toggleTheme();
                Navigator.pop(context); // Cerrar drawer
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Cerrar Sesión",
                  style: TextStyle(color: Colors.red)),
              onTap: _cerrarSesion,
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: TextFormField(
                controller: buscarController,
                decoration: InputDecoration(
                  hintText: "Ejemplo: Nutella",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.green, width: 2),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Escribe un producto para buscar";
                  }
                  return null;
                },
                onFieldSubmitted: (_) => buscarProducto(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: cargando ? null : buscarProducto,
                      icon: const Icon(Icons.search),
                      label: const Text("Buscar"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 55,
                    child: OutlinedButton.icon(
                      onPressed: cargando ? null : abrirScanner,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text("Escanear"),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(mostrarGrid ? Icons.list : Icons.grid_view),
                  onPressed: () {
                    setState(() {
                      mostrarGrid = !mostrarGrid;
                    });
                  },
                  tooltip: "Cambiar vista",
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (cargando) const Expanded(child: LoadingShimmer()),
            if (!cargando)
              Expanded(
                child: productos.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 80,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              "Busca un producto\npara ver resultados",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : mostrarGrid
                        ? GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.8,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: productos.length,
                            itemBuilder: (context, index) {
                              final product = productos[index];
                              return Card(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: product.imagen.isNotEmpty
                                          ? Image.network(
                                              product.imagen,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) {
                                                return const Icon(
                                                  Icons.fastfood,
                                                  size: 50,
                                                  color: Colors.green,
                                                );
                                              },
                                            )
                                          : const Center(
                                              child: Icon(
                                                Icons.fastfood,
                                                size: 50,
                                                color: Colors.green,
                                              ),
                                            ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.nombre,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            product.marca,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          )
                        : ListView.builder(
                            itemCount: productos.length,
                            itemBuilder: (context, index) {
                              final product = productos[index];
                              return ProductCard(
                                product: product,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/producto',
                                    arguments: product,
                                  );
                                },
                              );
                            },
                          ),
              ),
          ],
        ),
      ),
    );
  }
}
